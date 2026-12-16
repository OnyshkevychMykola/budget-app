# Family sync — design

Approved direction by the owner on 2026-12-16 (approach B, built in two steps).

## Intent
The owner and his wife keep one family budget on two Android phones: shared cash and each one's bank accounts, all visible to both. Data must survive deleting the app. The app stays non-commercial and personal, but the owner wants to give it to friends, so other households must be able to use it with their own, isolated data — and their finances should not be readable by the owner either.

## Goals
- One **household account** (email + password) per family; both phones sign in with the same credentials. No invites, roles or per-member permissions.
- Friends register their own household accounts; households are isolated.
- Offline-first stays: the app works without network or without signing in at all (sign-in optional, from «Налаштування»).
- Synced: accounts, categories, transactions, transfers, reminders (regular payments).
- Not synced (per device): theme, first weekday, default period, rates (each phone refreshes its own), PIN-related keys, sync watermarks.
- Changes flow both ways: on start, on resume, shortly after a local change, and live (Firestore listener) while the app is open; offline changes are queued and sent later.
- Conflicts: per row, last writer wins by `modified`.
- Reinstall / new phone: sign in → everything comes back.
- **Step 2 (before giving the app to friends):** end-to-end encryption — the cloud holds only ciphertext plus the merge fields.

## Non-goals
- Personal/private accounts hidden from the other spouse; per-member permissions; one person in several households.
- iOS, web.
- Field-level merge, change history, push notifications from the other phone.

## Anti-goals (failure even if it "works")
- Data loss: a sync that deletes or overwrites newer data, or a first sign-in that wipes a phone's existing data without asking.
- Double-booked regular payments (both phones auto-add the same occurrence).
- Plaintext family finances on a server once friends use the app.
- Costs: anything beyond the free tier for a few households.

## Constraints
- Existing schema already has sync columns on every synced row: `uid` (UUID), `created`, `modified` (UTC ISO), `isRemoved` (soft delete). Hard deletes must not be used for synced tables.
- Flutter 3.50 / drift / Riverpod 3 stack; `material_ui` UI; Ukrainian copy.
- Firebase project is created by the owner under his Google account (free Spark plan); the app ships its `google-services.json`. Friends use the same project.
- Owner's real data on his phone must never be lost during rollout (device checks use `adb install -r`, never `pm clear`).

## Approaches
- **A. Firebase Auth + Firestore, plaintext rows** — simplest; owner could read friends' data in the console.
- **B. Same + client-side encryption** — **chosen**; delivered as step 1 (A) then step 2 (encryption) before friends get the app. Costs ~⅓ more work; a forgotten household password loses the cloud copy (local data and backup files remain).
- **C. Shared file on the household's Google Drive** — no server, but both phones must use one Google account, whole-file sync, coarse conflicts.
- Rejected: Supabase free tier (pauses after a week idle), self-hosted server (cost and admin).

## Decided by the owner
- Household = one shared login; friends = their own logins.
- Approach B in two steps.
- Approved playback: sign-in optional; synced/not-synced lists above; first sign-in rules; live updates; LWW; deterministic IDs for auto-added payments; password-derived key; password reset = re-upload from a phone that still has data.

## How it works

### Cloud layout (Firestore)
- Firebase Auth email/password; the household id is the auth `uid`.
- `households/{householdId}/rows/{table}~{rowUid}` — one document per synced row:
  `table`, `uid`, `modified` (row's own ISO stamp, for LWW), `isRemoved`, `serverAt` (`FieldValue.serverTimestamp()`, for pull watermarks), `device` (installation id), `data` (step 1: the row as JSON; step 2: base64 ciphertext of that JSON).
- Security rules: read/write only when `request.auth.uid == householdId`.

### Sync engine (`lib/data/sync/`)
- **Push:** rows whose `modified` is newer than the per-table push watermark are written in batches (≤ 500 per batch); watermarks are local-only settings.
- **Pull:** query `serverAt > lastPulledAt`, ordered by `serverAt`; apply each row if `remote.modified > local.modified` or the row is missing locally; drift streams update screens. Uses `serverAt` (not device clocks) so a phone with a wrong clock never misses rows.
- **Live:** a snapshot listener on the same query while the app is in the foreground.
- **Triggers:** start, resume, ~3 s debounce after a local write, manual «Синхронізувати зараз».
- A remote row never overwrites a newer local row; a deleted row is `isRemoved = true` and stays.
- The legacy importer, own-backup restore and every repo write already stamp `modified`; synced writes stay soft deletes.

### First sign-in on a phone
- Cloud empty → upload all local rows.
- Cloud has data, local empty → download.
- Both have data → dialog `У хмарі вже є дані цієї сім'ї.` with `Об'єднати` (LWW merge both ways) and `Замінити даними з хмари` (local synced tables cleared, then download); cancel = stay signed out.

### Regular payments on two phones
- Auto-added transactions get a deterministic uid: UUID v5 of `reminderUid + date` (fixed app namespace), so both phones produce the same row and the merge deduplicates it. `lastAddedDate` is synced with the reminder; LWW on it is harmless because booking is idempotent per uid.

### Encryption (step 2)
- Key = Argon2id(household password, salt = householdId) → 256-bit, derived at sign-in and kept in Android secure storage (not asked again).
- `data` = AES-256-GCM(JSON) with a random nonce per write; merge fields stay plaintext.
- A wrong key (password changed elsewhere) → decryption fails → the phone asks for the password again.
- Password reset by email: the cloud copy becomes unreadable; the app offers `Завантажити дані з цього телефона в хмару заново` (re-encrypt and overwrite).
- Migration from step 1: the first signed-in run of step 2 re-encrypts every row.

### Screens («Налаштування» → «Синхронізація»)
- Signed out: email, password, `Увійти`, `Створити обліковий запис сім'ї`, `Забули пароль?`; note that one login is shared by the family.
- Signed in: email, `Остання синхронізація: <time>`, `Синхронізувати зараз`, `Вийти` (local data stays).
- Errors in Ukrainian (wrong password, no network, email taken).

### Answers to the builder check
- **Base currency** stays fixed at UAH (owner decision D1), so `amountInDefaultCurrency` means the same on both phones; the `defaultCurrency` setting is not synced.
- **Notifications** do not exist in the app, nothing to reschedule after a pull.
- **Prerequisite:** the owner creates the Firebase project and gives `google-services.json` (debug SHA-1 registered). Until then the engine is built and tested against the fake cloud store; real Firebase is wired last.

### My calls (owner may revisit)
- **Doc format version from day 1:** every cloud doc carries `enc` (`0` = plaintext JSON, `1` = AES-GCM). Step 2 re-encrypts `enc: 0` docs; both phones are updated together.
- **Category usage counters** (`useCount`, `lastUse`) are local-only: updating them no longer bumps `modified`, and they are not applied from the cloud. Otherwise every transaction would make the two phones fight over category rows, and a counter bump could overwrite a rename.
- **Auto-added payments keep a deterministic `modified`** (`<date>T00:00:00.000Z`) besides the deterministic uid. Any real edit or deletion (stamped "now") always wins over a later re-booking by the other phone, so a deleted occurrence never comes back. An existing row with that uid (even removed) is never re-created. Start runs a pull before auto-add.
- **Apply order** within a pull: accounts, categories, reminders, then transactions and transfers. Rows that point to missing or removed accounts/categories are kept; screens already show `Видалений рахунок` / the old category name.
- **Signing in to a different household** than the one this phone last used: if local data exists, only `Замінити даними з хмари` is offered (no merge), so two families never mix. The last household id is kept locally.
- **Open registration** (no invite codes, no email verification, no App Check in v1): households are isolated by rules; abuse risk is low for an app shared with friends. App Check can be added if quotas are ever hit.
- **Argon2id parameters** tuned on the owner's Redmi Note 7 to about one second at sign-in (starting point: 64 MiB, 3 iterations).
- While signed in, «Відновити з файлу» confirms `Дані в хмарі теж буде замінено.`; restored rows are stamped now and cloud rows missing from the backup are marked removed.
- While signed in, «Видалити всі дані» deletes local data and signs out; the cloud copy stays (text says so).
- Rates are not synced (each phone refreshes; manual rates are per phone).

## Left to the builder
- Exact package versions compatible with Flutter 3.50 (`firebase_core`, `firebase_auth`, `cloud_firestore`, `cryptography`, `flutter_secure_storage`, `uuid` v5); if a FlutterFire package does not build on 3.50, report before working around it.
- Debounce and batch sizes; installation id storage; how the engine is split into files; test seams (a fake cloud store interface so the engine is unit-tested without Firebase).
- Firestore indexes required by the pull query.
