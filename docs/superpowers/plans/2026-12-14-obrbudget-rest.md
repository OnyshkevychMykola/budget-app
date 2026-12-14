# ObrBudget — Plan 3: Charts, categories, regular payments, rates, settings, PIN, backup

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Finish spec §5.6/§5.4/§5.7: charts, category editing, regular payments with auto-add and local notifications, live exchange rates, settings (PIN, first weekday, default period, theme), own backup/restore and «Видалити всі дані», plus a faster import and the deferred review minors of Plans 1–2.

**Architecture:** Same layering as Plans 1–2: pure logic in `lib/core` (schedules, chart buckets, rate parsing), persistence in `lib/data` (schema v2 adds `reminders`; settings via a typed `SettingsRepo`), screens in `lib/features/<feature>`. Side effects that need the platform (HTTP, notifications, file sharing, clock) sit behind small interfaces injected through Riverpod so tests use fakes.

**Tech Stack:** Flutter 3.50 / Dart 3, drift, riverpod 3, go_router, material_ui. New: `http` 1.7, `flutter_local_notifications` 23, `timezone` 0.11, `flutter_timezone` 5, `share_plus` 13, `crypto` 3.

**Spec:** `docs/superpowers/specs/2026-12-07-budget-app-design.md` §5.3–§5.8. UI reference: `../budget-tracker-src/UI-SPEC.md` §3.7–§3.11, §3A. Previous plans: `2026-12-07-obrbudget-foundation.md`, `2026-12-13-obrbudget-daily-use.md`.

## Owner decisions (confirmed by the owner on 2026-12-14: D1 yes, D2 dark theme included, D3 yes, D4 ok)

- **D1 Base currency:** shown in settings as `Основна валюта: UAH`, not changeable in v1. Changing it would need re-pricing every stored `amountInDefaultCurrency`; the owner lives in UAH.
- **D2 Theme:** «Світла / Темна / Системна» is implemented (Task 9), which means every hard-coded `AppColors.*` in widgets moves to theme lookups. If the owner prefers, Task 9 ships light only and the theme row is hidden.
- **D3 Regular-payment frequency:** `Один раз, Щодня, Щотижня, Щомісяця, Кожного кварталу, Щороку`. «Спеціальний період» of the old app is left out of v1.
- **D4 Forgotten PIN:** no recovery (data never leaves the phone); the set-PIN dialog warns `Якщо забудете PIN, доступ можна повернути лише видаливши застосунок.`

## Global Constraints

- App `ObrBudget`, `ua.obr.budget`, Dart package `obr_budget`, `minSdk 24`, Android only; test phone Redmi Note 7 (Android 10).
- Money is `int` minor units; conversion only via `convertMinor`; base currency `UAH` (D1).
- Every synced row has `uid`, `created`, `modified` (UTC ISO-8601), soft delete `isRemoved`; reads exclude removed rows. Raw SQL uses snake_case columns.
- Operation dates `YYYY-MM-DD` local calendar dates; date arithmetic on calendar fields (`DateTime.utc(y, m, d)`), never `Duration` across DST.
- Ukrainian UI text exactly as in this plan; colours from the theme (`AppColors` for light, Task 9 adds dark); icons only through `iconFor` / `AppIcons`.
- Real data never enters git or tests; the app keeps `allowBackup="false"` (Plan 1).
- Network is used only for rates (§5.4). Any failure keeps the last known rates and shows `Не вдалося оновити курси`.
- Every new dependency is added in the task that needs it, and that task builds the debug APK and launches it on the phone before committing (Plan 1 found `phosphor_flutter` broken on Flutter 3.50 only at build time).
- Widget tests: seed data before `pumpApp`; use `settleDb` / `disposeDb` / `usePhoneSize` from `test/support`.
- Commits: one per task on branch `feat/rest` from `main`, messages ending with the usual co-author line (owner's personal repo, Plans 1–2 practice).

## Review Focus

1. **Auto-added regular payments are never duplicated** — app started twice the same day, killed mid-run, or resumed after a week → each due date booked exactly once; a payment starting on the 31st books 30 Apr, 31 May, 28/29 Feb (no drift to the 28th forever). (Task 6)
2. **Restore of a wrong or broken file** (old-app `.mmbackup`, random zip, truncated zip, newer schema) → clear message, current data untouched; a good restore shows the restored data on every screen without restarting, and the pre-restore copy exists. (Task 11)
3. **Rates update failures** (offline, HTTP 500, malformed JSON, missing currency in the answer) → old rates kept, message shown; a manual rate is never overwritten by the API or by re-importing an old backup. (Tasks 2, 12)
4. **PIN** — a wrong PIN never opens the app; returning from background after 60 s asks again; removing or changing the PIN requires the current one; 5 wrong tries lock input for 30 s. (Task 10)
5. **Charts with mixed currencies, archived accounts and sparse data** — bars use base-currency amounts like the home screen; a year with one transaction and an empty week both render without errors and show `Немає даних за цей період`. (Tasks 3, 4)

---

## File Structure

```
lib/
  core/schedule/schedule.dart           # Frequency, occurrencesBetween, nextOccurrence
  core/charts/buckets.dart              # ChartGrouping, Bucket, bucketsFor, overviewBars, stackedBars
  core/rates/rate_sources.dart          # parseNbu, parseCoinGecko, kCryptoIds
  data/db/tables.dart                   # + Reminders; schemaVersion 2 + migration
  data/repo/settings_repo.dart          # SettingsRepo (typed keys)
  data/repo/rates_service.dart          # RatesService.refresh / setManual / resetManual
  data/repo/categories_repo.dart        # + update/setArchived/remove
  data/repo/reminders_repo.dart         # ReminderDraft, RemindersRepo, autoAddDue
  data/backup/own_backup.dart           # exportBackup, readOwnBackup, restoreBackup, deleteAllData
  data/legacy/legacy_importer.dart      # batched upserts
  platform/notifications.dart           # NotificationScheduler (+ fake in tests)
  platform/http_client.dart             # httpClientProvider
  features/charts/charts_screen.dart, bar_chart.dart
  features/categories/categories_screen.dart, category_form_screen.dart
  features/reminders/reminders_screen.dart, reminder_form_screen.dart
  features/settings/settings_screen.dart, rates_screen.dart
  features/pin/pin_screen.dart, pin_gate.dart
  app/theme.dart                        # + dark theme (D2)
```

---

### Task 1: Schema v2 (reminders) and typed settings

**Files:** Modify `lib/data/db/tables.dart`, `lib/data/db/app_database.dart`; Create `lib/data/repo/settings_repo.dart`; Test `test/data/migration_test.dart`, `test/data/settings_repo_test.dart`.

**Interfaces — Produces:**
- Table `Reminders` (`@DataClassName('Reminder')`, `SyncColumns`): `kind` (`reminding`|`regularPayment`), `title`, `type` (`Expense`|`Income`), `accountUid?`, `categoryUid?`, `amount?` (minor units), `currencyCode?`, `period` (`Once|Day|Week|Month|Quarter|Year`), `startDate`, `time` (`HH:mm`), `endDate?`, `addAutomatically` bool, `enabled` bool default true, `lastAddedDate?`, `comment` default `''`.
- `schemaVersion => 2`; `MigrationStrategy(onUpgrade: from < 2 → m.createTable(reminders))`.
- `enum AppTheme { system, light, dark }`; `SettingsRepo(AppDatabase db)` with `Future<int> firstWeekday()` (default `DateTime.monday`), `setFirstWeekday(int)`, `Future<PeriodKind> defaultPeriod()` (default week), `setDefaultPeriod`, `Future<AppTheme> theme()`, `setTheme`, `Future<String?> pinHash()`, `Future<String?> pinSalt()`, `setPin(String hash, String salt)`, `clearPin()`, `Future<DateTime?> ratesUpdatedAt()`, `setRatesUpdatedAt(DateTime)`; `Stream<Map<String,String>> watchAll()`. Keys: `firstWeekday`, `defaultPeriod`, `theme`, `pinHash`, `pinSalt`, `ratesUpdatedAt`. Provider `settingsRepoProvider`, `settingsProvider` (StreamProvider of the map).

- [ ] **Step 1: Failing tests** — migration: create a file DB with the v1 DDL (use drift's `NativeDatabase` + raw `CREATE TABLE` of v1 tables and `PRAGMA user_version = 1`, plus one account row), open `AppDatabase` on it, expect `reminders` table usable and the account row still present. Settings: defaults (`monday`, `week`, `system`, `null` PIN), round-trips of each setter.
- [ ] **Step 2–4:** FAIL → implement (+ `build_runner`) → PASS; full suite PASS.
- [ ] **Step 5: Commit** `feat(data): schema v2 with reminders, typed settings`.

---

### Task 2: Exchange rates — sources, refresh, manual override, screen

**Files:** Create `lib/core/rates/rate_sources.dart`, `lib/platform/http_client.dart`, `lib/data/repo/rates_service.dart`, `lib/features/settings/rates_screen.dart`; Modify `pubspec.yaml` (+`http`), `lib/main.dart` (refresh on start), `lib/app/router.dart` (`/settings/rates`), `android/app/src/main/AndroidManifest.xml` (`INTERNET` permission in main manifest); Test `test/core/rate_sources_test.dart`, `test/data/rates_service_test.dart`, `test/widget/rates_screen_test.dart`.

**Interfaces — Produces:**
- `const kCryptoIds = {'ct:BTC': 'bitcoin', 'ct:ETH': 'ethereum', 'ct:SOL': 'solana'}`.
- `Map<String, double> parseNbu(String json)` — from `[{"cc":"USD","rate":41.5,...}]` → `{'USD': 41.5}`; throws `FormatException` on malformed input.
- `Map<String, double> parseCoinGecko(String json)` — from `{"bitcoin":{"uah":3485608}}` → `{'ct:BTC': 3485608.0}`.
- URLs: `https://bank.gov.ua/NBUStatService/v1/statdirectory/exchange?json`, `https://api.coingecko.com/api/v3/simple/price?ids=bitcoin,ethereum,solana&vs_currencies=uah`.
- `class RatesService(AppDatabase db, http.Client client, SettingsRepo settings, {Clock clock})`: `Future<RefreshResult> refresh({bool force = false})` — skips when `ratesUpdatedAt` < 6 h ago unless `force`; fetches both sources; upserts every received rate into `UAH` with `source: 'api'` **except** rows whose current `source == 'manual'`; sets `ratesUpdatedAt`; on any exception returns `RefreshResult.failed` and changes nothing. `Future<void> setManual(String code, double value)`, `Future<void> resetManual(String code)` (sets source `api` without changing value so the next refresh replaces it). `enum RefreshResult { updated, skipped, failed }`.
- Provider `httpClientProvider` (real `http.Client`), `ratesServiceProvider`.
- Screen `Курси валют` (route `/settings/rates`): rows per currency with rate into UAH, source label (`НБУ` / `CoinGecko` / `Вручну` / `З бекапу`), last update `Оновлено 14.12.2026 о 12:05`; app-bar action `Оновити` (force); row tap → dialog `Курс <CODE> → UAH` with number field, `СКАСУВАТИ` / `ЗБЕРЕГТИ`, and `СКИНУТИ` for manual rows. Failure snack `Не вдалося оновити курси`.

- [ ] **Step 1: Failing tests** (fake `http.Client` via `package:http/testing.dart` `MockClient`): NBU+CoinGecko answers → rates stored with `api`; second `refresh()` within 6 h → `skipped`; HTTP 500 / malformed JSON / socket error → `failed` and rates unchanged; manual USD stays after a refresh; `resetManual` then `refresh` replaces it; screen shows `Вручну` and the snack on failure.
- [ ] **Step 2–4:** FAIL → implement → PASS.
- [ ] **Step 5: Device probe** — `flutter build apk --debug`, install, open `Курси валют`, tap `Оновити` with network on → fresh NBU USD appears.
- [ ] **Step 6: Commit** `feat(rates): NBU and CoinGecko rates with manual override`.

---

### Task 3: Chart buckets (pure)

**Files:** Create `lib/core/charts/buckets.dart`; Test `test/core/buckets_test.dart`.

**Interfaces — Produces:**
- `enum ChartGrouping { years, months, weeks, days }`
- `class Bucket { final Period period; final String label; final String? sublabel; }`
- `List<Bucket> bucketsFor(ChartGrouping g, DateTime anchor, {required String firstDataDate, int firstWeekday = DateTime.monday})`:
  - years → one bucket per year from `firstDataDate`'s year to the anchor year, label `2026`;
  - months → 12 months of the anchor year, labels `січ лют бер кві тра чер лип сер вер жов лис гру`, sublabel null;
  - weeks → every week (by `firstWeekday`) intersecting the anchor month, label `1–7`, sublabel short month (`груд.`);
  - days → 7 days of the anchor week, label day number, sublabel weekday `пн…нд`.
- `String bucketsTitle(ChartGrouping g, DateTime anchor)` → `2026`, `Грудень 2026`, `7 груд. - 13 груд.`; years → `Усі роки`.
- `DateTime shiftChartAnchor(ChartGrouping g, DateTime anchor, int delta)` — months: ±1 year; weeks: ±1 month; days: ±1 week; years: unchanged.
- `class OverviewBar { int income, expense, profit, loss; }` (profit = max(income−expense, 0), loss = max(expense−income, 0)), `List<OverviewBar> overviewBars(List<Bucket> b, List<TxnRec> txns)` — base amounts, removed excluded.
- `List<Map<String, int>> stackedBars(List<Bucket> b, List<TxnRec> txns, String type)` — per bucket `categoryUid → base amount` (`''` for none).

- [ ] **Step 1: Failing tests** — months of 2026 = 12 buckets, first `2026-01-01..2026-01-31`; weeks of Dec 2026 (Monday start) = `30.11–06.12 … 28.12–03.01` (5 buckets, first label `30–6`); days of week `2026-12-07` = 7 buckets with sublabels `пн…нд`; years from `2023-07-07` to 2026 = 4 buckets; overview: income 2 500 000 and expense 160 000 in Dec → `profit 2 340 000, loss 0`; stacked: two categories split; removed txn ignored; empty input → all zeros, no exception.
- [ ] **Step 2–4:** FAIL → implement → PASS.
- [ ] **Step 5: Commit** `feat(core): chart buckets and aggregates`.

---

### Task 4: Charts screen

**Files:** Create `lib/features/charts/bar_chart.dart`, `lib/features/charts/charts_screen.dart`; Modify `lib/app/app_drawer.dart` (item `Діаграми`), `lib/app/router.dart` (`/charts`); Test `test/widget/charts_screen_test.dart`.

UI (UI-SPEC §3.7, §3A «Діаграми з даними»): drawer screen `Діаграми`, app-bar action = account selector (same `AccountPickerDialog`); tabs `ЗАГАЛЬНІ / ВИТРАТИ / ДОХІД`; card with sub-tabs `за роками / по місяцях / по тижнях / за датою`, navigator `‹ bucketsTitle ›`; `BarChart` (`CustomPainter`): ЗАГАЛЬНІ = up to three bars per bucket (green income `#639F86`, yellow expense `#FDC229`, blue profit `#74B8F5` or orange loss `#FF8A5C`), ВИТРАТИ/ДОХІД = one stacked bar per bucket in category colours; x labels (label + sublabel), legend `● дохід ● витрати ● прибуток ● втрати` under ЗАГАЛЬНІ; tapping a bar shows a tooltip card with the bucket title and amounts (`formatMoney`). No data in the window → `Немає даних за цей період`. Each bar exposes `Semantics(label: '<label>: <amounts>')` for tests.

- [ ] **Step 1: Failing widget tests** with `seedHomeData`: ЗАГАЛЬНІ/місяці 2026 shows semantics `гру: дохід 25 000 ₴, витрати 1 600 ₴, прибуток 23 400 ₴`; ВИТРАТИ/за датою week of 07.12 shows one stacked bar for `7`; `‹` on місяці → `2025` and `Немає даних за цей період`; a USD-account expense counts in base currency.
- [ ] **Step 2–4:** FAIL → implement → PASS.
- [ ] **Step 5: Commit** `feat(charts): charts screen`.

---

### Task 5: Categories — screen, create, edit, archive, delete, monthly limit

**Files:** Modify `lib/data/repo/categories_repo.dart`, `lib/app/icons.dart` (+≥30 category icons, codepoints generated from `phosphor_flutter-2.1.0/lib/src/phosphor_icons_regular.dart` like Plan 2), `lib/providers.dart` (`categoriesByUidProvider` includes removed so old txns keep their category name), `lib/features/home/home_screen.dart` (limit hint); Create `lib/features/categories/categories_screen.dart`, `category_form_screen.dart`; routes `/categories`, `/categories/new?type=`, `/categories/:uid/edit`; drawer item `Категорії`; Test `test/data/categories_repo_test.dart`, `test/widget/categories_test.dart`.

**Interfaces — Produces:** `CategoriesRepo.update(String uid, CategoryDraft d)`, `setArchived(String uid, bool)`, `remove(String uid)`; `const kCategoryColors` (the 7 account colours + `0xFFA98AD8 0xFF43BEA8 0xFFFB8A35`); `const kCategoryIconKeys` (all category keys).

UI (UI-SPEC §3.8, §3A «Редагування категорії»): `Категорії` with tabs `ВИТРАТИ / ДОХІД`, 4-column grid, FAB → new; form `Нова категорія` / `Редагувати категорію`: title field (required, error `Введіть назву категорії`), `Тип` (only when creating), `Плановані витрати` amount + `UAH на місяць` (empty = no limit), `Значки` grid (first 15 + `•••` opens all), `Колір` row, `В АРХІВ`/`З АРХІВУ`, red `ВИДАЛИТИ` (confirm `Видалити категорію? Операції залишаться з її назвою.`). Home row in **month** view with a limit shows `з <limit>` under the amount, amount red when over the limit.

- [ ] **Step 1: Failing tests** — repo update/archive/remove stamps `modified`; removed category disappears from `watchByType` but a txn still shows its title in the list; create via form appears in the grid and in the transaction form; limit 1 000 ₴ with 1 200 ₴ spent → home month row shows `з 1 000 ₴` in `AppColors.error`.
- [ ] **Step 2–4:** FAIL → implement → PASS.
- [ ] **Step 5: Commit** `feat(categories): manage categories and monthly limits`.

---

### Task 6: Regular payments — schedule math, repository, auto-add

**Files:** Create `lib/core/schedule/schedule.dart`, `lib/data/repo/reminders_repo.dart`; Modify `lib/main.dart` (call `autoAddDue` on start and on resume); Test `test/core/schedule_test.dart`, `test/data/reminders_repo_test.dart`.

**Interfaces — Produces:**
- `enum Frequency { once, day, week, month, quarter, year }` (stored names `Once Day Week Month Quarter Year`).
- `List<String> occurrencesBetween(String startDate, Frequency f, {required String afterExclusive, required String untilInclusive, String? endDate})` — the k-th occurrence is computed from `startDate` (not from the previous one), month/quarter/year clamp to the month length (31st → 30 Apr → 31 May; 29 Feb → 28 Feb in non-leap years).
- `String? nextOccurrence(String startDate, Frequency f, {required String after, String? endDate})`.
- `class ReminderDraft` (fields of Task 1 minus sync/lastAddedDate); `RemindersRepo(AppDatabase db, {Clock clock})`: `create`, `update`, `remove`, `setEnabled`, `watchAll()` (not removed; by next occurrence), `byUid`.
- `Future<int> autoAddDue(AppDatabase db, TxnRepo txns, {required String today})` — for each enabled, not removed `regularPayment` with `addAutomatically`, books one transaction per occurrence in `(lastAddedDate ?? day before startDate, today]` through `TxnRepo.create` (comment = reminder title), then sets `lastAddedDate = today` — all in one DB transaction per reminder; returns the number booked. Missing rate → that reminder is skipped and left for next time.

- [ ] **Step 1: Failing tests** — schedule: monthly from `2026-01-31` gives `2026-02-28, 2026-03-31, 2026-04-30`; quarterly from `2026-11-30` → `2027-02-28`; yearly from `2024-02-29` → `2025-02-28, 2026-02-28, 2027-02-28, 2028-02-29`; weekly; once; `endDate` stops it. Auto-add: monthly 300 ₴ from `2026-10-15`, today `2026-12-14` → 2 txns (`10-15`, `11-15`); second call same day → 0; today `2026-12-15` → 1; disabled → 0; `addAutomatically=false` → 0; failure inside one reminder leaves its `lastAddedDate` unchanged.
- [ ] **Step 2–4:** FAIL → implement → PASS.
- [ ] **Step 5: Commit** `feat(reminders): schedule math and idempotent auto-add`.

---

### Task 7: Regular payments — list and form

**Files:** Create `lib/features/reminders/reminders_screen.dart`, `reminder_form_screen.dart`; routes `/reminders`, `/reminders/new`, `/reminders/:uid/edit`; drawer items `Регулярні платежі`; Test `test/widget/reminders_test.dart`.

UI (UI-SPEC §3.9, §3A «Регулярний платіж: форма»): list `Регулярні платежі`, empty state `Додайте регулярний платіж` with the large ⟳+ icon; rows: category icon, title, amount, `наступний: 15.01.2027`, switch for `enabled`; FAB → form. Form `Створити нагадування` / `Редагувати нагадування`: tabs ВИТРАТИ/ДОХІД, `Назва платежу` (required, `Обов'язкове поле`), `Частота нагадування` popup (D3 values), switch `Додати автоматично`, `Дата початку нагадування`, `Час` (time picker, default `20:00`), `Дата завершення нагадування` (`Не вибрано`), `Рахунок`, `Категорія` (`Виберіть категорію`), `Сума` + currency, `Створити` / `Зберегти`, edit mode red `ВИДАЛИТИ`. Saving with `Додати автоматично` books due occurrences immediately (Task 6).

- [ ] **Step 1: Failing widget tests** — empty state text; create monthly 300 ₴ starting today with auto-add → list row with next date one month ahead and one booked txn; missing title shows `Обов'язкове поле`; switch off persists `enabled=false`; delete asks and removes.
- [ ] **Step 2–4:** FAIL → implement → PASS.
- [ ] **Step 5: Commit** `feat(reminders): regular payments screens`.

---

### Task 8: Local notifications

**Files:** Create `lib/platform/notifications.dart`; Modify `pubspec.yaml` (+`flutter_local_notifications`, `timezone`, `flutter_timezone`), `android/app/build.gradle.kts` (core library desugaring if the plugin requires it), `AndroidManifest.xml` (`POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, plugin receivers per its README), `lib/main.dart`; Test `test/data/notification_plan_test.dart`.

**Interfaces — Produces:**
- `abstract class NotificationScheduler { Future<void> init(); Future<void> replaceAll(List<PlannedNotification> items); }`, `class PlannedNotification { int id; DateTime at; String title; String body; }`.
- `List<PlannedNotification> planNotifications(List<Reminder> rs, DateTime now)` — for each enabled reminder, its next occurrence at `time` after `now`; id = stable 31-bit hash of `uid`; body `<amount> · <category>` or the comment.
- `LocalNotificationScheduler` (real, `inexactAllowWhileIdle`, channel `Нагадування`), provider `notificationSchedulerProvider`; `rescheduleAll()` called on start, on resume and after any reminder change.

- [ ] **Step 1: Failing tests** — `planNotifications`: disabled excluded; occurrence today at 20:00 with now 19:00 → today; now 21:00 → next occurrence; ids stable across calls; ended reminders excluded. Fake scheduler receives the plan after a reminder is created.
- [ ] **Step 2–4:** FAIL → implement → PASS.
- [ ] **Step 5: Device probe** — build, install; create a reminder for 2 minutes ahead; the notification arrives with the screen off; tapping it opens the app.
- [ ] **Step 6: Commit** `feat(reminders): local notifications`.

---

### Task 9: Settings screen and theme

**Files:** Create `lib/features/settings/settings_screen.dart`; Modify `lib/app/theme.dart` (dark `ThemeData`, colour lookups via `Theme.of(context)` / a `ThemeExtension<AppPalette>`), every widget using `AppColors.text|textSecondary|background|card` (replace with palette lookups), `lib/main.dart` (`themeMode` from settings), `lib/features/home/home_state.dart` (initial kind from `defaultPeriod`, `firstWeekday` into `periodFor`), `lib/core/period/period.dart` callers; drawer item `Налаштування`; route `/settings`; Test `test/widget/settings_test.dart`, `test/widget/theme_test.dart`.

UI (UI-SPEC §3.11, subset): `Налаштування` list: `PIN-код` → Task 10, `Основна валюта` `UAH` (D1, disabled), `Перший день тижня` (`Понеділок` / `Неділя`), `Період за замовчуванням` (`День / Тиждень / Місяць / Рік`), `Тема` (`Системна / Світла / Темна`), `Курси валют` → Task 2 screen, `Імпорт з бекапу` → `/import`, `Резервна копія` → Task 11, `Видалити всі дані` → Task 11, footer `Версія <version>`.

- [ ] **Step 1: Failing tests** — choosing `Неділя` makes the home week label `6 груд. - 12 груд.` for anchor 2026-12-07; `Місяць` default opens home on `Грудень 2026`; `Темна` switches `MaterialApp.themeMode` and home background is the dark palette colour; values persist across a fresh `pumpApp`.
- [ ] **Step 2–4:** FAIL → implement → PASS.
- [ ] **Step 5: Commit** `feat(settings): settings screen, first weekday, default period, theme`.

---

### Task 10: PIN lock

**Files:** Create `lib/features/pin/pin_screen.dart`, `lib/features/pin/pin_gate.dart`, `lib/core/pin/pin_hash.dart`; Modify `pubspec.yaml` (+`crypto`), `lib/main.dart` (wrap router with `PinGate`), settings screen; Test `test/core/pin_hash_test.dart`, `test/widget/pin_test.dart`.

**Interfaces — Produces:** `String hashPin(String pin, String salt)` (SHA-256 of `salt:pin`, hex), `String newSalt()` (16 random bytes, hex); `PinGate({required Widget child})` — shows `PinScreen(mode: unlock)` when a PIN is set, on cold start and when resumed after ≥ 60 s in background (clock injectable); `PinScreen` modes `unlock`, `set` (enter twice: `Введіть новий PIN` / `Повторіть PIN`, mismatch `PIN не збігається`), `change`, `remove` (both start with `Введіть поточний PIN`). Wrong PIN → `Неправильний PIN`, 5 wrong in a row → keypad disabled 30 s with `Спробуйте через 30 с`. D4 warning on set.

- [ ] **Step 1: Failing tests** — hash deterministic per salt, differs per salt; set PIN 1234 → relaunch shows the keypad, `1111` → `Неправильний PIN`, `1234` → home; resume after 61 s locks, after 30 s does not; remove requires 1234; 5 wrong tries disable the keypad and 30 s later it works again.
- [ ] **Step 2–4:** FAIL → implement → PASS.
- [ ] **Step 5: Commit** `feat(pin): PIN lock`.

---

### Task 11: Own backup, restore, delete all data

**Files:** Create `lib/data/backup/own_backup.dart`, `lib/features/settings/backup_screen.dart`; Modify `pubspec.yaml` (+`share_plus`), `lib/providers.dart` (`databaseProvider` re-creatable after restore), route `/settings/backup`; Test `test/data/own_backup_test.dart`, `test/widget/backup_test.dart`.

**Interfaces — Produces:**
- `Future<File> exportBackup(AppDatabase db, Directory tmp, {required DateTime now})` — `VACUUM INTO` a temp copy, zip it as `obr_budget.sqlite` + `meta.json` `{"app":"ObrBudget","schema":2,"created":"<iso>"}`; file name `ObrBudget_2026-12-14_12-05.obrbackup`.
- `class OwnBackupException implements Exception { final String message; }`; `Future<File> readOwnBackup(Uint8List bytes, Directory tmp)` — validates `meta.app == 'ObrBudget'`, `schema <= 2`, the sqlite opens and has `accounts` and `txns`; messages `Це не резервна копія ObrBudget.`, `Резервна копія з новішої версії застосунку.`, `Резервна копія пошкоджена.`
- `Future<void> restoreBackup(File validated, File liveDb)` — copies `liveDb` to `obr_budget.before-restore.sqlite`, replaces it; caller closes the DB before and invalidates `databaseProvider` after.
- `Future<void> deleteAllData(AppDatabase db)` — deletes every row of every table in one transaction.
- Screen `Резервна копія`: `Створити резервну копію` (share sheet via `share_plus`), `Відновити з файлу` (file_picker → confirm `Поточні дані буде замінено. Продовжити?` → result), `Скасувати останнє відновлення` when the before-restore file exists. `Видалити всі дані` (settings) asks to type `ВИДАЛИТИ`, then shows the start card.

- [ ] **Step 1: Failing tests** — export → read → restore into a fresh DB file gives identical account balances; `.mmbackup` fixture, random zip, truncated zip, meta schema 3 → each `OwnBackupException` with its message and the live file untouched; after widget-level restore the accounts screen shows the restored accounts without restart; delete-all requires the exact word and leaves zero rows.
- [ ] **Step 2–4:** FAIL → implement → PASS.
- [ ] **Step 5: Device probe** — export to Telegram/Files via the share sheet, restore it, compare `Загалом`.
- [ ] **Step 6: Commit** `feat(backup): own backup, restore and delete all data`.

---

### Task 12: Faster, sturdier import (Plan 1 deferred items)

**Files:** Modify `lib/data/legacy/legacy_importer.dart`, `lib/data/legacy/legacy_reader.dart`, `lib/core/money/currency.dart`, `lib/features/import/import_screen.dart`; Test `test/data/legacy_importer_test.dart`, `test/data/legacy_reader_test.dart`, `test/core/money_test.dart`.

Changes, each with its failing test first:
- Batched upserts: read `uid → modified` of each table once, write with `db.batch`; reader runs in `Isolate.run`. Test: a synthetic backup with 3 000 txns imports in < 10 s on the host and still reconciles.
- Imported rates never replace `api`/`manual` rows (Review Focus 3).
- Any non-`LegacyBackupException` error inside `_read` (casts on bad rows) becomes `LegacyBackupException('Бекап пошкоджений: …')`.
- Unknown `ct:*` currency → 8 decimals, crypto formatting.
- Legacy dates not matching `YYYY-MM-DD` → normalised from `YYYY-MM-DDTHH…` or rejected with a message.
- All-zero `account_balance` cache → reconciliation skipped (no false alarms).
- Tests for: zip without `backup_meta`, an `.xlsx`, and `existingTransfers` / `existingCategories` on a second import.

- [ ] **Steps:** one RED→GREEN cycle per bullet; full suite PASS.
- [ ] **Commit** `fix(import): batched, faster and sturdier legacy import`.

---

### Task 13: Plan 2 deferred minors

**Files:** as named per item; Test alongside the touched code.

Each with its failing test first:
- M1 `dateChipLabel` and the transfer form «Сьогодні» use calendar-day difference (`DateTime.utc`); test with `2027-03-29` vs `2027-03-28` (DST start in Kyiv).
- M2 transfer form uses the base currency setting, not `'UAH'`.
- M4 transactions of a deleted account: list rows and details show `Видалений рахунок`; home statistics keep them (history stays true).
- M5 changing a transaction's category moves `useCount` (old −1, new +1).
- M6 switching ВИТРАТИ/ДОХІД in the transaction list clears the category filter.
- M7 list/details/category/history screens keep their drift streams in providers (no re-subscription per rebuild).
- M8 test: double tap on «Зберегти» in transaction edit mode saves once.
- [ ] **Commit** `fix: Plan 2 deferred review items`.

---

### Task 14: On-device check

- [ ] `flutter analyze` → No issues; `flutter test` → all pass; build and install the debug APK (data stays).
- [ ] Walk through: Діаграми (all tabs), create/edit/archive a test category with a limit, a regular payment with auto-add and a notification 2 minutes ahead, rates refresh, set/remove PIN, export + restore a backup (compare «Загалом»), theme switch, first weekday Неділя.
- [ ] Remove every test record through the UI; confirm «Загалом» equals the value before the walk-through.
- [ ] Fix any defect with a failing test first; commit per fix.
