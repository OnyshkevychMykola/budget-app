# ObrBudget — Plan 1: Foundation (toolchain, data, money, import)

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A Flutter Android app that installs on the phone, imports the owner's `.mmbackup` from the old app, and shows every account with its correct balance plus the total in UAH.

**Architecture:** Single Flutter app. `lib/core` holds pure Dart (money, periods, balance math) with no Flutter imports. `lib/data` holds the drift database, repositories and the legacy importer. `lib/features` holds screens. Riverpod providers wire them. Everything that touches money is integer minor units.

**Tech Stack:** Flutter stable / Dart 3, drift + drift_dev + build_runner, sqlite3 + sqlite3_flutter_libs, flutter_riverpod, go_router, archive, file_picker, uuid, intl, phosphor_flutter.

**Spec:** `docs/superpowers/specs/2026-12-07-budget-app-design.md` (sections 3, 5.1–5.5, 5.8, 7). UI reference: `../budget-tracker-src/UI-SPEC.md` §1.

Later plans (not this one): Plan 2 — daily-use screens (main/donut, add transaction, list, details, transfers, account editing). Plan 3 — charts, categories, regular payments + notifications, rates API, settings, PIN, own backup.

## Global Constraints

- App name **ObrBudget**, applicationId **`ua.obr.budget`**, Dart package `obr_budget`.
- `minSdk 24`, Android only. Target device Redmi Note 7, 1080×2340.
- Money is `int` minor units everywhere. Decimals: fiat = 2, `ct:BTC` = 8, `ct:ETH` = 8. No `double` holds an amount.
- Default (base) currency `UAH`.
- Every synced entity has `uid` TEXT PK (UUID v4), `created`, `modified` (ISO-8601 UTC), `isRemoved` (soft delete). Queries for balances/lists exclude `isRemoved = 1`.
- Dates of operations are `YYYY-MM-DD` strings (local calendar date, never shifted through UTC).
- UI language Ukrainian, number format uk_UA: `21 885 ₴`, `1 200,50 $`, `0,00000161 BTC` (narrow no-break space U+202F or regular NBSP U+00A0 as thousands separator — pick NBSP U+00A0, consistently).
- Palette: primary `#639F86`, accent text `#268960`, secondary `#FDC229`, background `#FAFAF5`, card `#FFFFFF`, text `#40402E`, secondary text `#8F8C85`.
- Real backup data never enters git: `.gitignore` contains `*.mmbackup`, `*.db`, `import-sample/`. Tests use only the synthetic fixture.
- Tools install to `C:\dev\jdk17`, `C:\dev\flutter`, `%LOCALAPPDATA%\Android\Sdk`; env vars set at user scope only.

## Review Focus

1. **Importing the same backup twice** → second run reports 0 new, all "already present"; row counts and balances unchanged. (Task 9)
2. **Legacy rows with NULL account currency/amount** (90 real USD/EUR/GBP rows) → amount taken from the real-currency columns; balances of those accounts correct. (Task 9)
3. **Removed records and removed links in the backup** (`isRemoved=1` rows, `sync_link.isRemoved=1`) → imported as removed, excluded from balances; a transaction whose only live account link is gone is skipped and counted in the preview as "без рахунку". (Tasks 8, 9)
4. **A file that is not a valid backup** (random zip, truncated file, `.xlsx`, unknown `backup_meta.version`) → `LegacyBackupException` with a Ukrainian message; the app DB is untouched. (Task 8, 9)
5. **Crypto amounts** (`161` units of `ct:BTC`) → shown as `0,00000161 BTC`, converted to UAH without float drift (result rounded once to kopiykas). (Tasks 3, 6)
6. **Week/month boundaries** → week starts Monday; a transaction dated `2026-12-06` (Sunday) is in week `2026-11-30..2026-12-06`, not the week of `2026-12-07`. (Task 6)

---

## File Structure

```
budget-app/
  .gitignore
  pubspec.yaml
  analysis_options.yaml
  android/app/build.gradle(.kts)          # applicationId, minSdk
  lib/
    main.dart                             # ProviderScope + MaterialApp.router
    app/theme.dart                        # palette, ThemeData
    app/router.dart                       # go_router: /accounts, /import
    core/money/currency.dart              # Currency, CurrencyRegistry
    core/money/money_format.dart          # formatMoney, parseMoney
    core/money/convert.dart               # convertMinor
    core/period/period.dart               # Period, PeriodKind, periodFor
    core/balance/balance.dart             # pure balance math over plain records
    data/db/tables.dart                   # drift tables
    data/db/app_database.dart             # AppDatabase, open, migrations
    data/repo/accounts_repo.dart
    data/repo/ledger_repo.dart            # categories, txns, transfers, rates
    data/legacy/legacy_models.dart        # LegacyBackup DTOs
    data/legacy/legacy_reader.dart        # unzip + read legacy sqlite
    data/legacy/icon_map.dart             # legacy icon name -> IconKey
    data/legacy/legacy_importer.dart      # preview + apply
    features/accounts/accounts_screen.dart
    features/import/import_screen.dart
    providers.dart
  test/
    core/money_test.dart
    core/period_test.dart
    core/balance_test.dart
    data/db_test.dart
    data/repo_test.dart
    data/legacy_reader_test.dart
    data/legacy_importer_test.dart
    fixtures/legacy_fixture.dart          # builds synthetic .mmbackup bytes
    widget/accounts_screen_test.dart
```

---

### Task 1: Toolchain

**Files:** none in repo.

**Interfaces:** Produces: `flutter`, `dart`, `adb` on PATH; `JAVA_HOME=C:\dev\jdk17`; `ANDROID_HOME=%LOCALAPPDATA%\Android\Sdk`.

- [ ] **Step 1: Install JDK 17** — download Eclipse Temurin 17 x64 zip (adoptium.net API `https://api.adoptium.net/v3/binary/latest/17/ga/windows/x64/jdk/hotspot/normal/eclipse`), extract to `C:\dev\jdk17` (contents at top level, so `C:\dev\jdk17\bin\java.exe` exists).
- [ ] **Step 2: Install Flutter stable** — clone `https://github.com/flutter/flutter.git -b stable --depth 1` into `C:\dev\flutter`.
- [ ] **Step 3: Install Android cmdline-tools** — download latest `commandlinetools-win-*_latest.zip` from `https://developer.android.com/studio#command-line-tools-only`, extract so that `%LOCALAPPDATA%\Android\Sdk\cmdline-tools\latest\bin\sdkmanager.bat` exists. Then: `sdkmanager "platform-tools" "platforms;android-35" "build-tools;35.0.0"` and `sdkmanager --licenses` (accept all).
- [ ] **Step 4: Set user env vars** — `[Environment]::SetEnvironmentVariable(..., 'User')` for `JAVA_HOME`, `ANDROID_HOME`, and prepend to user `Path`: `C:\dev\flutter\bin`, `C:\dev\jdk17\bin`, `%ANDROID_HOME%\platform-tools`. Run `flutter config --android-sdk "%LOCALAPPDATA%\Android\Sdk" --jdk-dir C:\dev\jdk17 --no-analytics`.
- [ ] **Step 5: Verify** — `flutter doctor -v` (in a new shell with the user env). Expected: `[✓] Flutter`, `[✓] Android toolchain` (Android Studio / Chrome / VS missing is fine). `java -version` from `C:\dev\jdk17\bin` prints `17`.

No commit (nothing in repo yet).

---

### Task 2: Project scaffold

**Files:**
- Create: whole `budget-app/` Flutter project (keep existing `docs/`), `.gitignore` additions, `analysis_options.yaml`
- Modify: `android/app/build.gradle(.kts)` — `applicationId = "ua.obr.budget"`, `minSdk = 24`
- Test: `test/smoke_test.dart`

**Interfaces:** Produces: package `obr_budget`; `lib/main.dart` exporting `ObrBudgetApp` widget.

- [ ] **Step 1: Create project** — in `C:\Users\vitech\Desktop\work\budget-app`: `flutter create --org ua.obr --project-name obr_budget --platforms android .` Then set applicationId/namespace to `ua.obr.budget` and `minSdk = 24`; app label `ObrBudget` in `AndroidManifest.xml`.
- [ ] **Step 2: Dependencies** — `flutter pub add flutter_riverpod go_router drift sqlite3 sqlite3_flutter_libs path_provider path archive file_picker uuid intl phosphor_flutter` and `flutter pub add -d drift_dev build_runner`.
- [ ] **Step 3: gitignore + git** — append `*.mmbackup`, `*.db`, `import-sample/` to `.gitignore`; `git init`; first commit after step 6.
- [ ] **Step 4: Write smoke test** `test/smoke_test.dart`:

```dart
testWidgets('app starts and shows title', (t) async {
  await t.pumpWidget(const ProviderScope(child: ObrBudgetApp()));
  expect(find.text('ObrBudget'), findsWidgets);
});
```

- [ ] **Step 5: Replace `lib/main.dart`** with `ObrBudgetApp` (`MaterialApp` titled `ObrBudget`, a `Scaffold` with `AppBar(title: Text('ObrBudget'))`). Run `flutter test test/smoke_test.dart` → PASS.
- [ ] **Step 6: Verify host sqlite for tests** — add `test/data/db_probe_test.dart` that opens `sqlite3.openInMemory()` and runs `select 1`. Run `flutter test test/data/db_probe_test.dart`. If it fails with a missing `sqlite3.dll`, download the x64 DLL from sqlite.org into `C:\dev\sqlite3\` and add to user PATH, re-run → PASS. Delete the probe test afterwards.
- [ ] **Step 7: Build APK** — `flutter build apk --debug` → `build/app/outputs/flutter-apk/app-debug.apk` exists.
- [ ] **Step 8: Commit** — `git add -A && git commit -m "chore: scaffold ObrBudget Flutter app"`.

---

### Task 3: Money — currencies, formatting, conversion

**Files:**
- Create: `lib/core/money/currency.dart`, `lib/core/money/money_format.dart`, `lib/core/money/convert.dart`
- Test: `test/core/money_test.dart`

**Interfaces:**
- Produces:
  - `class Currency { final String code; final int decimals; final String symbol; final bool isCrypto; }`
  - `class CurrencyRegistry { static Currency of(String code); }` — known: `UAH(2,'₴')`, `USD(2,'$')`, `EUR(2,'€')`, `GBP(2,'£')`, `ct:BTC(8,'BTC',crypto)`, `ct:ETH(8,'ETH',crypto)`, `ct:SOL(8,'SOL',crypto)`; unknown code → `Currency(code, 2, code, false)`.
  - `String formatMoney(int minor, String currencyCode, {bool showSign = false})`
  - `int parseMoney(String input, String currencyCode)` — accepts `,` or `.` as decimal separator, spaces ignored; throws `FormatException` on garbage or too many decimals.
  - `int convertMinor(int minor, String from, String to, double rate)` — `rate` = units of `to` per 1 unit of `from`; rounds half away from zero once.

- [ ] **Step 1: Write failing tests**

```dart
expect(formatMoney(2188500, 'UAH'), '21\u00A0885\u00A0₴');
expect(formatMoney(120050, 'USD'), '1\u00A0200,50\u00A0\$');
expect(formatMoney(161, 'ct:BTC'), '0,00000161\u00A0BTC');
expect(formatMoney(-35000, 'UAH', showSign: true), '−350\u00A0₴');   // U+2212
expect(formatMoney(500000, 'UAH', showSign: true), '+\u00A05\u00A0000\u00A0₴');
expect(parseMoney('1 200,5', 'UAH'), 120050);
expect(parseMoney('0.00000161', 'ct:BTC'), 161);
expect(() => parseMoney('1,234', 'UAH'), throwsFormatException); // 3 decimals for UAH
expect(convertMinor(170334, 'USD', 'UAH', 44.547398431931576), 7587937); // 1703.34$ -> 75879.37
expect(convertMinor(161, 'ct:BTC', 'UAH', 3485608), 561);               // 0.00000161*3485608=5.61
expect(convertMinor(100, 'UAH', 'UAH', 1), 100);
```

Note: whole amounts omit `,00` (`21 885 ₴`); fractional show all significant decimals up to the currency's decimals, trailing zeros trimmed for crypto, kept to 2 for fiat (`1 200,50`).

- [ ] **Step 2: Run** `flutter test test/core/money_test.dart` → FAIL (undefined).
- [ ] **Step 3: Implement** the three files. `convertMinor` computes in decimal via `BigInt`/string scaling of the rate (multiply rate by 1e12 as rounded BigInt) so no double multiplication of the amount.
- [ ] **Step 4: Run** → PASS.
- [ ] **Step 5: Commit** `feat(core): money formatting, parsing and conversion`.

---

### Task 4: Database schema (drift)

**Files:**
- Create: `lib/data/db/tables.dart`, `lib/data/db/app_database.dart` (+ generated `app_database.g.dart`)
- Test: `test/data/db_test.dart`

**Interfaces:**
- Produces: `class AppDatabase extends _$AppDatabase` with `AppDatabase(QueryExecutor e)`, `static AppDatabase openFile()` (file `obr_budget.sqlite` in app documents dir, using `sqlite3_flutter_libs`), `schemaVersion => 1`.
- Tables (drift class → SQL name), all synced ones with mixin `SyncColumns { uid TEXT PK, created TEXT, modified TEXT, isRemoved BOOL default false }`:
  - `Accounts` (`accounts`): `title`, `icon` (TEXT, our icon key), `color` INT, `currencyCode`, `ignoreInBalance` BOOL, `isArchived` BOOL, `comment` TEXT?, `position` INT.
  - `Categories` (`categories`): `type` TEXT (`Expense`|`Income`), `title`, `icon`, `color`, `limitAmount` INT?, `position`, `useCount` INT, `lastUse` TEXT?, `isArchived`.
  - `Txns` (`txns`): `type`, `accountUid`, `categoryUid?`, `date`, `amountInAccountCurrency` INT, `accountCurrencyCode`, `amountInRealCurrency` INT?, `realCurrencyCode?`, `amountInDefaultCurrency` INT, `comment` TEXT default ''.
  - `Transfers` (`transfers`): `fromAccountUid?`, `toAccountUid`, `fromAmount` INT, `fromCurrencyCode`, `toAmount` INT, `toCurrencyCode`, `date`, `comment`.
  - `Rates` (`rates`): PK(`fromCode`,`toCode`), `value` REAL, `modified`, `source` TEXT.
  - `Settings` (`settings`): `key` PK, `value`.
- Indices: `txns(date)`, `txns(accountUid)`, `transfers(date)`.

- [ ] **Step 1: Write failing test** — open `AppDatabase(NativeDatabase.memory())`, insert one account + one txn with `isRemoved=false`, read back; assert `select count(*) from txns` = 1 and that inserting a second account with the same `uid` throws.
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement tables + database**, run `dart run build_runner build --delete-conflicting-outputs`.
- [ ] **Step 4: Run** → PASS.
- [ ] **Step 5: Commit** `feat(data): drift schema v1`.

---

### Task 5: Repositories with sync stamping

**Files:**
- Create: `lib/data/repo/accounts_repo.dart`, `lib/data/repo/ledger_repo.dart`
- Test: `test/data/repo_test.dart`

**Interfaces:**
- Consumes: `AppDatabase` (Task 4).
- Produces:
  - `typedef Clock = DateTime Function();` (injected; default `DateTime.now().toUtc`)
  - `AccountsRepo(AppDatabase db, {Clock clock})`: `Future<String> create(AccountDraft d)` (new UUID), `Future<void> update(String uid, AccountDraft d)`, `Future<void> remove(String uid)` (soft), `Stream<List<Account>> watchActive()` (not removed, not archived, by `position, title`), `Future<List<Account>> all({bool includeRemoved = false})`.
  - `LedgerRepo(AppDatabase db, {Clock clock})`: `Future<List<Txn>> txnsBetween(String fromDate, String toDate)`, `Future<List<Transfer>> transfersAll()`, `Future<List<Txn>> txnsAll()`, `Future<Map<String,double>> ratesTo(String toCode)`, `Future<void> upsertRate(String from, String to, double value, String source)`.
  - `AccountDraft` = plain class of editable Account fields.
  - Every write sets `modified = clock().toIso8601String()`; `create` also sets `created`.

- [ ] **Step 1: Failing tests** — with a fixed clock `DateTime.utc(2026,12,7,10)`: `create` returns a 36-char uid and stores `created == modified == '2026-12-07T10:00:00.000Z'`; `remove` keeps the row with `isRemoved=true` and updates `modified`; `watchActive` first emission excludes the removed one; `txnsBetween('2026-12-01','2026-12-07')` excludes removed txns and dates outside.
- [ ] **Step 2: Run** → FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** → PASS.
- [ ] **Step 5: Commit** `feat(data): repositories with soft delete and modified stamping`.

---

### Task 6: Periods and balance math

**Files:**
- Create: `lib/core/period/period.dart`, `lib/core/balance/balance.dart`
- Test: `test/core/period_test.dart`, `test/core/balance_test.dart`

**Interfaces:**
- Produces:
  - `enum PeriodKind { day, week, month, year }`
  - `class Period { final String from; final String to; }` (inclusive `YYYY-MM-DD`)
  - `Period periodFor(PeriodKind k, DateTime anchor, {int firstWeekday = DateTime.monday})`
  - Plain records (no drift types) so core stays pure: `class TxnRec { String accountUid; String type; int amountInAccountCurrency; int amountInDefaultCurrency; String? categoryUid; String date; bool isRemoved; }`, `class TransferRec { String? fromAccountUid; String toAccountUid; int fromAmount; int toAmount; String date; bool isRemoved; }`, `class AccountRec { String uid; String currencyCode; bool ignoreInBalance; bool isRemoved; }`
  - `Map<String,int> accountBalances(List<AccountRec> a, List<TxnRec> t, List<TransferRec> tr)` — minor units in each account's currency; formula from spec §5.3.
  - `int totalInBase(Map<String,int> balances, List<AccountRec> a, String base, double Function(String code) rateToBase)` — skips `ignoreInBalance` and removed accounts; uses `convertMinor`.
  - `Map<String,int> categoryTotals(List<TxnRec> t, String type, Period p)` — sums `amountInDefaultCurrency` by category, excludes removed.

- [ ] **Step 1: Failing period tests**

```dart
expect(periodFor(PeriodKind.week, DateTime(2026,12,7)), Period('2026-12-07','2026-12-13'));
expect(periodFor(PeriodKind.week, DateTime(2026,12,6)), Period('2026-11-30','2026-12-06'));
expect(periodFor(PeriodKind.month, DateTime(2026,2,10)), Period('2026-02-01','2026-02-28'));
expect(periodFor(PeriodKind.year, DateTime(2026,7,1)), Period('2026-01-01','2026-12-31'));
```

- [ ] **Step 2: Failing balance tests** — account A (UAH) with income 2 500 000, expenses 35 000 + 22 000 (one more removed 99 900 ignored), transfer out 200 000 to B (UAH, opening transfer in 500 000 with `fromAccountUid=null`); expect `A=2 243 000`, `B=700 000`; account C (`ct:BTC`) balance 161 with rate 3485608 → `totalInBase` = 2 243 000 + 700 000 + 561 = 2 943 561; C with `ignoreInBalance=true` → 2 943 000. `categoryTotals` for Expense in week `2026-12-07..13` sums only non-removed in range.
- [ ] **Step 3: Run** → FAIL. **Step 4: Implement.** **Step 5: Run** → PASS.
- [ ] **Step 6: Commit** `feat(core): periods and balance math`.

---

### Task 7: Synthetic legacy backup fixture

**Files:**
- Create: `test/fixtures/legacy_fixture.dart`

**Interfaces:**
- Produces: `Uint8List buildLegacyBackup({LegacyFixtureOptions opts = const LegacyFixtureOptions()})` — creates an in-memory/temp SQLite file `MyFinance.db` with the **exact legacy DDL** (tables `account`, `category`, `transaction`, `transfer`, `sync_link`, `rates`, `syncable_settings`, `reminding` — copy column lists from the legacy schema below), fills it, writes `backup_meta` = `{"version":1,"hash":"x"}`, zips both, and **prepends 8 bytes** `0x00..0x07`.
- `LegacyFixtureOptions { int metaVersion = 1; bool corruptZip = false; bool dropTransferTable = false; }`

Legacy DDL columns (from the real backup, verbatim names):
- `account(uid, created, modified, title, icon, color, currencyCode, ignoreInBalance, isActive, isRemoved, position, comment, isArchived, isFavorite)`
- `category(uid, created, modified, title, type, icon, color, useCount, lastUse, isRemoved, limitAmount, position, isArchived)`
- `"transaction"(uid, created, modified, type, amountInDefaultCurrency, amountInRealCurrency, realCurrencyCode, amountInAccountCurrency, accountCurrencyCode, date, comment, v, isRemoved)`
- `transfer(uid, created, modified, fromAmount, fromCurrencyCode, toAmount, toCurrencyCode, date, comment, isRemoved)`
- `sync_link(entityType, entityUid, otherType, otherUid, modified, isRemoved)`; entityType values `Transaction`, `Transfer`, `Reminding`; otherType `Account`, `Category`, `FromAccount`, `ToAccount`.
- `rates(fromCurrencyCode, toCurrencyCode, modified, value)`

Default content (uids in backticks are fixed; tests refer to them): accounts `main` (UAH, icon `cash`), `usd1` (USD, `dollar`), `btc1` (`ct:BTC`, `bitcoin`), `old` (UAH, `isRemoved=1`); categories `DefaultEducation` (Expense, `education`), `cafe1` (Expense, `cafe`), `sal1` (Income, `money`); txns:
- `salTx` income 2 500 000 on `main`/`sal1`;
- `cafeTx` expense 35 000 on `main`/`cafe1`;
- `removedTx` expense 99 900 on `main`, `isRemoved=1`;
- `usdTx` expense 2 000 on `usd1`, stored **the way 90 real rows are**: `accountCurrencyCode = NULL`, `amountInAccountCurrency = NULL`, `realCurrencyCode = 'USD'`, `amountInRealCurrency = 2000`, `amountInDefaultCurrency = 8909`;
- `orphan` expense 500 whose only Account link has `isRemoved=1`;

transfers `trUsd` (`main→usd1` 450 000 UAH → 10 000 USD) and `trBtc` (`main→btc1` 638 UAH → 161 BTC); rates USD→UAH 44.547398431931576, ct:BTC→UAH 3485608.

- [ ] **Step 1:** Implement the builder (it is test support; its correctness is exercised by Task 8 tests).
- [ ] **Step 2: Commit** `test: synthetic legacy backup fixture`.

---

### Task 8: Legacy backup reader

**Files:**
- Create: `lib/data/legacy/legacy_models.dart`, `lib/data/legacy/legacy_reader.dart`
- Test: `test/data/legacy_reader_test.dart`

**Interfaces:**
- Consumes: fixture (Task 7) in tests.
- Produces:
  - DTOs mirroring legacy rows with resolved links: `LegacyAccount`, `LegacyCategory`, `LegacyTxn { …, String? accountUid, String? categoryUid }`, `LegacyTransfer { …, String? fromAccountUid, String? toAccountUid }`, `LegacyRate`.
  - `class LegacyBackup { List<LegacyAccount> accounts; List<LegacyCategory> categories; List<LegacyTxn> txns; List<LegacyTransfer> transfers; List<LegacyRate> rates; String defaultCurrency; }`
  - `class LegacyBackupException implements Exception { final String message; }` (Ukrainian text)
  - `Future<LegacyBackup> readLegacyBackup(Uint8List bytes, {required Directory tempDir})`
- Rules: locate first `PK\x03\x04` signature and unzip from there; require `backup_meta.version == 1` and `MyFinance.db`; open read-only; links from `sync_link` with `isRemoved=0`, latest `modified` wins on duplicates; `defaultCurrency` from `syncable_settings` key `defaultCurrencyCode` (fallback `UAH`); delete extracted files in `finally`.

- [ ] **Step 1: Failing tests**

```dart
final b = await readLegacyBackup(buildLegacyBackup(), tempDir: tmp);
expect(b.accounts.length, 4);
expect(b.txns.firstWhere((t) => t.uid == 'cafeTx').categoryUid, 'cafe1');
expect(b.txns.firstWhere((t) => t.uid == 'orphan').accountUid, isNull);
expect(b.transfers.firstWhere((t) => t.toCurrencyCode == 'ct:BTC').toAmount, 161);
expect(b.defaultCurrency, 'UAH');
expect(tmp.listSync(), isEmpty);
await expectLater(readLegacyBackup(buildLegacyBackup(opts: LegacyFixtureOptions(metaVersion: 2)), tempDir: tmp), throwsA(isA<LegacyBackupException>()));
await expectLater(readLegacyBackup(buildLegacyBackup(opts: LegacyFixtureOptions(corruptZip: true)), tempDir: tmp), throwsA(isA<LegacyBackupException>()));
await expectLater(readLegacyBackup(Uint8List.fromList(utf8.encode('hello')), tempDir: tmp), throwsA(isA<LegacyBackupException>()));
await expectLater(readLegacyBackup(buildLegacyBackup(opts: LegacyFixtureOptions(dropTransferTable: true)), tempDir: tmp), throwsA(isA<LegacyBackupException>()));
```

- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** → PASS.
- [ ] **Step 5: Commit** `feat(import): read legacy .mmbackup`.

---

### Task 9: Legacy importer (preview + idempotent apply)

**Files:**
- Create: `lib/data/legacy/icon_map.dart`, `lib/data/legacy/legacy_importer.dart`
- Test: `test/data/legacy_importer_test.dart`

**Interfaces:**
- Consumes: `LegacyBackup` (Task 8), `AppDatabase` (Task 4), `accountBalances`/`totalInBase` (Task 6).
- Produces:
  - `String mapLegacyIcon(String legacy)` → our icon key (a Phosphor icon name string, e.g. `'forkKnife'`); unknown → `'question'`. Cover every name in: categories `return education skiing bill present sale sport funicular bank tennis brush basket family percent parachute clothes rent heart parking money piggy_bank other prepaid washer pets cafe mobile school_alt home payment purse transport products love`; accounts `cash online_wallet piggy_bank binance_usd dollar euro bank british_pound safe ethereum bitcoin solano`.
  - `class ImportPreview { int newAccounts, existingAccounts, newCategories, existingCategories, newTxns, existingTxns, newTransfers, existingTransfers, skippedWithoutAccount; }`
  - `class LegacyImporter(AppDatabase db)`: `Future<ImportPreview> preview(LegacyBackup b)`, `Future<ImportResult> apply(LegacyBackup b)` where `ImportResult { ImportPreview counts; Map<String,int> balances; int totalInBase; }`.
- Rules: everything in one `db.transaction`; upsert by `uid`, overwrite only if incoming `modified` > stored; legacy `isRemoved` → `isRemoved`; legacy `isActive=0` → `isArchived=true`; txns with `accountUid == null` skipped and counted; rates upserted with `source='import'`; settings `defaultCurrency` set if absent; `amountInDefaultCurrency` copied as-is.
- **Null account currency** (90 real rows): if `accountCurrencyCode == null`, use `accountCurrencyCode = realCurrencyCode`, `amountInAccountCurrency = amountInRealCurrency`, and leave our `realCurrencyCode/amountInRealCurrency` null. If both account and real amounts are null → throw `LegacyBackupException('Пошкоджена операція <uid>: немає суми')` (aborts the whole import, DB rolled back).

- [ ] **Step 1: Failing tests**

```dart
final imp = LegacyImporter(db);
final p1 = await imp.preview(backup);
expect(p1.newTxns, 4);               // income, cafe, removed one, usd expense
expect(p1.skippedWithoutAccount, 1); // orphan
final r1 = await imp.apply(backup);
expect(r1.balances['main'], 2500000 - 35000 - 450000 - 638);
expect(r1.balances['usd1'], 10000 - 2000);
expect(r1.balances['btc1'], 161);
final p2 = await imp.preview(backup);
expect(p2.newTxns, 0); expect(p2.existingTxns, 4);
await imp.apply(backup);
expect(await countRows(db, 'txns'), 4);
final usd = await (db.select(db.txns)..where((t) => t.uid.equals('usdTx'))).getSingle();
expect(usd.accountCurrencyCode, 'USD'); expect(usd.amountInAccountCurrency, 2000);
expect(mapLegacyIcon('cafe'), isNot('question'));
expect(mapLegacyIcon('definitely_unknown'), 'question');
// failure leaves DB untouched (fresh in-memory db2):
final broken = backup.copyWithTxn(backup.txns.first.copyWith(uid: 'bad', accountCurrencyCode: null, amountInAccountCurrency: null, amountInRealCurrency: null));
await expectLater(LegacyImporter(db2).apply(broken), throwsA(isA<LegacyBackupException>()));
expect(await countRows(db2, 'accounts'), 0);
```

Test helpers (in the test file): `Future<int> countRows(AppDatabase db, String table)` via `customSelect('select count(*) c from $table where isRemoved = 0')`; DTOs get `copyWith`, and `LegacyBackup.copyWithTxn(LegacyTxn t)` returns a copy with `t` appended (define these in `legacy_models.dart` — they are cheap and useful later).

- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** → PASS.
- [ ] **Step 5: Commit** `feat(import): idempotent legacy importer with preview`.

---

### Task 10: Theme, accounts screen, import flow, on-device check

**Files:**
- Create: `lib/app/theme.dart`, `lib/app/router.dart`, `lib/providers.dart`, `lib/features/accounts/accounts_screen.dart`, `lib/features/import/import_screen.dart`
- Modify: `lib/main.dart`
- Test: `test/widget/accounts_screen_test.dart`

**Interfaces:**
- Consumes: `AccountsRepo`, `LedgerRepo`, `accountBalances`, `totalInBase`, `formatMoney`, `readLegacyBackup`, `LegacyImporter`.
- Produces: providers `databaseProvider`, `accountsRepoProvider`, `ledgerRepoProvider`, `balancesProvider` (`StreamProvider<AccountsSummary>` with `List<(Account, int balance)>` and `int totalInBase`); routes `/accounts` (initial), `/import`.

UI per `UI-SPEC.md` §1 and §3.5: green rounded app bar «Рахунки», «Загалом:» + big total, list of white cards (icon circle in account color, title, balance right). Empty state: text «Ще немає рахунків» and two buttons «Імпортувати з бекапу» (→ `/import`) and «Почати з нуля» (creates account «Головний», UAH, icon `cash`). App bar action: import icon → `/import`.

Import screen: «Вибрати файл .mmbackup» (file_picker, any file type) → reading spinner → preview card with counts (Рахунків: N нових / M є, Категорій…, Операцій…, Переказів…, Без рахунку: K) → «Імпортувати» → result: per-account balance list and total, button «Готово» → `/accounts`. `LegacyBackupException.message` shown in a red card; DB untouched.

- [ ] **Step 1: Failing widget test** — with an in-memory DB seeded with account «Головний» (UAH) and income 2 188 500: pump app at `/accounts`; expect `find.text('Рахунки')`, `find.text('Головний')`, `find.text('21\u00A0885\u00A0₴')` twice (card + total). With empty DB: expect `find.text('Імпортувати з бекапу')`.
- [ ] **Step 2: Run** → FAIL. **Step 3: Implement.** **Step 4: Run** → PASS; also `flutter analyze` → no issues; `flutter test` (all) → PASS.
- [ ] **Step 5: Commit** `feat(ui): accounts screen and legacy import flow`.
- [ ] **Step 6: On-device check (manual, real data stays local)** — connect phone; `flutter build apk --debug`; `adb install -r build/app/outputs/flutter-apk/app-debug.apk`; `adb push <owner's .mmbackup> /sdcard/Download/`; in app: Імпортувати → pick file → apply. Compare each account balance and the total with the old app's «Рахунки» screen. If balances differ: investigate the opening-balance encoding (spec §5.3 open question) on the real DB locally (`sqlite3` queries on the extracted copy in the scratchpad), add the rule to `LegacyImporter` with a fixture case + test reproducing it, re-run. Record the finding in the spec §5.3. Re-import once more → preview shows 0 new.
- [ ] **Step 7: Commit** any fix `fix(import): <what>`.
