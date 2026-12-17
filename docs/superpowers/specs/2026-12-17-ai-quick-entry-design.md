# AI quick entry — design (short)

Approved by the owner on 2026-12-17. Personal use only (owner's own API key).

## Intent
Typing transactions is the most frequent and most tedious action. A phrase («кава 85 з монобанку», «зарплата 40 000 вчора») should become a ready transaction form.

## Goals
- «✨» button on the home screen, shown only when the assistant is on and a key is stored. Opens a dialog with one text field (voice via the keyboard's mic) and «Розібрати».
- Claude returns amount, currency, type, account, category, date, comment; the normal transaction form opens prefilled. Nothing is saved without «Додати».
- Sent to the API: the phrase, today's date, account titles (+ currency) and category titles by type. No history, no balances.
- Unknown account/category names → field left empty, never invented.
- «Налаштування» → «ШІ-помічник»: switch (off by default) and API key field; key in Android secure storage, never synced, never in git.
- Offline / no key: no button, app unchanged.

## Non-goals
Chat, questions about data, monthly summaries (later, only if this sticks); friends' use; on-device models.

## Approaches
- Provider: Claude API — owner's choice of model: **Claude Sonnet 5.5** (`claude-sonnet-5-5`).
- Transport: raw HTTPS with the existing `http` package (no official Dart SDK); structured output via `output_config.format` (`json_schema`), `effort: low`; server-side refusal fallback (`fallbacks: "default"`, beta `server-side-fallback-2026-07-01`).
- Rejected: free-text parsing without a schema (fragile); auto-saving (wrong amounts slip in).
