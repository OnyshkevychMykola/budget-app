import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:obr_budget/core/period/period.dart';
import 'package:obr_budget/data/db/app_database.dart';
import 'package:obr_budget/features/home/home_state.dart';
import 'package:obr_budget/providers.dart';

import '../support/seed.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer c;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await seedHomeData(db);
    c = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      todayProvider.overrideWithValue(() => DateTime(2026, 12, 7)),
    ]);
  });
  tearDown(() async {
    c.dispose();
    await db.close();
  });

  // Riverpod 3 pauses providers nobody listens to: read through a listener.
  Future<HomeData> data() async {
    final sub = c.listen(homeDataProvider.future, (_, _) {});
    try {
      return await sub.read();
    } finally {
      sub.close();
    }
  }
  List<(String, int, int)> rows(HomeData d) =>
      [for (final r in d.rows) (r.share.categoryUid, r.share.amount, r.share.percent)];

  test('default is this week of expenses', () async {
    final d = await data();
    expect(d.period, const Period('2026-12-07', '2026-12-13'));
    expect(d.label, '7 груд. - 13 груд.');
    expect(rows(d), [('cafe', 22000, 100)]);
    expect(d.total, 22000);
    expect(d.rows.single.category!.title, 'Кафе');
  });

  test('month splits by category', () async {
    c.read(homeFilterProvider.notifier).setKind(PeriodKind.month);
    final d = await data();
    expect(d.label, 'Грудень 2026');
    expect(rows(d), [('house', 120000, 75), ('cafe', 40000, 25)]);
    expect(d.total, 160000);
  });

  test('income tab', () async {
    c.read(homeFilterProvider.notifier)
      ..setKind(PeriodKind.month)
      ..setType('Income');
    expect(rows(await data()), [('sal', 2500000, 100)]);
  });

  test('previous month and account filter', () async {
    c.read(homeFilterProvider.notifier)
      ..setKind(PeriodKind.month)
      ..shift(-1);
    final nov = await data();
    expect(nov.label, 'Листопад 2026');
    expect(rows(nov), [('cafe', 44500, 100)]);
    c.read(homeFilterProvider.notifier).setAccount('card');
    final card = await data();
    expect(card.rows, isEmpty);
    expect(card.total, 0);
  });

  test('custom period', () async {
    c.read(homeFilterProvider.notifier).setCustom(const Period('2026-12-05', '2026-12-06'));
    final d = await data();
    expect(d.label, '5 груд. - 6 груд.');
    expect(rows(d), [('house', 120000, 87), ('cafe', 18000, 13)]);
  });

  test('a new transaction updates the data', () async {
    expect((await data()).total, 22000);
    final sub = c.listen(homeDataProvider, (_, _) {});
    await seedTxn(db, 'f', 'Expense', 'card', 'house', '2026-12-08', 5000);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect((await data()).total, 27000);
    sub.close();
  });
}
