# AI quick entry Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:executing-plans. Steps use checkbox (`- [ ]`) syntax.

**Goal:** Phrase → prefilled transaction form via Claude Sonnet 5.5. **Spec:** `docs/superpowers/specs/2026-12-17-ai-quick-entry-design.md`

## Global Constraints
- `POST https://api.anthropic.com/v1/messages`, headers `x-api-key`, `anthropic-version: 2026-10-21`, `anthropic-beta: server-side-fallback-2026-07-01`, `content-type: application/json`.
- Body: `model: "claude-sonnet-5-5"`, `max_tokens: 2048`, `fallbacks: "default"`, `output_config: {effort: "low", format: {type: "json_schema", schema}}`; check `stop_reason` (`refusal`, `max_tokens`) before reading the text block.
- Local settings only (`ai.enabled`); key in secure storage (`ai.key`); HTTP through `httpClientProvider` (tests: MockClient).
- Ukrainian copy as in the spec; commits end with the Opus 5.5 co-author line.

## Review Focus
1. Model names an account/category that does not exist → empty field. 2. Amount like «1 200,50» or «1.2к» → parsed or left empty, never wrong silently (the user sees the form). 3. 401 / 429 / no network → clear Ukrainian message, dialog stays open. 4. Refusal → message, no form. 5. Income vs expense picks categories of that type only.

### Task 1: `AiEntryService` (pure request/response)
**Files:** Create `lib/data/ai/ai_entry.dart`; Test `test/data/ai_entry_test.dart`.
**Produces:** `class TxnPrefill { String type; String? accountUid, categoryUid, currencyCode, date, comment; int? amount; }`; `class AiException { String message; }`; `class AiEntryService { AiEntryService(http.Client, String apiKey); Future<TxnPrefill> parse(String phrase, {required DateTime today, required List<Account> accounts, required List<Category> categories}); }`.
- [ ] Tests (MockClient): request headers/body (model, effort, schema, fallbacks, phrase, date, account and category titles); response JSON → prefill with uids by title (case-insensitive), amount in minor units of the chosen currency; unknown names → null; `refusal` → `AiException('ШІ відмовився обробити цю фразу')`; 401 → `'Неправильний API-ключ'`; 429 → `'Забагато запитів, спробуйте за хвилину'`; socket error → `"Немає з'єднання з інтернетом"`. RED → implement → GREEN → commit `feat(ai): phrase parsing service`.

### Task 2: Settings, button, prefilled form
**Files:** Create `lib/features/settings/ai_screen.dart`, `lib/features/home/ai_entry_dialog.dart`; Modify `settings_screen.dart`, `home_screen.dart`, `txn_form_screen.dart` (`prefill` param), `router.dart` (`/settings/ai`; `/tx/new` with `extra: TxnPrefill`), `providers.dart`, `icons.dart` (sparkle); Test `test/widget/ai_entry_test.dart`.
- [ ] Tests: «✨» hidden until switch on + key saved; phrase → MockClient JSON → form shows amount, account, category, date, comment; nothing in `txns` until «Додати»; error text stays in the dialog. RED → implement → GREEN; full suite; analyze; commit `feat(ai): quick entry from a phrase`.

### Task 3: Device check with the owner's key (owner types the key on the phone).
