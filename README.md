# DriverCash

### Personal Finance Tracker for Ride-Hailing Drivers

DriverCash is an Android application built with **Flutter** to help ride-hailing drivers record, organize, and monitor their daily income and expenses across multiple platforms, including Maxim and Grab.

The application focuses on practical financial tracking, wallet balance monitoring, and accurate income calculations — helping drivers understand how much they actually earn.

> **Project Status:** Active Development

## Overview

Managing income from multiple ride-hailing platforms can be confusing. Drivers need to track order fares, platform commissions, taxes, cash payments, digital payments, and daily expenses.

DriverCash aims to simplify this process through a single application with a structured financial tracking system.

## Features

### Income & Order Management
- Record individual orders from Maxim and Grab.
- Track gross fares, commissions, taxes, bonuses, and tips.
- Record payment methods such as cash and QRIS.
- View and manage recorded orders.

### Expense Management
- Record daily expenses.
- Categorize expenses, including:
  - Fuel
  - Parking
  - Food
  - Motorcycle maintenance
  - Other expenses
- Edit and delete expense records.

### Financial Dashboard
- View daily income summaries.
- Monitor net profit and expense totals.
- View financial summaries by platform.
- Monitor current wallet balances.

### Wallet Management
- Track Maxim and Grab platform balances separately.
- Record starting balances.
- Reconcile calculated balances with actual platform balances.
- Record manual top-ups and withdrawals.
- View wallet transaction history.

### Financial Calculation Rules
DriverCash uses dedicated financial calculation logic to avoid common bookkeeping mistakes:

- Money values are stored as integers (Rupiah), not floating-point numbers.
- Platform balances are tracked separately from physical cash.
- Wallet balances are not treated as net profit.
- Order income and related wallet transactions are linked to avoid duplicate calculations.
- Editing or deleting an order updates its associated wallet transactions.

## Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform UI framework |
| Dart | Application programming language |
| Material 3 | UI design system |
| Riverpod | State management |
| GoRouter | Application navigation |
| Drift | Reactive SQLite database |
| SQLite | Local data storage |
| Intl | Currency and date formatting |
| FL Chart | Charting library |

## Project Architecture

The project follows a feature-based structure to keep the code organized, maintainable, and easier to extend.

```text
lib/
├── app/
│   ├── app.dart
│   ├── router.dart
│   ├── main_shell.dart
│   └── theme.dart
│
├── core/
│   ├── constants/
│   ├── utils/
│   └── widgets/
│
├── data/
│   ├── database/
│   ├── models/
│   └── repositories/
│
├── features/
│   ├── dashboard/
│   ├── orders/
│   ├── expenses/
│   ├── wallet/
│   ├── reports/
│   └── settings/
│
└── shared/
    └── providers/

test/
├── core/
├── data/
└── features/
```

## Getting Started

### Prerequisites

Make sure you have installed:

- Flutter SDK
- Dart SDK
- Android SDK
- Android Studio or Visual Studio Code

### Installation

1. Clone the repository:

```bash
git clone https://github.com/skydika-ai/DriverCash.git
```

2. Navigate to the project directory:

```bash
cd DriverCash
```

3. Install dependencies:

```bash
flutter pub get
```

4. Run the application:

```bash
flutter run
```

## Build Android APK

To generate a release APK:

```bash
flutter build apk --release
```

The generated APK will be available at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Testing & Code Quality

Run static analysis:

```bash
flutter analyze
```

Run automated tests:

```bash
flutter test
```

## Development Roadmap

- [x] Flutter project initialization and navigation.
- [x] Local database architecture using Drift and SQLite.
- [x] Order recording and management.
- [x] Expense recording and management.
- [x] Financial calculation logic.
- [x] Platform wallet tracking and reconciliation.
- [ ] Daily, weekly, and monthly financial reports.
- [ ] Data backup and restore.
- [ ] Android device testing and refinement.
- [ ] Release APK distribution.

## Design Principles

DriverCash is developed with the following principles:

- **Accuracy:** Financial calculations should be consistent and reliable.
- **Simplicity:** The interface should be easy to understand and use.
- **Maintainability:** Feature-based architecture keeps the code organized.
- **Privacy:** Financial records are designed for local storage without requiring a mandatory account.
- **Scalability:** The architecture allows additional features and improvements.

## Author

**Skydika AI**

GitHub: https://github.com/skydika-ai

---

*DriverCash is an independent software development project built with Flutter as part of a personal development portfolio.*