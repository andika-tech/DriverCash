// ignore_for_file: recursive_getters
import 'package:drift/drift.dart';

import '../models/enums.dart';

// CATATAN: semua kolom uang bertipe integer (Rupiah utuh), bukan desimal.

@DataClassName('PlatformRow')
class Platforms extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class WorkingSessions extends Table {
  TextColumn get id => text()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime().nullable()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class Orders extends Table {
  TextColumn get id => text()();
  TextColumn get platformId => text().references(Platforms, #id)();
  TextColumn get sessionId =>
      text().nullable().references(WorkingSessions, #id)();
  DateTimeColumn get orderedAt => dateTime()();

  /// Ongkos / pendapatan jasa kotor (BUKAN uang makanan dari pelanggan).
  IntColumn get grossFare =>
      integer().check(grossFare.isBiggerOrEqualValue(0))();
  IntColumn get commission => integer()
      .withDefault(const Constant(0))
      .check(commission.isBiggerOrEqualValue(0))();
  IntColumn get tax => integer()
      .withDefault(const Constant(0))
      .check(tax.isBiggerOrEqualValue(0))();
  IntColumn get bonus => integer()
      .withDefault(const Constant(0))
      .check(bonus.isBiggerOrEqualValue(0))();
  IntColumn get tip => integer()
      .withDefault(const Constant(0))
      .check(tip.isBiggerOrEqualValue(0))();
  TextColumn get paymentMethod => textEnum<PaymentMethod>()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class Expenses extends Table {
  TextColumn get id => text()();
  IntColumn get amount => integer().check(amount.isBiggerOrEqualValue(0))();
  TextColumn get category => textEnum<ExpenseCategory>()();
  DateTimeColumn get spentAt => dateTime()();
  TextColumn get platformId =>
      text().nullable().references(Platforms, #id)();
  TextColumn get description => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Riwayat saldo. Setiap pencatatan = baris BARU (tidak pernah menimpa).
class BalanceSnapshots extends Table {
  TextColumn get id => text()();
  TextColumn get walletType => textEnum<WalletType>()();
  TextColumn get platformId =>
      text().nullable().references(Platforms, #id)();
  IntColumn get amount => integer()();
  TextColumn get kind => textEnum<SnapshotKind>()();
  TextColumn get sessionId =>
      text().nullable().references(WorkingSessions, #id)();
  DateTimeColumn get recordedAt => dateTime()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Mutasi per kantong uang. amount bertanda: positif = masuk, negatif = keluar.
class WalletTransactions extends Table {
  TextColumn get id => text()();
  TextColumn get walletType => textEnum<WalletType>()();
  TextColumn get platformId =>
      text().nullable().references(Platforms, #id)();
  TextColumn get type => textEnum<WalletTxType>()();
  IntColumn get amount => integer()();
  DateTimeColumn get occurredAt => dateTime()();

  /// Tautan ke sumber kejadian, agar satu kejadian tidak dihitung dua kali.
  TextColumn get relatedOrderId =>
      text().nullable().references(Orders, #id)();
  TextColumn get relatedExpenseId =>
      text().nullable().references(Expenses, #id)();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {key};
}