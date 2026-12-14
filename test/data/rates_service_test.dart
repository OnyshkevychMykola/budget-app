import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:obr_budget/data/db/app_database.dart';
import 'package:obr_budget/data/repo/ledger_repo.dart';
import 'package:obr_budget/data/repo/rates_service.dart';
import 'package:obr_budget/data/repo/settings_repo.dart';

const _nbu = '[{"cc":"USD","rate":41.5},{"cc":"EUR","rate":45.25}]';
const _cg = '{"bitcoin":{"uah":3485608},"ethereum":{"uah":120000},"solana":{"uah":7000}}';

MockClient _ok() => MockClient((r) async {
      if (r.url.host == 'bank.gov.ua') return http.Response(_nbu, 200);
      return http.Response(_cg, 200);
    });

void main() {
  late AppDatabase db;
  late SettingsRepo settings;
  late LedgerRepo ledger;
  var now = DateTime.utc(2026, 12, 14, 10);
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    settings = SettingsRepo(db);
    ledger = LedgerRepo(db);
    now = DateTime.utc(2026, 12, 14, 10);
  });
  tearDown(() => db.close());

  RatesService svc(http.Client c) => RatesService(db, c, settings, clock: () => now);

  Future<String> source(String code) async =>
      (await (db.select(db.rates)..where((r) => r.fromCode.equals(code))).getSingle()).source;

  test('refresh stores api rates and stamps time', () async {
    expect(await svc(_ok()).refresh(), RefreshResult.updated);
    final r = await ledger.ratesTo('UAH');
    expect(r['USD'], 41.5);
    expect(r['ct:BTC'], 3485608.0);
    expect(await source('USD'), 'api');
    expect(await settings.ratesUpdatedAt(), now);
  });

  test('second refresh within 6h is skipped, force and later are not', () async {
    final s = svc(_ok());
    await s.refresh();
    now = now.add(const Duration(hours: 5));
    expect(await s.refresh(), RefreshResult.skipped);
    expect(await s.refresh(force: true), RefreshResult.updated);
    now = now.add(const Duration(hours: 6));
    expect(await s.refresh(), RefreshResult.updated);
  });

  for (final c in <String, MockClient>{
    'http 500': MockClient((_) async => http.Response('', 500)),
    'malformed': MockClient((_) async => http.Response('garbage', 200)),
    'socket': MockClient((_) async => throw const SocketException('down')),
  }.entries) {
    test('failure (${c.key}) changes nothing', () async {
      await ledger.upsertRate('USD', 'UAH', 40, 'import');
      expect(await svc(c.value).refresh(), RefreshResult.failed);
      expect((await ledger.ratesTo('UAH')), {'USD': 40.0});
      expect(await settings.ratesUpdatedAt(), isNull);
    });
  }

  test('manual rate survives refresh; import is replaced', () async {
    await ledger.upsertRate('USD', 'UAH', 99, 'manual');
    await ledger.upsertRate('EUR', 'UAH', 1, 'import');
    await svc(_ok()).refresh();
    final r = await ledger.ratesTo('UAH');
    expect(r['USD'], 99.0);
    expect(r['EUR'], 45.25);
    expect(await source('USD'), 'manual');
    expect(await source('EUR'), 'api');
  });

  test('setManual and resetManual', () async {
    final s = svc(_ok());
    await s.setManual('USD', 50);
    expect(await source('USD'), 'manual');
    await s.resetManual('USD');
    expect((await ledger.ratesTo('UAH'))['USD'], 50.0);
    expect(await source('USD'), 'api');
    await s.refresh(force: true);
    expect((await ledger.ratesTo('UAH'))['USD'], 41.5);
  });

  test('NBU ok + CoinGecko 429: fiat updated, crypto untouched', () async {
    await ledger.upsertRate('ct:BTC', 'UAH', 1, 'api');
    final c = MockClient((r) async =>
        r.url.host == 'bank.gov.ua' ? http.Response(_nbu, 200) : http.Response('', 429));
    expect(await svc(c).refresh(), RefreshResult.updated);
    final r = await ledger.ratesTo('UAH');
    expect(r['USD'], 41.5);
    expect(r['ct:BTC'], 1.0);
    expect(await settings.ratesUpdatedAt(), now);
  });

  test('NBU 500 + CoinGecko ok: crypto updated, fiat untouched', () async {
    await ledger.upsertRate('USD', 'UAH', 40, 'api');
    final c = MockClient((r) async =>
        r.url.host == 'bank.gov.ua' ? http.Response('', 500) : http.Response(_cg, 200));
    expect(await svc(c).refresh(), RefreshResult.updated);
    final r = await ledger.ratesTo('UAH');
    expect(r['USD'], 40.0);
    expect(r['ct:BTC'], 3485608.0);
    expect(await settings.ratesUpdatedAt(), now);
  });
}
