# Dark theme + balance chart Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A switchable dark theme and a «БАЛАНС» tab in «Діаграми» showing the total money at the end of each month/year.

**Architecture:** Colours that differ between themes move from `AppColors` constants into an `AppPalette` `ThemeExtension` read via `AppPalette.of(context)`; `MaterialApp.themeMode` follows the `theme` setting. The balance series is a pure Flutter-free function over the existing `TxnRec`/`TransferRec`/`AccountRec` records, reusing `accountBalances` and `totalInBase`; the charts screen feeds it and draws it with the existing `BarChart`.

**Tech Stack:** Flutter 3.50 (`material_ui`), Riverpod 3, drift.

**Spec:** `docs/superpowers/specs/2026-12-16-dark-theme-balance-chart-design.md`

## Global Constraints

- UI imports `package:material_ui/material_ui.dart`; Ukrainian copy exactly as written here.
- Base currency is UAH; foreign accounts are converted at **today's** rate (rates table, `toCode = 'UAH'`).
- Counted accounts: not removed, not `ignoreInBalance`; archived accounts **are** counted.
- Money is int minor units; conversion via existing `convertMinor` (inside `totalInBase`).
- Tests: seed before `pumpApp`, `settleDb`, `usePhoneSize`, no `pumpAndSettle`.
- Commits end with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

## Review Focus

1. Theme switch while a screen is open: colours change without restart (test: switch in settings, the settings Scaffold background changes).
2. Unknown `theme` value in settings → falls back to Системна (covered by `Prefs` parsing test).
3. Balance in months after today (rest of the current year) → no bar, not a zero bar.
4. An account whose currency has no rate → left out of the bars, `Без курсу: …` note shown.
5. Balance tab with the weeks/days grouping previously selected → switches to «по місяцях».

---

### Task 1: Dark theme

**Files:**
- Modify: `lib/app/theme.dart`, `lib/main.dart`, `lib/data/repo/settings_repo.dart` (`Prefs.theme`), `lib/features/settings/settings_screen.dart`, every widget using `AppColors.text|textSecondary|background|card|accentText`
- Test: `test/widget/theme_test.dart`

**Interfaces:**
- Produces: `class AppPalette extends ThemeExtension<AppPalette>` with `final Color text, textSecondary, background, card, accentText;`, `static const light`, `static const dark`, `static AppPalette of(BuildContext c)`; `ThemeData buildTheme(Brightness b)`; `Prefs.theme` (`AppTheme`, default `system`).

- [ ] **Step 1: Failing tests** in `test/widget/theme_test.dart`:
  - `Темна` chosen under `Тема` in «Налаштування» → `t.widget<MaterialApp>(find.byType(MaterialApp)).themeMode == ThemeMode.dark`, and the settings `Scaffold`'s resolved background (`Theme.of(context).scaffoldBackgroundColor`) equals `AppPalette.dark.background`; a fresh app over the same DB opens home already dark.
  - `Світла` → `ThemeMode.light`; default (no setting, or value `'neon'`) → `ThemeMode.system`, subtitle `Системна`.
  - Guard test: no file under `lib/features/` contains `AppColors.text`, `AppColors.textSecondary`, `AppColors.background`, `AppColors.card` or `AppColors.accentText` (read files with `dart:io`).
- [ ] **Step 2:** Run `flutter test test/widget/theme_test.dart` → FAIL.
- [ ] **Step 3: Implement.** Light palette = current `AppColors` values. Dark: background `0xFF1C1D1A`, card `0xFF292A25`, text `0xFFE9E7DF`, textSecondary `0xFFA6A39B`, accentText `0xFF6CC79D`. `buildTheme` registers the palette in `extensions` and uses it for scaffold/card/text colours; `primary`, `secondary`, `error` stay constants. `main.dart`: `theme: buildTheme(Brightness.light)`, `darkTheme: buildTheme(Brightness.dark)`, `themeMode` from `prefsProvider`. Settings item `Тема` with `Системна / Світла / Темна` dialog (same pattern as «Перший день тижня»). Replace the five colour usages with `AppPalette.of(context).x` (drop `const` where needed); chart colours that sit on the background follow the palette.
- [ ] **Step 4:** `flutter test` (full) and `flutter analyze` → all pass / No issues.
- [ ] **Step 5: Commit** `feat(theme): dark theme with a Тема setting`.

### Task 2: Balance series (pure)

**Files:**
- Create: `lib/core/charts/balance_series.dart`
- Test: `test/core/balance_series_test.dart`

**Interfaces:**
- Consumes: `Bucket` (`lib/core/charts/buckets.dart`), `accountBalances`, `totalInBase`, `AccountRec`, `TxnRec`, `TransferRec` (`lib/core/balance/balance.dart`).
- Produces: `List<int?> balanceBars(List<Bucket> buckets, List<AccountRec> accounts, List<TxnRec> txns, List<TransferRec> transfers, double? Function(String code) rateToBase, {required String today, Set<String>? missingRates})` — per bucket the UAH total at `min(bucket.period.to, today)`; `null` for buckets starting after `today`. Also `String balanceBarDate(Bucket b, String today)` → that end date (`YYYY-MM-DD`).

- [ ] **Step 1: Failing test** with accounts `card` UAH, `usd` USD, `arch` UAH (archived — AccountRec has no archived flag, so it is simply present), `ign` UAH (`ignoreInBalance: true`); rate USD→UAH 41.5; today `2026-03-15`; month buckets of 2026:
  - opening transfer (from null) → `card` 100000 on `2026-01-10`; `arch` income 50000 on `2026-01-15`; `ign` income 999900 on `2026-01-01`; `card` expense 20000 on `2026-02-05`; `usd` income 10000 on `2026-02-20`; transfer `arch`→`card` 50000/50000 on `2026-03-01`.
  - Expect `[150000, 545000, 545000, null × 9]`; `balanceBarDate` = `2026-01-31`, `2026-02-28`, `2026-03-15`.
  - Second test: account `eur` EUR with income 1000 and no rate → `missingRates == {'EUR'}`, totals unchanged.
- [ ] **Step 2:** Run → FAIL (missing file).
- [ ] **Step 3:** Implement by filtering txns/transfers with `date <= end` per bucket and calling `accountBalances` + `totalInBase`.
- [ ] **Step 4:** Run → PASS.
- [ ] **Step 5: Commit** `feat(core): balance series for charts`.

### Task 3: «БАЛАНС» tab

**Files:**
- Modify: `lib/features/charts/charts_screen.dart`
- Test: `test/widget/charts_screen_test.dart`

**Interfaces:**
- Consumes: `balanceBars`, `balanceBarDate` (Task 2); `missingRatesLabel` (`lib/features/accounts/accounts_screen.dart`); `dmy` (`lib/features/reminders/reminders_screen.dart`).

- [ ] **Step 1: Failing widget tests** (seedHomeData + rate USD 44.5, today 2026-12-07):
  - Tab `БАЛАНС` exists; only `по місяцях` and `за роками` are shown; with `по тижнях` selected before, switching to БАЛАНС selects `по місяцях`.
  - Month bars: semantics label `гру: 07.12.2026: <total> ₴` where total = card 25 000 − 180 − 220 − 1 200 = 23 400 ₴ plus usd −10 $ × 44,5 = −445 ₴ → `22${nb}955$nb₴`; November label shows the end date `30.11.2026`; months after December none (year view ends at гру).
  - An archived account with money (seed archived `old` UAH + income) is included in the total.
  - Without the USD rate: note `Без курсу: USD` under the chart.
  - Account picker → `Долари` → bars show only that account (`−445 ₴` in December).
- [ ] **Step 2:** Run → FAIL.
- [ ] **Step 3: Implement.** Type value `'Balance'` in `_ChartTypeTabs` (label `БАЛАНС`). Add stream providers for non-removed transfers and for rates with `toCode = 'UAH'`; accounts = `balancesProvider` `allAccounts` mapped to `AccountRec` (selected account → just that one, counted even if `ignoreInBalance`). One-segment bars in `AppPalette`/primary colour; negative totals draw as zero height but keep the label. Tooltip/semantics `'<label>: <dmy(end)>: <formatMoney(v, 'UAH')>'`. Legend hidden.
- [ ] **Step 4:** `flutter test` (full), `flutter analyze`.
- [ ] **Step 5: Commit** `feat(charts): balance tab`.

### Task 4: Device check

- [ ] Build debug APK, `adb install -r` (data stays), switch Темна/Світла/Системна, open БАЛАНС by months/years, compare the current-month bar with «Загалом» (differs only by archived accounts' money), revert theme to the owner's previous value. No records saved.
