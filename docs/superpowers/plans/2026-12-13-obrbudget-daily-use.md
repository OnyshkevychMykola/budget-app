# ObrBudget — Plan 2: Daily use (home, transactions, transfers, accounts)

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** The owner can use ObrBudget every day: see expenses/income by category for a period on a home screen with a donut, add/edit/copy/delete transactions (any currency, with a calculator), browse and filter the transaction list, manage accounts and make transfers.

**Architecture:** Builds on Plan 1 (branch `feat/foundation`). Pure helpers go to `lib/core` (periods, labels, calculator, shares, cross rates). Writes go through new repositories in `lib/data/repo` that stamp `modified` and keep balances derivable from the ledger. Screens live in `lib/features/<feature>/`, read state through Riverpod providers, and are tested with widget tests using `test/support/settle.dart`.

**Tech Stack:** Flutter 3.50 / Dart 3, drift, flutter_riverpod 3, go_router, material_ui. No new runtime dependency (the donut is a `CustomPainter`, see Task 6).

**Spec:** `docs/superpowers/specs/2026-12-07-budget-app-design.md` §5.2, §5.3, §5.6. UI reference: `../budget-tracker-src/UI-SPEC.md` §1, §3.1–3.6, §3A. Previous plan: `docs/superpowers/plans/2026-12-07-obrbudget-foundation.md`.

Out of scope (Plan 3): charts screen, category editing screen, regular payments + notifications, rates API, settings, PIN, own backup, import speed-up.

## Global Constraints

- App `ObrBudget`, applicationId `ua.obr.budget`, Dart package `obr_budget`, `minSdk 24`, Android only.
- Money is `int` minor units; fiat 2 decimals, `ct:*` 8. No `double` holds an amount; conversion only via `convertMinor` (rounded once, half away from zero).
- Every write sets `modified = clock().toUtc().toIso8601String()`; create also sets `created`; uids are UUID v4; delete is soft (`isRemoved = true`). Reads exclude removed rows.
- Operation dates are `YYYY-MM-DD` local calendar dates; week starts Monday.
- Base currency = setting `defaultCurrency` (fallback `UAH`). Transaction keeps three amounts: in account currency (balance source), in real currency (only when different), in base currency at save time (statistics).
- Archived accounts are hidden from lists and pickers and excluded from «Загалом» (Plan 1 ruling).
- Ukrainian UI text exactly as written in this plan. Palette from `lib/app/theme.dart` (`AppColors`). Icons only via `iconFor(key)` / `AppIcons` (`lib/app/icons.dart`); a new icon key must be added there with its Phosphor codepoint.
- Raw SQL column names are snake_case (`is_removed`, `account_uid`…).
- Widget tests that touch the DB use `settleDb` / `disposeDb` from `test/support/settle.dart`, never bare `pumpAndSettle`.
- **Commits:** this is the owner's personal repo; Plan 1 committed per task on a feature branch. Before Task 1 ask the owner once whether to commit per task or leave changes staged only (memory `no-commits-staged-only` covers work repos); follow the answer for every "Commit" step.
- Real backup data never enters git or tests.

## Review Focus

1. **Editing a transaction** (amount, account, category, date) → account balances, «Загалом», home totals and the list all show the new values at once; the old values are gone. (Task 2 repo test, Task 8 widget test)
2. **A transaction in another currency than its account** (USD expense paid from a UAH card) → account amount and base amount converted with the stored rates; if a needed rate is missing the form refuses to save and says `Немає курсу USD → UAH`. (Tasks 1, 2, 8)
3. **Deleting** a transaction or transfer → gone from balances, lists and category totals; a transfer to the same account, or with a zero/negative amount, is rejected with a message. (Tasks 2, 3, 11)
4. **Period navigation across boundaries** → month from 31 Jan + 1 = February (28/29 days), week crossing New Year, year back from 2024; labels match the old app (`7 груд. - 13 груд.`, `Грудень 2026`). (Task 1)
5. **Double taps on save buttons** («Додати», «Зберегти», «Почати з нуля») → exactly one record created. (Tasks 4, 8, 10, 11)

---

## File Structure

```
lib/
  core/period/period.dart          # + shiftAnchor
  core/period/labels.dart          # periodLabel, dayHeader, dateChipLabel (own month tables)
  core/money/calc.dart             # evalExpression
  core/money/convert.dart          # + crossRate
  core/balance/shares.dart         # CategoryShare, sharesOf
  data/repo/categories_repo.dart   # CategoryDraft, CategoriesRepo
  data/repo/txn_repo.dart          # TxnDraft, TxnRepo, MissingRateException
  data/repo/transfer_repo.dart     # TransferDraft, TransferRepo, TransferValidationException
  data/repo/accounts_repo.dart     # + create(..., openingBalance), archive
  data/repo/defaults.dart          # seedFreshStart, kDefaultCategories
  app/app_drawer.dart
  app/router.dart                  # new routes
  features/home/home_state.dart    # HomeFilter, homeFilterProvider, homeDataProvider
  features/home/home_screen.dart
  features/home/donut_chart.dart
  features/start/start_card.dart   # empty state shared by home/accounts
  features/txn/txn_form_screen.dart
  features/txn/calculator_screen.dart
  features/txn/txn_details_screen.dart
  features/txn/txn_list_screen.dart
  features/txn/category_txns_screen.dart
  features/accounts/account_form_screen.dart
  features/transfers/transfer_form_screen.dart
  features/transfers/transfer_history_screen.dart
  providers.dart                   # + repo providers
test/ mirrors lib/ (core/*, data/*, widget/*)
```

---

### Task 1: Core helpers — period navigation, labels, calculator, shares, cross rate

**Files:**
- Modify: `lib/core/period/period.dart`, `lib/core/money/convert.dart`
- Create: `lib/core/period/labels.dart`, `lib/core/money/calc.dart`, `lib/core/balance/shares.dart`
- Test: `test/core/period_nav_test.dart`, `test/core/labels_test.dart`, `test/core/calc_test.dart`, `test/core/shares_test.dart`, `test/core/money_test.dart` (add cross-rate group)

**Interfaces:**
- Produces:
  - `DateTime shiftAnchor(PeriodKind k, DateTime anchor, int delta)` — day ±delta days; week ±7·delta days; month: same day clamped to month length; year: same day clamped (29 Feb → 28 Feb).
  - `String periodLabel(PeriodKind? k, Period p)` — `k == null` means custom range.
  - `String dayHeader(String isoDate)` → `7 грудня 2026 р. (пн)`.
  - `String dateChipLabel(String isoDate, DateTime today)` → `сьогодні` / `вчора` / `два дні тому` / `` (else).
  - `int? evalExpression(String expr, String currencyCode)` — tokens: digits, `,` or `.` decimal, `+ - × ÷ %` (`%` = percent of the left operand: `200+10%` = 220), standard precedence (× ÷ before + −), unary minus; result rounded half away from zero to the currency's minor units; `null` on syntax error or division by zero.
  - `class CategoryShare { final String categoryUid; final int amount; final int percent; }`, `List<CategoryShare> sharesOf(Map<String, int> totals)` — sorted by amount desc then uid; `percent = round(amount·100/total)`; empty when total ≤ 0.
  - `double? crossRate(String from, String to, Map<String, double> ratesToBase, String base)` — `1` if equal; `ratesToBase[from]` if `to == base`; `1/ratesToBase[to]` if `from == base`; else `ratesToBase[from]/ratesToBase[to]`; `null` if any needed rate missing or zero.

Month tables (own, no intl): nominative `Січень Лютий Березень Квітень Травень Червень Липень Серпень Вересень Жовтень Листопад Грудень`; genitive `січня лютого березня квітня травня червня липня серпня вересня жовтня листопада грудня`; short `січ. лют. бер. квіт. трав. черв. лип. серп. вер. жовт. лист. груд.`; weekdays `пн вт ср чт пт сб нд`.

- [ ] **Step 1: Write failing tests**

```dart
// period_nav_test.dart
expect(shiftAnchor(PeriodKind.month, DateTime(2026, 1, 31), 1), DateTime(2026, 2, 28));
expect(shiftAnchor(PeriodKind.month, DateTime(2028, 3, 31), -1), DateTime(2028, 2, 29));
expect(shiftAnchor(PeriodKind.week, DateTime(2026, 12, 30), 1), DateTime(2027, 1, 6));
expect(periodFor(PeriodKind.week, shiftAnchor(PeriodKind.week, DateTime(2026, 12, 30), 1)), const Period('2027-01-04', '2027-01-10'));
expect(shiftAnchor(PeriodKind.year, DateTime(2024, 2, 29), -1), DateTime(2023, 2, 28));
expect(shiftAnchor(PeriodKind.day, DateTime(2026, 3, 1), -1), DateTime(2026, 2, 28));
// labels_test.dart
expect(periodLabel(PeriodKind.week, const Period('2026-12-07', '2026-12-13')), '7 груд. - 13 груд.');
expect(periodLabel(PeriodKind.week, const Period('2026-12-28', '2027-01-03')), '28 груд. 2026 - 3 січ. 2027');
expect(periodLabel(PeriodKind.month, const Period('2026-12-01', '2026-12-31')), 'Грудень 2026');
expect(periodLabel(PeriodKind.year, const Period('2026-01-01', '2026-12-31')), '2026');
expect(periodLabel(PeriodKind.day, const Period('2026-12-07', '2026-12-07')), '7 грудня 2026 р.');
expect(periodLabel(null, const Period('2026-11-03', '2026-12-07')), '3 лист. - 7 груд.');
expect(dayHeader('2026-12-07'), '7 грудня 2026 р. (пн)');
expect(dateChipLabel('2026-12-06', DateTime(2026, 12, 7)), 'вчора');
expect(dateChipLabel('2026-12-05', DateTime(2026, 12, 7)), 'два дні тому');
// calc_test.dart
expect(evalExpression('100+50×2', 'UAH'), 20000);
expect(evalExpression('1 200,5−0,5', 'UAH'), 120000);
expect(evalExpression('200+10%', 'UAH'), 22000);
expect(evalExpression('10÷3', 'UAH'), 333);
expect(evalExpression('-5+10', 'UAH'), 500);
expect(evalExpression('1÷0', 'UAH'), isNull);
expect(evalExpression('2++', 'UAH'), isNull);
expect(evalExpression('0,000001', 'ct:BTC'), 100);
// shares_test.dart
expect(sharesOf({'a': 1200, 'b': 650, 'c': 480}).map((s) => (s.categoryUid, s.percent)), [('a', 52), ('b', 28), ('c', 21)]);
expect(sharesOf({}), isEmpty);
expect(sharesOf({'a': 0}), isEmpty);
// money_test.dart (cross rate)
final r = {'USD': 44.5, 'EUR': 51.9};
expect(crossRate('USD', 'UAH', r, 'UAH'), 44.5);
expect(crossRate('UAH', 'USD', r, 'UAH'), closeTo(1 / 44.5, 1e-12));
expect(crossRate('EUR', 'USD', r, 'UAH'), closeTo(51.9 / 44.5, 1e-12));
expect(crossRate('GBP', 'UAH', r, 'UAH'), isNull);
```

- [ ] **Step 2: Run** `flutter test test/core` → FAIL (undefined names).
- [ ] **Step 3: Implement** the signatures above. `evalExpression`: tokenize after removing spaces/NBSP and mapping `,`→`.`; evaluate on decimal strings scaled by `10^(decimals+6)` as `BigInt` (no `double`), round once at the end.
- [ ] **Step 4: Run** `flutter test test/core` → PASS; `flutter analyze` → No issues.
- [ ] **Step 5: Commit** `feat(core): period navigation, Ukrainian labels, calculator, shares, cross rate`.

---

### Task 2: Categories and transaction repositories

**Files:**
- Create: `lib/data/repo/categories_repo.dart`, `lib/data/repo/txn_repo.dart`
- Modify: `lib/providers.dart`
- Test: `test/data/txn_repo_test.dart`, `test/data/categories_repo_test.dart`

**Interfaces:**
- Consumes: `AppDatabase`, `Clock`/`stamp` (`lib/data/repo/clock.dart`), `convertMinor`, `crossRate` (Task 1), `computeSummary` (`lib/data/repo/summary.dart`).
- Produces:
  - `class CategoryDraft { String type; String title; String icon; int color; int? limitAmount; int position; }`
  - `CategoriesRepo(AppDatabase db, {Clock clock})`: `Future<String> create(CategoryDraft d)`, `Stream<List<Category>> watchByType(String type)` (not removed, not archived; order: `lastUse` desc with nulls last, then `position`, then `title`), `Future<Category?> byUid(String uid)`.
  - `class TxnDraft { String type; String accountUid; String? categoryUid; String date; int amount; String currencyCode; String comment; }` — `amount` > 0 in `currencyCode` minor units.
  - `class MissingRateException implements Exception { final String from, to; String get message => 'Немає курсу $from → $to'; }`
  - `TxnRepo(AppDatabase db, {Clock clock})`: `Future<String> create(TxnDraft d)`, `Future<void> update(String uid, TxnDraft d)`, `Future<void> remove(String uid)`, `Future<String> duplicate(String uid, {required String date})`, `Future<Txn?> byUid(String uid)`, `Stream<List<Txn>> watchBetween(Period p, {String? type, String? accountUid, String? categoryUid})` (not removed; order date desc, created desc).
  - Providers in `lib/providers.dart`: `categoriesRepoProvider`, `txnRepoProvider`.
- Rules: amounts resolved at save from the account's currency A, base B (setting) and draft currency C: `amountInAccountCurrency = C == A ? amount : convertMinor(amount, C, A, crossRate(C, A, ratesToBase, B))`; `realCurrencyCode/amountInRealCurrency` set only when `C != A`; `amountInDefaultCurrency = C == B ? amount : convertMinor(amount, C, B, crossRate(C, B, …))`; a needed rate that is `null` → `MissingRateException(C, A or B)` and nothing written. `create`/`update`/`duplicate` also set the category's `lastUse = max(lastUse, date)`, and `create`/`duplicate` add 1 to `useCount`, in the same DB transaction. `duplicate` re-resolves nothing: it copies all three stored amounts as they are. `amount <= 0` → `ArgumentError`.

- [ ] **Step 1: Failing tests** (in-memory DB, fixed clock; seed account `card` UAH, `usd` USD, rate USD→UAH 44.5, category `cafe`):

```dart
final uid = await txns.create(const TxnDraft(type: 'Expense', accountUid: 'card', categoryUid: 'cafe', date: '2026-12-07', amount: 35000, currencyCode: 'UAH', comment: ''));
expect((await computeSummary(db)).allBalances['card'], -35000);
await txns.update(uid, const TxnDraft(type: 'Expense', accountUid: 'card', categoryUid: 'cafe', date: '2026-12-07', amount: 50000, currencyCode: 'UAH', comment: 'обід'));
expect((await computeSummary(db)).allBalances['card'], -50000);
// foreign currency from a UAH account
final f = await txns.create(const TxnDraft(type: 'Expense', accountUid: 'card', categoryUid: 'cafe', date: '2026-12-07', amount: 1000, currencyCode: 'USD', comment: ''));
final t = (await txns.byUid(f))!;
expect(t.amountInAccountCurrency, 44500); expect(t.realCurrencyCode, 'USD'); expect(t.amountInRealCurrency, 1000); expect(t.amountInDefaultCurrency, 44500);
// missing rate refuses and writes nothing
await expectLater(txns.create(const TxnDraft(type: 'Expense', accountUid: 'card', date: '2026-12-07', amount: 100, currencyCode: 'GBP', comment: '')), throwsA(isA<MissingRateException>()));
// remove is soft and leaves balances
await txns.remove(uid);
expect((await txns.watchBetween(const Period('2026-12-01', '2026-12-31')).first).map((t) => t.uid), [f]);
// duplicate copies with a new uid and date
final d = await txns.duplicate(f, date: '2026-12-08');
expect(d, isNot(f)); expect((await txns.byUid(d))!.amountInAccountCurrency, 44500);
// category usage
expect((await cats.byUid('cafe'))!.lastUse, '2026-12-08');
```

`categories_repo_test.dart`: three categories with `lastUse` `null`, `'2026-12-01'`, `'2026-12-05'` → `watchByType('Expense').first` order is `2026-12-05`, `2026-12-01`, `null`; archived and removed are excluded.

- [ ] **Step 2: Run** `flutter test test/data/txn_repo_test.dart test/data/categories_repo_test.dart` → FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** → PASS; full `flutter test` → PASS.
- [ ] **Step 5: Commit** `feat(data): transaction and category repositories`.

---

### Task 3: Transfers and account opening balance

**Files:**
- Create: `lib/data/repo/transfer_repo.dart`
- Modify: `lib/data/repo/accounts_repo.dart`, `lib/providers.dart`
- Test: `test/data/transfer_repo_test.dart`, `test/data/repo_test.dart` (add cases)

**Interfaces:**
- Produces:
  - `class TransferDraft { String fromAccountUid; String toAccountUid; int fromAmount; int toAmount; String date; String comment; }` — currencies are taken from the two accounts.
  - `class TransferValidationException implements Exception { final String message; }`
  - `TransferRepo(AppDatabase db, {Clock clock})`: `Future<String> create(TransferDraft d)`, `Future<void> update(String uid, TransferDraft d)`, `Future<void> remove(String uid)`, `Stream<List<Transfer>> watchBetween(Period p)` (not removed, date desc).
  - Validation messages: same account → `Виберіть різні рахунки`; `fromAmount <= 0 || toAmount <= 0` → `Сума має бути більшою за нуль`; same currency and `fromAmount != toAmount` → `Для рахунків в одній валюті суми мають збігатися`.
  - `AccountsRepo.create(AccountDraft d, {int openingBalance = 0})` — when `openingBalance != 0` also writes an opening transfer (`fromAccountUid = null`, both amounts = openingBalance, both currencies = account currency, `date` = today `isoDate(clock())`), in one DB transaction.
  - `AccountsRepo.setArchived(String uid, bool archived)`.
  - Provider `transferRepoProvider`.

- [ ] **Step 1: Failing tests**: UAH→USD transfer 450000 → 10000 moves balances (`card` −450000, `usd` +10000); `update` to 900000 → 20000 changes both; `remove` restores; each validation message; `create(draft, openingBalance: 500000)` gives balance 500000 and one transfer with `fromAccountUid == null`; `setArchived(uid, true)` hides it from `watchActive()` and from `computeSummary().accounts`.
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** → PASS; full suite PASS.
- [ ] **Step 5: Commit** `feat(data): transfers, opening balance, archiving`.

---

### Task 4: Fresh start with default categories

**Files:**
- Create: `lib/data/repo/defaults.dart`, `lib/features/start/start_card.dart`
- Modify: `lib/features/accounts/accounts_screen.dart` (use `StartCard`)
- Test: `test/data/defaults_test.dart`, `test/widget/accounts_screen_test.dart` (double-tap case)

**Interfaces:**
- Produces:
  - `const kDefaultCategories` (type, title, icon key, color ARGB) — Expense: `Здоров'я heartbeat 0xFFF4333F`, `Дозвілля wallet 0xFF43BEA8`, `Дім house 0xFFFB8A35`, `Кафе forkKnife 0xFFA98AD8`, `Освіта graduationCap 0xFF4A94E0`, `Подарунки gift 0xFFE05C94`, `Продукти харчування shoppingCart 0xFF6AAE43`, `Сім'я users 0xFFF0B20C`, `Тренування barbell 0xFFE8701E`, `Транспорт bus 0xFF2F7AD1`, `Інше question 0xFF8A8A8A`; Income: `Заробітна плата money 0xFF2F7AD1`, `Подарунок gift 0xFFE05C94`, `Відсотки percent 0xFF6AAE43`, `Інше question 0xFF6AAE43`. Positions in this order.
  - `Future<void> seedFreshStart(AppDatabase db, {Clock clock})` — in one DB transaction: if no non-removed account exists, create `Головний` (UAH, icon `money`, color `0xFF9BB38C`); if no non-removed category exists, insert `kDefaultCategories`; set `defaultCurrency` = `UAH` if absent. Idempotent.
  - `class StartCard extends ConsumerStatefulWidget` — `Ще немає рахунків`, buttons `Імпортувати з бекапу` (→ `/import`) and `Почати з нуля` (calls `seedFreshStart`; button disabled while running).

- [ ] **Step 1: Failing tests**: `seedFreshStart` twice → 1 account, 15 categories; with an imported DB (accounts and categories present) → nothing added. Widget: two quick taps on `Почати з нуля` (tap, tap, then `settleDb`) → exactly one `Головний`.
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** → PASS.
- [ ] **Step 5: Commit** `feat: fresh start seeds default categories once`.

---

### Task 5: App shell — drawer and routes

**Files:**
- Create: `lib/app/app_drawer.dart`
- Modify: `lib/app/router.dart`, `lib/features/accounts/accounts_screen.dart`, `lib/features/import/import_screen.dart`
- Test: `test/widget/drawer_test.dart`, `test/smoke_test.dart`

**Interfaces:**
- Produces routes (go_router): `/` home (initial), `/accounts`, `/accounts/new`, `/accounts/:uid/edit`, `/import`, `/transactions`, `/tx/new` (query `type=Expense|Income`, optional `account`), `/tx/:uid`, `/tx/:uid/edit`, `/category/:uid` (query `type`, `from`, `to`), `/transfers`, `/transfers/new`, `/transfers/:uid/edit`, `/calculator` (query `currency`, `value`; pops `int?`).
- `AppDrawer` items (UI-SPEC §2 subset): header «ObrBudget»; `Головна` → `/`, `Рахунки` → `/accounts`, `Імпорт з бекапу` → `/import`. Top-level screens (home, accounts) show the drawer; others show «←».
- Until Tasks 6–11 land, unimplemented routes render `Scaffold(body: Center(child: Text('Скоро')))` placeholders that later tasks replace.

- [ ] **Step 1: Failing tests**: smoke test starts on `/` and finds the drawer button; opening the drawer shows the three items; tapping `Рахунки` shows title `Рахунки`.
- [ ] **Step 2–4:** FAIL → implement → PASS.
- [ ] **Step 5: Commit** `feat(ui): navigation drawer and routes`.

---

### Task 6: Home data and donut

**Files:**
- Create: `lib/features/home/home_state.dart`, `lib/features/home/donut_chart.dart`
- Test: `test/data/home_state_test.dart`, `test/widget/donut_chart_test.dart`

**Interfaces:**
- Produces:
  - `class HomeFilter { final String type; final PeriodKind? kind; final DateTime anchor; final Period? custom; final String? accountUid; Period get period; }` (default: `Expense`, `PeriodKind.week`, today, no account = «Загалом»).
  - `final homeFilterProvider = NotifierProvider<HomeFilterNotifier, HomeFilter>` with `setType(String)`, `setKind(PeriodKind)`, `shift(int delta)`, `setCustom(Period)`, `setAccount(String?)`.
  - `class HomeRow { final CategoryShare share; final Category? category; }`, `class HomeData { final Period period; final String label; final int total; final List<HomeRow> rows; final String baseCurrency; }`
  - `final homeDataProvider = StreamProvider<HomeData>` — re-runs on changes to txns/categories/accounts/settings and on filter change; uses `categoryTotals` over non-removed txns, optionally filtered by `accountUid`; amounts in base currency.
  - `class DonutChart extends StatelessWidget { const DonutChart({required List<(int value, Color color)> segments, required String centerText}); }` — `CustomPainter` ring (stroke ≈ 22% of diameter, 2° white gaps between segments, grey ring when empty), center text 32sp; `Semantics(label: centerText)`. Reason for no fl_chart: Plan 1 hit a third-party package (`phosphor_flutter`) that no longer compiles on Flutter 3.50; a 60-line painter carries no such risk.

- [ ] **Step 1: Failing tests** — seeded DB (UAH account `card`, USD account `usd` with rate 44.5; categories `cafe`, `house` Expense, `sal` Income): cafe 18000 on `2026-12-06` and 22000 on `2026-12-07`, house 120000 on `2026-12-05`, income 2500000 on `2026-12-01`, all on `card`; plus a cafe expense of 1000 USD-cents on `usd` dated `2026-11-20` (base 44500). Initial filter overridden to anchor `2026-12-07`:
  - week → label `7 груд. - 13 груд.`, rows `[(cafe, 22000, 100)]`, total 22000;
  - `setKind(month)` → label `Грудень 2026`, rows `[(house, 120000, 75), (cafe, 40000, 25)]`, total 160000;
  - `setType('Income')` → rows `[(sal, 2500000, 100)]`;
  - back to Expense, `shift(-1)` → `Листопад 2026`, rows `[(cafe, 44500, 100)]`; `setAccount('card')` → rows empty, total 0.
  - Donut widget: `find.bySemanticsLabel('3\u00A0425\u00A0₴')` found; with `segments: []` it renders without throwing.
- [ ] **Step 2–4:** FAIL → implement → PASS.
- [ ] **Step 5: Commit** `feat(home): filter state, category totals provider, donut chart`.

---

### Task 7: Home screen

**Files:**
- Create: `lib/features/home/home_screen.dart`
- Modify: `lib/app/router.dart` (`/` → `HomeScreen`)
- Test: `test/widget/home_screen_test.dart`

Layout per UI-SPEC §3.1/§3A: green app bar with ☰, centre `Загалом ▾` (or account title) + balance (`computeSummary` total, or the account balance), right icon → `/transactions`; tabs `ВИТРАТИ` / `ДОХІД`; white card with period tabs `День Тиждень Місяць Рік Період` (Період opens `showDateRangePicker`), navigator `‹ label ›` (› hidden when the period contains today), donut with total, yellow FAB → `/tx/new?type=<type>`; under the card one white row per category: icon circle in category colour, title, `NN%`, amount. Row tap → `/category/:uid?type=…&from=…&to=…`. Empty period: dashed box `Почніть додавати транзакції, щоб переглянути статистику`. No accounts at all → `StartCard`. `Загалом ▾` opens dialog `Виберіть рахунок` listing `Загалом` + active accounts with balances, buttons `СКАСУВАТИ` / `ВИБРАТИ`.

- [ ] **Step 1: Failing widget tests**: seeded DB → `Загалом`, total text, `ВИТРАТИ`, `Тиждень` selected, category row `Кафе` with `100%`; tap `Місяць` → label `Грудень 2026` and two rows; tap `ДОХІД` → income row; tap `‹` → `Листопад 2026` and the empty-state text; empty DB → `Ще немає рахунків`.
- [ ] **Step 2–4:** FAIL → implement → PASS.
- [ ] **Step 5: Commit** `feat(home): home screen`.

---

### Task 8: Transaction form and calculator

**Files:**
- Create: `lib/features/txn/txn_form_screen.dart`, `lib/features/txn/calculator_screen.dart`
- Modify: `lib/app/router.dart`
- Test: `test/widget/txn_form_test.dart`, `test/widget/calculator_test.dart`

**Interfaces:**
- Consumes: `TxnRepo`, `CategoriesRepo`, `evalExpression`, `parseMoney`, `formatMoney`, `dateChipLabel`, `crossRate`, `MissingRateException`.
- `TxnFormScreen({String? editUid, String initialType = 'Expense', String? accountUid})`.

Behaviour (UI-SPEC §3.3 + «Форма транзакції: поведінка»): title `Додати транзакції` (edit: `Редагувати транзакцію`); tabs `ВИТРАТИ`/`ДОХІД`; amount field (system number keyboard, `parseMoney`) + currency button (account currency, base currency and every currency with a rate to base; default = account currency) + calculator icon (→ `/calculator`, result fills the field); `Рахунок` (default: last used account in this session, else first active) opens `Виберіть рахунок`; `Категорії` grid 4×2 of `watchByType(type)`, 8th cell `Більше` opens the full list; selected category moves first and renders as a filled rounded square; date chips `сьогодні`/`вчора`/`два дні тому` + calendar icon (`showDatePicker`); `Коментувати` field; yellow `Додати` (edit: `Зберегти`) disabled until amount > 0 and a category is chosen, and disabled while saving. Errors: `MissingRateException.message` / `ArgumentError` shown in a red `SnackBar`; nothing saved. After save → `context.pop()`.

Calculator (UI-SPEC §3.4): keys `C ± % ÷ / 7 8 9 × / 4 5 6 − / 1 2 3 + / , 0 ⌫ =`, expression line above the result; `=` evaluates with `evalExpression`; the back arrow pops the last valid result (minor units) or `null`.

- [ ] **Step 1: Failing widget tests**: enter `350`, tap `Кафе`, tap `Додати` → one txn of 35000 UAH on the default account and the screen pops; `Додати` disabled before choosing a category; double tap `Додати` → still one txn; edit an existing txn to `500` → stored 50000 and the accounts total updates; currency `USD` with no USD rate → SnackBar `Немає курсу USD → UAH` and no txn; chip `вчора` → date `today−1`. Calculator: tap `1 0 0 + 5 0 × 2 =` → shows `200`; pop returns 20000.
- [ ] **Step 2–4:** FAIL → implement → PASS.
- [ ] **Step 5: Commit** `feat(txn): transaction form and calculator`.

---

### Task 9: Transaction details, list, category screen

**Files:**
- Create: `lib/features/txn/txn_details_screen.dart`, `lib/features/txn/txn_list_screen.dart`, `lib/features/txn/category_txns_screen.dart`
- Modify: `lib/app/router.dart`
- Test: `test/widget/txn_list_test.dart`, `test/widget/txn_details_test.dart`

Details (UI-SPEC §3A «Деталі транзакції»): ← `Деталі транзакції` ✏️(→ edit); `Сума` (account currency; if a real currency exists, also `(<real amount>)`), `Рахунок`, `Категорія`, `Дата` (`dayHeader`), `Коментар` if not empty; `КОПІЮВАТИ` (duplicate with today's date, then open the copy) and red `ВИДАЛИТИ` (confirm dialog `Видалити транзакцію?` `НІ`/`ТАК`, soft delete, pop); footer `Створено <dd.MM.yyyy о HH:mm>` from `created` in local time.

List (§3A «Список транзакцій»): ← `Транзакції` + `Загалом ▾`; tabs `ВИТРАТИ`/`ДОХІД`; period tabs + navigator (shares `HomeFilter` logic but its own provider instance); row `Загалом: <sum>` with filter (bottom sheet `Фільтри`: category multi-select, `СКИНУТИ ВСЕ`/`ЗАСТОСУВАТИ`) and sort (popup `За датою`/`За сумою`); search icon in the app bar filters by comment or category title (case-insensitive, contains); groups by day with `dayHeader`, one light card (`0xFFF3F5F3`) per day with rows (icon, category title bold, account title grey, amount right); empty → `За вибраний період не було транзакцій`; row tap → `/tx/:uid`; FAB → `/tx/new`.

Category screen (§3A): app bar shows category title uppercased and its period sum; list like above restricted to the category.

Sorting: `За датою` (default) = day groups, newest day first, newest `created` first inside a day; `За сумою` = one flat list without day headers, biggest base amount first.

- [ ] **Step 1: Failing widget tests**: list shows two day headers in date-desc order; `За сумою` shows no day headers and the biggest amount first; search `обід` keeps only the commented txn; filter one category → only its rows, `Загалом:` updates; details `ВИДАЛИТИ`→`ТАК` removes the row and the balance change is reverted; `КОПІЮВАТИ` creates a second identical row dated today.
- [ ] **Step 2–4:** FAIL → implement → PASS.
- [ ] **Step 5: Commit** `feat(txn): details, list with filter/sort/search, category view`.

---

### Task 10: Account create / edit / archive

**Files:**
- Create: `lib/features/accounts/account_form_screen.dart`
- Modify: `lib/features/accounts/accounts_screen.dart` (row tap → edit, FAB → `/accounts/new`, buttons `Історія переказів` → `/transfers`, `Новий переказ` → `/transfers/new`), `lib/app/router.dart`
- Test: `test/widget/account_form_test.dart`

Form (UI-SPEC §3A «Додати рахунок»): title `Додати рахунок` / `Редагувати рахунок`; opening balance + currency (currency editable only when creating); `Назва рахунку` (required, red hint `Введіть назву рахунку` on save attempt); `Значки` grid of account icon keys (`money wallet creditCard bank gift piggyBank vault coins currencyDollar currencyEur currencyGbp currencyBtc currencyEth deviceMobile`), selected one on a white raised square; `Колір` row of 7 colours (`0xFFF4333F 0xFF6AAE43 0xFF2F7AD1 0xFFF0B20C 0xFFE05C94 0xFF9BB38C 0xFF4A94E0`), required, red hint `Виберіть колір рахунку`; switch `Не включати до загального балансу`; `Примітка`; yellow `Додати`/`Зберегти` (disabled while saving). Edit mode adds `В АРХІВ` (or `З АРХІВУ`) and red `ВИДАЛИТИ` (confirm `Видалити рахунок?`; only allowed when the balance is 0, otherwise SnackBar `Спочатку обнуліть баланс рахунку`). Opening balance is not editable after creation (balance changes go through transactions/transfers).

- [ ] **Step 1: Failing widget tests**: create `Картка`, UAH, opening `5000` → list shows `Картка 5 000 ₴` and total +5000; save without title shows the hint and creates nothing; edit title → list shows the new title; archive → disappears from the list and total; delete with non-zero balance → SnackBar, still present.
- [ ] **Step 2–4:** FAIL → implement → PASS.
- [ ] **Step 5: Commit** `feat(accounts): create, edit, archive, delete`.

---

### Task 11: Transfers — form and history

**Files:**
- Create: `lib/features/transfers/transfer_form_screen.dart`, `lib/features/transfers/transfer_history_screen.dart`
- Modify: `lib/app/router.dart`
- Test: `test/widget/transfer_test.dart`

Form (UI-SPEC §3A «Переказ»): ← `Створити переказ` / `Редагувати переказ`; `Переказ з рахунку` / `Перевести на рахунок` open `Виберіть рахунок` (active accounts with balances), the chosen account's balance in grey below; `Сума переказу` in the source currency; when currencies differ a second field `Сума зарахування` in the target currency, prefilled from `crossRate` (editable; empty if no rate); `Дата` (today, calendar); `Коментувати`; yellow `Додати`/`Зберегти` (disabled while saving). Fewer than two active accounts → dialog `Для створення переказу потрібно щонайменше два активні рахунки.` `Закрити` (UI-SPEC §3.5). `TransferValidationException.message` → red SnackBar.

History (§3A «Історія переказів»): ← `Перекази`; period tabs + navigator; groups by day; row: ↓ arrow, `from` over `to`, amount right (`2 000 ₴`, or `100 $ ← 4 500 ₴` when currencies differ); opening balances: `$` circle, account title over `Початковий баланс`, `+ 5 000 ₴`; row tap → edit (opening balances not editable); FAB → `/transfers/new`.

- [ ] **Step 1: Failing widget tests**: transfer `Головний → Картка` 2000 → both balances change; UAH → USD account with rate 44.5 prefills `Сума зарахування` = `100` for `4 450`; same account chosen twice → SnackBar `Виберіть різні рахунки`; history shows the transfer and an opening balance row `Початковий баланс`; only one account → the two-accounts dialog.
- [ ] **Step 2–4:** FAIL → implement → PASS.
- [ ] **Step 5: Commit** `feat(transfers): transfer form and history`.

---

### Task 12: On-device check

- [ ] **Step 1:** `flutter analyze` → No issues; `flutter test` → all pass.
- [ ] **Step 2:** `flutter build apk --debug`; `adb install -r …` (data from the imported backup stays).
- [ ] **Step 3:** On the phone walk through: home week/month/year with the imported data (compare month totals per category with the old app for one month the owner picks); add an expense in UAH and one in USD; edit and delete one; copy one; transfer between two accounts and check both balances; create and archive a test account; confirm «Загалом» on home equals the accounts screen.
- [ ] **Step 4:** Remove test records created in Step 3 through the UI (delete txns/transfers, delete the test account).
- [ ] **Step 5:** Record findings; fix any defect with a failing test first; commit `fix: …` per defect.
