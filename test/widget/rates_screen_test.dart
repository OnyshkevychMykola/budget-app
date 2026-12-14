import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:obr_budget/data/db/app_database.dart';
import 'package:obr_budget/data/repo/ledger_repo.dart';
import 'package:obr_budget/data/repo/settings_repo.dart';

import '../support/app.dart';
import '../support/settle.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));

  Future<void> open(WidgetTester t, MockClient c) async {
    usePhoneSize(t);
    await t.runAsync(() async {
      final l = LedgerRepo(db);
      await l.upsertRate('USD', 'UAH', 41.5, 'manual');
      await l.upsertRate('EUR', 'UAH', 45, 'api');
      await l.upsertRate('ct:BTC', 'UAH', 3000000, 'api');
      await l.upsertRate('GBP', 'UAH', 50, 'import');
      await SettingsRepo(db).setRatesUpdatedAt(DateTime.utc(2026, 12, 14, 10, 5));
    });
    await pumpApp(t, db, location: '/settings/rates', httpClient: c);
  }

  testWidgets('shows rows with source labels and update time', (t) async {
    await open(t, MockClient((_) async => http.Response('x', 500)));
    expect(find.text('Курси валют'), findsOneWidget);
    expect(find.text('Вручну'), findsOneWidget);
    expect(find.text('НБУ'), findsOneWidget);
    expect(find.text('CoinGecko'), findsOneWidget);
    expect(find.text('З бекапу'), findsOneWidget);
    expect(find.textContaining('Оновлено 14.12.2026 о '), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('failed refresh shows snack', (t) async {
    await open(t, MockClient((_) async => http.Response('x', 500)));
    await t.tap(find.text('Оновити'));
    await settleDb(t);
    expect(find.text('Не вдалося оновити курси'), findsOneWidget);
    await disposeApp(t, db);
  });

  testWidgets('edit dialog saves manual rate; reset available for manual', (t) async {
    await open(t, MockClient((_) async => http.Response('x', 500)));
    await t.tap(find.text('EUR'));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Курс EUR → UAH'), findsOneWidget);
    expect(find.text('СКИНУТИ'), findsNothing);
    await t.enterText(find.byType(TextField), '46,5');
    await t.tap(find.text('ЗБЕРЕГТИ'));
    await settleDb(t);
    expect(find.text('Вручну'), findsNWidgets(2));
    final rate = await t.runAsync(() => LedgerRepo(db).ratesTo('UAH'));
    expect(rate!['EUR'], 46.5);

    await t.tap(find.text('EUR'));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.text('СКИНУТИ'), findsOneWidget);
    await t.tap(find.text('СКИНУТИ'));
    await settleDb(t);
    expect(find.text('Вручну'), findsOneWidget);
    await disposeApp(t, db);
  });
}
