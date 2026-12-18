<div align="center">

# DriverCash

**An offline-first personal finance tracker for ride-hailing drivers**

Track orders, platform commissions, expenses, and wallet balances across Maxim and Grab, and see your *real* net profit.

![Flutter](https://img.shields.io/badge/Flutter-3.41-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.11-0175C2?logo=dart&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white)
![Material 3](https://img.shields.io/badge/UI-Material%203-6750A4)
![Status](https://img.shields.io/badge/Status-Active%20Development-1E9E5A)

</div>

---

## The Problem

Ride-hailing drivers in Indonesia often work on several platforms at once. Each platform deducts commissions and taxes differently, pays out in cash or digital wallets, and keeps its own balance. Most drivers can't answer a simple question: **"How much did I actually earn today?"**

Customer payments, wallet balances, and physical cash are easy to confuse with profit. DriverCash separates them with a ledger-based design so the numbers stay trustworthy.

## Screenshots

> Add screenshots to `docs/screenshots/` and update the paths below.

| Dashboard | Orders | Wallet | Reports |
|:---:|:---:|:---:|:---:|
| ![Dashboard](docs/screenshots/dashboard.png) | ![Orders](docs/screenshots/orders.png) | ![Wallet](docs/screenshots/wallet.png) | ![Reports](docs/screenshots/reports.png) |

## Download

Get the latest Android APK from the [Releases page](https://github.com/andika-tech/DriverCash/releases/latest).
Open it on your phone and allow "Install unknown apps" if prompted. Data stays on your device.
## Features

**Orders**
- Record orders per platform (Maxim, Grab) with fare, commission, tax, bonus, tip, payment method, and notes.
- Live net-income preview while typing.
- Edit, delete (swipe with confirmation), and "Save & Add Another" for fast end-of-day entry.
- Daily grouping with subtotals and platform filters.

**Expenses**
- Categories: fuel, parking, food, maintenance, other.
- Optional platform link, notes, and category filters.

**Dashboard**
- Today's gross income, commissions, taxes, bonuses and tips, expenses, net profit, and order count.
- Separate Maxim and Grab summaries, plus current wallet balances.

**Wallet & Reconciliation**
- Separate balances for Maxim, Grab, and cash on hand.
- Starting balances kept as history, never overwritten.
- Reconciliation against the real platform balance, with differences recorded as adjustments.
- Manual top-ups and withdrawals, plus full transaction history.

**Reports**
- Daily, weekly, monthly, and custom date-range reports with period navigation.
- Net profit bar chart, platform comparison, and per-day breakdown.

**Backup & Restore**
- Export all data to a single JSON file and share it (Drive, WhatsApp, email).
- Restore from file with a preview and confirmation step.

## Engineering Highlights

| Concern | Approach |
|---|---|
| **Money accuracy** | All amounts are stored and calculated as integer Rupiah, never floating point. Chart values are converted only at draw time. |
| **Single source of truth** | A wallet balance is the sum of its transactions. No separately stored balance can drift out of sync. |
| **No double counting** | Each order or expense generates linked wallet transactions. Editing regenerates them; deleting removes them, all inside one database transaction. |
| **Pure business rules** | Calculation and wallet-posting rules are plain Dart functions, tested without a database or UI. |
| **Consistent numbers** | The dashboard and reports share one calculation path, so they cannot disagree. Tests verify that per-day profits sum to the period total. |
| **Safe restore** | Import validates the file first, then replaces data in a single transaction. A failed restore leaves existing data untouched, and a test covers this. |
| **Database-level safety** | Foreign keys are enforced and monetary columns carry non-negative `CHECK` constraints. |
| **Configurable platform rules** | Whether cash-order commission is deducted from the platform wallet is a per-platform setting, since platforms differ. |
| **Isolated platform code** | File, share, and picker plugins live in one file, so package API changes don't spread through the app. |

## Wallet Accounting Rules

| Event | Wallet effect |
|---|---|
| **Cash order** | Cash on hand `+ (fare + tip)`. Commission and tax are deducted from the platform wallet (or from cash, if configured). Bonus goes to the platform wallet. |
| **Non-cash order** (QRIS, other) | Platform wallet `+ (fare − commission − tax + tip)`. Bonus goes to the platform wallet. |
| **Expense** | Cash on hand `−` amount. |
| **Top-up / withdrawal** | Platform wallet `±` amount. |
| **Starting balance / reconciliation** | A new history row is stored, and the difference is posted as an adjustment. |

```text
Net order income = Gross fare − Commission − Tax + Bonus + Tip
Net profit       = Σ Net order income − Σ Expenses
```

Customer payments for food or other merchant purchases are never treated as driver income. Wallet balances are never treated as profit.

## Tech Stack

| Technology | Purpose |
|---|---|
| Flutter / Dart | UI framework and language |
| Material 3 | Design system |
| Riverpod | State management |
| GoRouter | Navigation (`StatefulShellRoute` bottom tabs) |
| Drift + SQLite | Local, typed, transactional database |
| FL Chart | Charts |
| Intl | Rupiah and date formatting (Indonesian locale) |
| share_plus, file_picker, path_provider | Backup sharing and file access |

## Architecture

Feature-first structure with a separate data layer. UI talks to repositories through Riverpod providers, and business rules stay free of Flutter and database code.

```text
lib/
├── app/            # App shell, router, theme
├── core/           # Constants, utilities (finance calculator, formatters), shared widgets
├── data/
│   ├── database/   # Drift tables and database
│   ├── models/     # Inputs, validation, wallet rules, report models
│   ├── repositories/
│   └── backup/     # JSON export / import
├── features/       # dashboard, orders, expenses, wallet, reports, settings
└── shared/         # Shared providers

test/               # core, data, and feature tests
```

## Getting Started

**Prerequisites:** Flutter SDK (stable), Android SDK, and Android Studio or VS Code.

```bash
git clone https://github.com/andika-tech/DriverCash.git
cd DriverCash
flutter pub get
flutter run
```

Build a release APK:

```bash
flutter build apk --release
# build/app/outputs/flutter-apk/app-release.apk
```

## Testing

```bash
flutter analyze
flutter test
```

The suite covers financial calculations, wallet posting rules, repositories (including transactional behavior), report range logic, backup and restore (including failure rollback), input formatting and validation, and key screens.

## Roadmap

### Completed

- [x] Project setup, navigation, and Material 3 theme
- [x] Local database (Drift + SQLite)
- [x] Order management
- [x] Expense management
- [x] Dashboard and financial calculations
- [x] Wallet tracking and reconciliation
- [x] Daily, weekly, monthly, and custom reports with charts
- [x] Backup and restore (JSON)
- [x] On-device testing and UI refinement
- [x] Release APK distribution

### Planned

- [ ] Configurable automatic commission rules
- [ ] Screenshot-assisted order entry (on-device OCR, user-confirmed)
- [ ] CSV / PDF report export
- [ ] Optional cloud backup
- [ ] Daily income targets and fuel-efficiency tracking
## Known Limitations

- Android only. The UI is in Indonesian.
- Commission and cash-handling rules differ per platform. DriverCash makes them configurable and provides reconciliation to verify them against real platform balances.
- Data is stored locally on the device. Regular backups are recommended.

## Privacy

No account, no backend, no analytics. All financial data stays on the device unless you export it.

## Author

**Skydika AI**
GitHub: [@skydika-ai](https://github.com/skydika-ai)

---

<sub>DriverCash is an independent project, not affiliated with Maxim or Grab.</sub>