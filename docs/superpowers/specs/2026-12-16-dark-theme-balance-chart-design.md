# Dark theme + balance chart — design (short)

Approved by the owner on 2026-12-16.

## Intent
1. Dark theme: comfortable use at night; the `theme` setting already exists in `SettingsRepo`.
2. Balance chart: "how much money I had" at the end of each month / year.

## Goals
- `Тема` item in «Налаштування»: Системна / Світла / Темна. It is saved and applied immediately (`MaterialApp.themeMode`).
- Screen colours come from the theme (a light and a dark palette, chart colours included) instead of fixed `AppColors` text/background/card constants.
- New tab **БАЛАНС** in «Діаграми» next to ЗАГАЛЬНІ / ВИТРАТИ / ДОХІД, with groupings «по місяцях» and «за роками».
- Each bar = the total of the counted accounts at the bucket's end date (today for the current bucket): opening balance + transactions + transfers up to that date, in each account's currency, converted to UAH at **today's** rate.
- Counted accounts: not removed, not `ignoreInBalance`; **archived accounts included** (owner decision).
- Currencies without a rate are left out, with a note under the chart (like «Загалом»).
- The account picker works as in the other tabs (one account → its own history in UAH).
- Tapping a bar shows `31.12.2025: 812 340 ₴`.

## Non-goals
- Historical exchange rates (owner chose today's rate: "not critical for past assets").
- Weekly / daily groupings for the balance tab.

## Approaches
- Valuation: A) today's rate — **chosen** (simple, offline); B) archived NBU/CoinGecko rates — more accurate but network-bound and rate-limited; C) base amounts at operation time — shows "money put in", hides FX changes.
- Theme: palette via a `ThemeExtension` read with `Theme.of(context)` — the one sensible way in Flutter.

## Left to the builder
Palette values for dark mode; bar colour; where the pure balance-series function lives (core, Flutter-free).
