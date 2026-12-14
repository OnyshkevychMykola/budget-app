import 'package:drift/drift.dart';
import 'package:http/http.dart' as http;

import '../../core/rates/rate_sources.dart';
import '../db/app_database.dart';
import 'clock.dart';
import 'settings_repo.dart';

enum RefreshResult { updated, skipped, failed }

/// Pulls NBU and CoinGecko rates into `UAH`, at most once per 6 hours.
/// Rows the owner set by hand (`source == 'manual'`) are never overwritten.
class RatesService {
  RatesService(this.db, this.client, this.settings, {this.clock = systemClock});

  final AppDatabase db;
  final http.Client client;
  final SettingsRepo settings;
  final Clock clock;

  static const throttle = Duration(hours: 6);
  static const _timeout = Duration(seconds: 15);

  Future<RefreshResult> refresh({bool force = false}) async {
    try {
      final last = await settings.ratesUpdatedAt();
      if (!force && last != null && clock().toUtc().difference(last) < throttle) {
        return RefreshResult.skipped;
      }
      // Each source stands alone: one failing must not block the other.
      final nbu = await _fetch(nbuUrl, parseNbu);
      final crypto = await _fetch(coinGeckoUrl, parseCoinGecko);
      if (nbu == null && crypto == null) return RefreshResult.failed;
      final all = {...?nbu, ...?crypto}..remove('UAH');
      final now = stamp(clock);
      await db.transaction(() async {
        final manual = (await (db.select(db.rates)
                  ..where((r) => r.toCode.equals('UAH') & r.source.equals('manual')))
                .get())
            .map((r) => r.fromCode)
            .toSet();
        for (final e in all.entries) {
          if (manual.contains(e.key)) continue;
          await db.into(db.rates).insertOnConflictUpdate(RatesCompanion.insert(
              fromCode: e.key, toCode: 'UAH', value: e.value, modified: now, source: 'api'));
        }
        await settings.setRatesUpdatedAt(clock());
      });
      return RefreshResult.updated;
    } catch (_) {
      return RefreshResult.failed;
    }
  }

  Future<Map<String, double>?> _fetch(String url, Map<String, double> Function(String) parse) async {
    try {
      return parse(await _get(url));
    } catch (_) {
      return null;
    }
  }

  Future<String> _get(String url) async {
    final r = await client.get(Uri.parse(url)).timeout(_timeout);
    if (r.statusCode != 200) throw http.ClientException('HTTP ${r.statusCode}');
    return r.body;
  }

  Future<void> setManual(String code, double value) => db.into(db.rates).insertOnConflictUpdate(
      RatesCompanion.insert(fromCode: code, toCode: 'UAH', value: value, modified: stamp(clock), source: 'manual'));

  /// Hands the row back to the API: value stays, the next refresh replaces it.
  Future<void> resetManual(String code) =>
      (db.update(db.rates)..where((r) => r.fromCode.equals(code) & r.toCode.equals('UAH')))
          .write(RatesCompanion(source: const Value('api'), modified: Value(stamp(clock))));
}
