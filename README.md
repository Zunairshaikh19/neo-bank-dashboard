# Nova Bank · Neo-bank Dashboard (Flutter)

A modern neo-bank dashboard UI built with Flutter. It shows a full mobile banking experience: an animated balance card, quick actions, a send-money flow, spending insights with charts, card management and a light/dark theme. All data is mocked behind a repository layer, so a real API can be plugged in without touching the UI.

> Portfolio project by **Zunair Shaikh**. Built to show clean architecture, custom UI, charts, animations and state management in Flutter.

<p align="center">
  <img src="screenshots/home_light.png" width="240" alt="Home (light)" />
  <img src="screenshots/insights_light.png" width="240" alt="Insights (light)" />
  <img src="screenshots/cards_light.png" width="240" alt="Cards (light)" />
</p>

<p align="center">
  <img src="screenshots/home_dark.png" width="240" alt="Home (dark)" />
  <img src="screenshots/insights_dark.png" width="240" alt="Insights (dark)" />
  <img src="screenshots/cards_dark.png" width="240" alt="Cards (dark)" />
</p>

<p align="center">
  <img src="screenshots/send_money.png" width="240" alt="Send money" />
  <img src="screenshots/profile_light.png" width="240" alt="Profile and settings" />
</p>

## Features

**Home dashboard**
- Gradient balance card with a count-up animation and a show/hide balance toggle
- Income and spending summary for the selected period
- Quick actions: Send, Request, Top up, Bills (with a tap-scale animation)
- 7-day spending bar chart with tooltips
- Savings pockets with animated progress bars
- Recent activity list with "See all"

**Send money**
- Bottom sheet with a contact picker and a custom number pad
- Input validation (one decimal point, two decimal places, max length)
- Animated success state; the transfer shows up at the top of the activity feed

**Insights**
- Week / 30-day range switch
- Daily spending line chart with a gradient fill
- Interactive donut chart by category (tap a slice to see its total)
- Category breakdown with share bars
- Budget card that turns red when you go over budget

**Cards**
- Swipeable card carousel with scale effect and page indicator
- Freeze / unfreeze a card (frost overlay animation)
- Reveal card number, monthly limit progress, card details

**Transactions**
- Grouped by day (Today, Yesterday, date)
- Search and filter by category

**Profile & theme**
- Dark mode toggle from the header or the settings screen, with an animated theme switch
- Settings groups for preferences, security and support

## Tech stack

| Area | Choice |
| --- | --- |
| Framework | Flutter 3.27, Dart 3.6, Material 3 |
| State management | `provider` (`ChangeNotifier`) |
| Charts | `fl_chart` |
| Typography | `google_fonts` (Plus Jakarta Sans) |
| Formatting | `intl` |

## Architecture

```
lib/
├── main.dart                  # Providers + app entry
├── app.dart                   # MaterialApp, light/dark themes
├── core/
│   ├── theme/                 # AppColors, AppTheme (light + dark)
│   └── utils/formatters.dart  # Money, dates, card number formatting
├── data/
│   ├── models/                # Transaction, BankCard, SavingsPocket, Contact
│   └── repositories/          # BankRepository interface + MockBankRepository
├── state/
│   ├── dashboard_controller.dart  # Loading, insights maths, freeze, send money
│   └── theme_controller.dart      # Light / dark mode
└── features/
    ├── shell/                 # Bottom navigation
    ├── home/                  # Dashboard + its widgets
    ├── insights/              # Charts and budget
    ├── cards/                 # Card carousel and controls
    ├── transactions/          # Full list, search, filters
    ├── transfer/              # Send money sheet
    └── profile/               # Profile and settings
```

- **UI never talks to data directly.** Screens read from `DashboardController`, which reads from the `BankRepository` interface. Replacing `MockBankRepository` with an HTTP client is a one-line change in `main.dart`.
- **Derived data lives in the controller** (spending by category, daily totals, grouped transactions), so widgets stay simple and the logic is unit-tested.
- **Theme tokens in one place** (`AppColors`, `AppTheme`), so both light and dark modes stay consistent.

## Getting started

```bash
git clone https://github.com/Zunairshaikh19/neo-bank-dashboard.git
cd neo-bank-dashboard
flutter pub get
flutter run            # Android / iOS device or emulator
flutter run -d chrome  # or run it on the web
```

Run the checks:

```bash
flutter analyze
flutter test
```

## Tests

`test/dashboard_controller_test.dart` covers the controller logic: loading and sorting, total balance, spending maths per range, freezing cards and sending money.

## Notes

- All names, amounts and card numbers are fake demo data.
- "Request", "Top up" and "Bills" are demo actions that show a snackbar.

## License

MIT
