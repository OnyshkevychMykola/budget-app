import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/balance/balance.dart';
import '../../core/balance/shares.dart';
import '../../core/period/labels.dart';
import '../../core/period/period.dart';
import '../../data/db/app_database.dart';
import '../../data/repo/settings_repo.dart';
import '../../providers.dart';

/// What the home screen shows: type, period and account («Загалом» = null).
class HomeFilter {
  const HomeFilter({
    required this.type,
    required this.kind,
    required this.anchor,
    this.custom,
    this.accountUid,
    this.firstWeekday = DateTime.monday,
  });

  /// `Expense` or `Income`.
  final String type;

  /// Null when [custom] is used.
  final PeriodKind? kind;
  final DateTime anchor;
  final Period? custom;
  final String? accountUid;
  final int firstWeekday;

  Period get period => kind == null ? custom! : periodFor(kind!, anchor, firstWeekday: firstWeekday);

  HomeFilter copyWith({String? type, PeriodKind? kind, DateTime? anchor, Period? custom, bool clearKind = false,
          String? accountUid, bool clearAccount = false, int? firstWeekday}) =>
      HomeFilter(
        type: type ?? this.type,
        kind: clearKind ? null : (kind ?? this.kind),
        anchor: anchor ?? this.anchor,
        custom: custom ?? this.custom,
        accountUid: clearAccount ? null : (accountUid ?? this.accountUid),
        firstWeekday: firstWeekday ?? this.firstWeekday,
      );
}

class HomeFilterNotifier extends Notifier<HomeFilter> {
  /// The user picked a period themselves: the default no longer applies.
  bool _kindChosen = false;

  @override
  HomeFilter build() {
    // Settings load asynchronously; apply them as they arrive.
    ref.listen<Prefs?>(prefsProvider, (_, p) {
      if (p == null) return;
      state = state.copyWith(
          firstWeekday: p.firstWeekday, kind: _kindChosen || state.kind == null ? null : p.defaultPeriod);
    });
    final p = ref.read(prefsProvider);
    return HomeFilter(
      type: 'Expense',
      kind: p?.defaultPeriod ?? PeriodKind.week,
      anchor: ref.read(todayProvider)(),
      firstWeekday: p?.firstWeekday ?? DateTime.monday,
    );
  }

  void setType(String type) => state = state.copyWith(type: type);

  void setKind(PeriodKind kind) {
    _kindChosen = true;
    state = state.copyWith(kind: kind, anchor: state.kind == null ? ref.read(todayProvider)() : state.anchor);
  }

  void shift(int delta) {
    if (state.kind == null) return;
    state = state.copyWith(anchor: shiftAnchor(state.kind!, state.anchor, delta));
  }

  void setCustom(Period p) {
    _kindChosen = true;
    state = state.copyWith(custom: p, clearKind: true);
  }

  void setAccount(String? uid) => state = uid == null ? state.copyWith(clearAccount: true) : state.copyWith(accountUid: uid);
}

final homeFilterProvider = NotifierProvider<HomeFilterNotifier, HomeFilter>(HomeFilterNotifier.new);

class HomeRow {
  const HomeRow({required this.share, required this.category});
  final CategoryShare share;

  /// Null for transactions without a category («Без категорії»).
  final Category? category;
}

class HomeData {
  const HomeData({
    required this.period,
    required this.label,
    required this.total,
    required this.rows,
    required this.baseCurrency,
  });

  final Period period;
  final String label;

  /// Sum of [rows] in [baseCurrency].
  final int total;
  final List<HomeRow> rows;
  final String baseCurrency;
}

/// Category totals for the home filter, refreshed on every ledger change.
final homeDataProvider = StreamProvider<HomeData>((ref) {
  final db = ref.watch(databaseProvider);
  final f = ref.watch(homeFilterProvider);
  final p = f.period;
  return db
      .customSelect('select 1', readsFrom: {db.txns, db.categories, db.settings})
      .watch()
      .asyncMap((_) async {
    final base = (await (db.select(db.settings)..where((s) => s.key.equals('defaultCurrency'))).getSingleOrNull())
            ?.value ??
        'UAH';
    final txns = await (db.select(db.txns)
          ..where((t) {
            var e = t.isRemoved.not() &
                t.type.equals(f.type) &
                t.date.isBiggerOrEqualValue(p.from) &
                t.date.isSmallerOrEqualValue(p.to);
            if (f.accountUid != null) e = e & t.accountUid.equals(f.accountUid!);
            return e;
          }))
        .get();
    final totals = categoryTotals(
      [
        for (final t in txns)
          TxnRec(
            accountUid: t.accountUid,
            type: t.type,
            amountInAccountCurrency: t.amountInAccountCurrency,
            amountInDefaultCurrency: t.amountInDefaultCurrency,
            categoryUid: t.categoryUid,
            date: t.date,
          ),
      ],
      f.type,
      p,
    );
    final cats = {for (final c in await db.select(db.categories).get()) c.uid: c};
    final shares = sharesOf(totals);
    return HomeData(
      period: p,
      label: periodLabel(f.kind, p),
      total: shares.fold(0, (a, s) => a + s.amount),
      rows: [for (final s in shares) HomeRow(share: s, category: cats[s.categoryUid])],
      baseCurrency: base,
    );
  });
});
