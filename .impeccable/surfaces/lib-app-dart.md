---
version: 1
slug: "lib-app-dart"
primary_target: "lib/app.dart"
related_targets: []
---

# Mobile Surface Brief — Personal Finance Tracking

- **Scope**: Full adaptive Flutter mobile app (`personal_finance_tracking_mobile`) — Monthly Review (`home`) with editable Monthly Revenue and Category Detail drill-down, Daily Activity (`transactions`) with search/category/payment filters and edit/delete, Quick Add / Edit Expense bottom sheet (daily vs. travel scope, category + payment method chips, live FX rate preview), Travel & Event Groups (`groups` + `group_detail`) with Join by 6-digit Invitation Number and Travel Currency Converter, Profile/Settings (`settings`) with Default Monthly Revenue, Custom Categories CRUD, Custom Payment Methods CRUD, Base Currency, Language (`en`/`zh`), Light/Dark/System theme, and Auth (`login`/`register`).
- **Mode**: Operate
- **Platform**: Adaptive (Android Material 3 + iOS HIG safe areas, edge-swipe back, tabular numerals, 48dp/44pt touch targets, Light & Dark first-class themes, bilingual EN/ZH).
- **Binding Constraints**: Strict separation between Daily Spending and Travel/Event Groups; selection-only payment tags (no wallet balances, no transfers); avoid generic lifeless monochrome grey/white card templates; zero hardcoded UI strings.

## Direction contract

- **THESIS:** **Indigo Pocket Book** treats personal money management like a calm, high-trust everyday household ledger (Japanese Kakeibo discipline in a native mobile shell), refusing the lifeless monochrome grey-and-white card stack and flashy dark neon fintech tropes.
- **OWN-WORLD:** Committed deep sumi-indigo header band (`#1B365D` in light, `#13233A` in dark) paired with cool-washi paper canvas (`#F3F4F0` / `#0E131B`), crisp white ledger sheets (`#FFFFFF` / `#161E2B`) separated by quiet hairline rules (`#DDE1D8` / `#263245`), persimmon-vermilion primary Add Expense action (`#C84B31` / `#E0674C`), deep teal savings tone (`#0F766E` / `#2DD4BF`), warm ochre travel/FX scope badge (`#B86B1B` / `#EAB308`), and clean adaptive native UI typography with strict tabular figures.
- **STORY:** Opening the app immediately tells the user how much of this month's revenue they saved, lets them tap Monthly Revenue to adjust it, reveals which spending categories drive daily outflow via an unbroken header allocation bar and proportional rows, drills into any category's individual receipts on tap, keeps travel/event budgets isolated with locked home-currency equivalents, and logs a new expense in one thumb tap.
- **FIRST VIEWPORT:** Adaptive top status-safe deep sumi-indigo Monthly Review header carrying greeting, month switcher (`< Dec 2026 >`), headline Total Saved with Savings Rate pill, tappable Monthly Revenue cell (`Default`/`Custom`) beside Daily Spending count/total, and the live multi-category Revenue Allocation Strip; directly beneath on cool-washi ground sits the crisp white Spending by Category sheet with inline proportional fill bars and right-aligned tabular RM totals, anchored by a 4-tab bottom NavigationBar (`Home`, `Groups`, `Activity`, `Profile` — or left `NavigationRail` on tablets >= 768dp) and a persimmon `+` Add Expense FAB.
- **FORM:** Indigo Pocket Book (Japanese Kakeibo household pocket ledger), grounded candidate #3 (raised by Star Atlas proportional magnitude bars, Factory Catalog unbroken allocation strip, Crouwel tabular column alignment, Botanical fixed cross-month scale, and Variable Font numeric scale contrast), seed:acb17b935b2be917.
- **FINISH:** "unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance"
