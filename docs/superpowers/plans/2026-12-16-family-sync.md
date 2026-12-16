# Family sync Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** One household login syncs accounts, categories, transactions, transfers and reminders between phones through Firestore, offline-first, then end-to-end encrypted.

**Architecture:** A `SyncEngine` (pure Dart, `lib/data/sync/`) pushes local rows the cloud has not seen and pulls cloud docs newer than a server-time watermark, merging per row by `modified` (last writer wins). The cloud is behind a `CloudStore` interface (fake in tests, Firestore in the app) and identity behind `AuthService`. A new local table `cloud_rows` remembers the `modified` the cloud holds per row, so push needs no clock watermark and never echoes pulled rows. A `DocCodec` turns rows into doc payloads: plaintext JSON (`enc: 0`) first, AES-GCM (`enc: 1`) in Task 6.

**Tech Stack:** Flutter 3.50, drift, Riverpod 3; new: `firebase_core`, `firebase_auth`, `cloud_firestore`, `cryptography`, `flutter_secure_storage` (uuid 4.x already has v5).

**Spec:** `docs/superpowers/specs/2026-12-16-family-sync-design.md`

## Global Constraints

- Synced tables: `accounts`, `categories`, `txns`, `transfers`, `reminders`. Never synced: `rates`, `settings`, `cloud_rows`.
- Cloud doc: `households/{householdId}/rows/{table}~{uid}` with `table, uid, modified, isRemoved, serverAt (server timestamp), device, enc, data`.
- LWW: a cloud row is applied only if missing locally or `cloud.modified > local.modified`. Soft deletes only on synced tables.
- Category `useCount`/`lastUse` are local-only: not in `data`, not overwritten on apply, and updating them does not bump `modified`.
- Auto-added payments: uid = UUID v5(namespace `6f9b0c1e-8d4a-4e2b-9a57-0b1d2c3e4f50`, `'$reminderUid|$date'`), `created = modified = '${date}T00:00:00.000Z'`; never re-created if a row with that uid exists (even removed).
- Apply order in a pull: accounts, categories, reminders, txns, transfers.
- Different household than `sync.householdId` + local data → only «Замінити даними з хмари».
- Ukrainian copy exactly as in the spec; `material_ui` imports; tests seed before `pumpApp`, `settleDb`, no `pumpAndSettle`.
- Commits end with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. Owner's phone: `adb install -r` only.

## Review Focus

1. Both phones edit offline, then reconnect in either order → both end with the same rows, newest edit per row wins (Task 4 two-phone test).
2. A phone whose clock is hours off → it still receives every row (pull by `serverAt`), only LWW is affected (Task 4: fake store assigns serverAt itself).
3. App killed between a successful cloud batch and the local `cloud_rows` update → next push re-sends those rows harmlessly (idempotent upserts); killed before the batch → rows still pending (Task 4).
4. First upload of years of data (≈10k rows) → batches of ≤ 500, progress text, resumable (Task 4 test with 1 200 rows → 3 batches).
5. Sign out, sign in to another household with local data → no merge offered; «Замінити» leaves only the new household's rows (Task 5).

---

### Task 1: Local preparation (counters, deterministic auto-add)

**Files:** Modify `lib/data/repo/txn_repo.dart`, `lib/data/repo/reminders_repo.dart`; Test `test/data/txn_repo_test.dart`, `test/data/reminders_repo_test.dart`.

**Interfaces — Produces:** `TxnRepo.create(TxnDraft d, {String? uid, String? stamp})` (both optional; `stamp` used for created+modified); `String autoTxnUid(String reminderUid, String date)` in `reminders_repo.dart`.

- [ ] **Step 1: Failing tests:**
  - creating/updating/duplicating a txn leaves the category's `modified` unchanged while `useCount`/`lastUse` still move.
  - `autoAddDue` books uid `autoTxnUid('r1', '2026-10-15')` with `modified == '2026-10-15T00:00:00.000Z'`; calling it on a second DB with the same reminder produces the same uid; if that txn is soft-deleted and `lastAddedDate` is reset to null, `autoAddDue` does not re-create or un-delete it.
- [ ] **Step 2:** run → FAIL. **Step 3:** implement (`_touchCategory` writes no `modified`; `autoAddDue` skips existing uids). **Step 4:** full `flutter test` → PASS.
- [ ] **Step 5: Commit** `feat(sync-prep): local-only category counters, deterministic auto-added payments`.

### Task 2: Synced tables, codec and `cloud_rows`

**Files:** Create `lib/data/sync/synced_tables.dart`, `lib/data/sync/doc_codec.dart`; Modify `lib/data/db/tables.dart`, `lib/data/db/app_database.dart` (schema 3: `CloudRows(tableName, uid, modified)`, PK `(tableName, uid)`); Test `test/data/sync_codec_test.dart`, `test/data/migration_test.dart`.

**Interfaces — Produces:**
- `class CloudDoc { String table, uid, modified; bool isRemoved; int enc; String data; int? serverAt; String device; }`
- `abstract class SyncedTable { String get name; Future<List<Map<String, Object?>>> pending(AppDatabase db); Future<Map<String, Object?>?> local(AppDatabase db, String uid); Future<void> apply(AppDatabase db, Map<String, Object?> json); }` and `const syncedTables` in apply order.
- `abstract class DocCodec { int get enc; String encode(Map<String, Object?> row); Map<String, Object?> decode(CloudDoc d); }`, `class PlainCodec` (`enc 0`, JSON via drift `toJson()`; categories omit `useCount`, `lastUse`).

- [ ] **Step 1: Failing tests:** each synced table round-trips a row through `PlainCodec` + `apply` into a second DB unchanged (categories keep the target DB's own `useCount`/`lastUse`); `pending` lists rows missing from `cloud_rows` or with a different `modified`; v2→v3 migration keeps data and creates `cloud_rows`.
- [ ] **Steps 2–4:** FAIL → implement → PASS (full suite).
- [ ] **Step 5: Commit** `feat(sync): synced table registry, plain codec, cloud_rows`.

### Task 3: `CloudStore` and the fake

**Files:** Create `lib/data/sync/cloud_store.dart`, `test/support/fake_cloud.dart`; Test `test/data/fake_cloud_test.dart`.

**Interfaces — Produces:** `abstract class CloudStore { Future<bool> isEmpty(); Future<void> put(List<CloudDoc> docs); Future<List<CloudDoc>> since(int serverAt, {int limit = 500}); Stream<void> changes(); Future<void> clear(); }` (`put` throws on failure, all-or-nothing per call, ≤ 500 docs). `FakeCloudStore` assigns increasing `serverAt` itself, can be told to fail the next `put`, and counts calls.

- [ ] Steps: failing test of fake semantics (ordering, limit, failure leaves store unchanged) → implement → PASS → commit `test(sync): cloud store interface and fake`.

### Task 4: `SyncEngine`

**Files:** Create `lib/data/sync/sync_engine.dart`; Test `test/data/sync_engine_test.dart`.

**Interfaces — Consumes:** Tasks 2–3. **Produces:** `class SyncEngine { SyncEngine(AppDatabase db, CloudStore cloud, DocCodec codec, {required String device}); Future<SyncResult> sync(); Future<FirstSignIn> inspect(); Future<void> start(FirstSignInChoice c); }` with `enum FirstSignIn { upload, download, choose, replaceOnly }`, `enum FirstSignInChoice { merge, replace }`; local settings keys `sync.pulledAt`, `sync.householdId`.

- [ ] **Step 1: Failing tests** (two in-memory DBs = two phones, one `FakeCloudStore`):
  - A creates account+txn, syncs; B syncs → same rows; B edits the txn later, both sync → A has B's edit; A deletes it → B sees `isRemoved`.
  - Both edit the same row offline (A at 10:00, B at 10:05 by `modified`), sync A then B, then A → both have B's version; reversed order gives the same result.
  - Rename of a category on A survives B adding transactions in that category.
  - Both phones auto-add the same monthly payment → one txn in the cloud; A deletes it, B (offline, `lastAddedDate` null) auto-adds again and syncs → still removed everywhere.
  - Second sync with nothing changed puts nothing (`put` call count unchanged); pulled rows are not pushed back.
  - 1 200 pending rows → 3 `put` calls; failing the 2nd leaves its rows pending and the next sync finishes them.
  - `inspect`: empty cloud → `upload`; empty local → `download`; both → `choose`; stored `sync.householdId` differs and local has data → `replaceOnly`. `start(replace)` leaves exactly the cloud rows locally; `start(merge)` leaves the union with LWW.
- [ ] **Steps 2–4:** FAIL → implement → PASS.
- [ ] **Step 5: Commit** `feat(sync): sync engine with LWW merge and first sign-in`.

### Task 5: Sign-in screen and triggers (fake auth)

**Files:** Create `lib/data/sync/auth_service.dart`, `lib/features/settings/sync_screen.dart`, `lib/data/sync/sync_controller.dart`; Modify `lib/features/settings/settings_screen.dart`, `lib/features/settings/backup_screen.dart`, `lib/main.dart`, `lib/providers.dart`, `lib/app/router.dart` (`/settings/sync`); Test `test/widget/sync_screen_test.dart`.

**Interfaces — Produces:** `abstract class AuthService { Stream<AuthUser?> user(); Future<AuthUser> signIn(String email, String password); Future<AuthUser> register(String email, String password); Future<void> resetPassword(String email); Future<void> signOut(); }`, `class AuthUser { String uid, email; }`; providers `authServiceProvider`, `cloudStoreProvider` (family by household), `syncControllerProvider` (runs `sync()` on start, resume, 3 s after local writes via drift `tableUpdates`, on cloud `changes()`, and «Синхронізувати зараз»; never two at once).

- [ ] **Step 1: Failing widget tests** with fake auth + fake cloud: «Налаштування» → `Синхронізація`; register shows signed-in state with `Остання синхронізація:`; existing cloud data + local data shows `У хмарі вже є дані цієї сім'ї.` with `Об'єднати` / `Замінити даними з хмари`; another household shows only `Замінити даними з хмари`; wrong password shows `Неправильний email або пароль`; `Вийти` keeps local data; a local edit reaches the fake cloud after 3 s; while signed in, restore asks `Дані в хмарі теж буде замінено.` and delete-all signs out.
- [ ] **Steps 2–4:** FAIL → implement → PASS (full suite).
- [ ] **Step 5: Commit** `feat(sync): sync settings screen and automatic triggers`.

### Task 6: Encryption (step 2)

**Files:** Create `lib/data/sync/crypto_codec.dart`, `lib/data/sync/key_store.dart`; Modify `sync_engine.dart` (re-encrypt `enc: 0` docs once; wrong key → `SyncResult.needsPassword`), `sync_screen.dart` (password prompt; `Завантажити дані з цього телефона в хмару заново`); Test `test/data/crypto_codec_test.dart`, `test/data/sync_engine_test.dart`.

**Interfaces — Produces:** `Future<SecretKey> deriveKey(String password, String householdId)` (Argon2id, 64 MiB, 3 iterations, parallelism 1, 32 bytes); `class CryptoCodec implements DocCodec` (`enc 1`, AES-256-GCM, random 12-byte nonce, `data = base64(nonce + ciphertext + tag)`); `KeyStore` over `flutter_secure_storage`.

- [ ] **Step 1: Failing tests:** round-trip; ciphertext differs per encode; tampered data or wrong key → `CryptoFailure`; engine with `CryptoCodec` migrates every `enc: 0` doc to `enc: 1` once; a phone with a stale key gets `needsPassword` and changes nothing; re-upload overwrites all docs with the new key.
- [ ] **Steps 2–4:** FAIL → implement → PASS. Measure `deriveKey` on the device in Task 8 (target ≈ 1 s; lower memory if slower).
- [ ] **Step 5: Commit** `feat(sync): end-to-end encryption of cloud rows`.

### Task 7: Firebase wiring — **needs the owner's `google-services.json`**

**Files:** Add `android/app/google-services.json` (owner), Gradle plugin; Create `lib/platform/firebase_auth_service.dart`, `lib/platform/firestore_cloud_store.dart`, `firestore.rules`, `firestore.indexes.json`; Modify `lib/main.dart` (`Firebase.initializeApp`), `pubspec.yaml`.

- [ ] **Step 0: Stop and ask the owner** for the Firebase project (Auth: email/password on; Firestore in production mode, region `europe-central2`) and `google-services.json`; give click-by-click steps.
- [ ] **Step 1:** add packages; `flutter build apk --debug` must succeed on Flutter 3.50 (if a FlutterFire package does not build, stop and report).
- [ ] **Step 2:** implement both adapters against the interfaces (`put` = `WriteBatch` ≤ 500 with `serverAt: FieldValue.serverTimestamp()`; `since` = `where serverAt > Timestamp` `orderBy serverAt` `limit`; `changes` = snapshots of the newest doc). Rules: `match /households/{h}/{document=**} { allow read, write: if request.auth != null && request.auth.uid == h; }`. Map auth errors to the Ukrainian messages.
- [ ] **Step 3:** `flutter analyze`, `flutter test` → pass; owner deploys rules (or via the console).
- [ ] **Step 4: Commit** `feat(sync): Firebase auth and Firestore adapters`.

### Task 8: Two-phone check (with the owner)

- [ ] Install on the owner's phone (`-r`), create the household account, first upload (time it, count rows), install on the wife's phone, sign in → `Замінити даними з хмари`; add a test transaction on one phone → appears on the other; delete it on the other → gone on both; compare «Загалом» on both phones; airplane mode edit → syncs after reconnect; reinstall test only on the wife's phone after confirming her data is in the cloud. Measure `deriveKey` time. Remove test records.
