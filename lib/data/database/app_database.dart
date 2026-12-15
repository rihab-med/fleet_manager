import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class Vehicles extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get plate => text().unique()();
  TextColumn get brand => text()();
  TextColumn get model => text()();
  IntColumn get year => integer()();
  IntColumn get mileage => integer().withDefault(const Constant(0))();
  TextColumn get status => text().withDefault(const Constant('disponible'))();
  IntColumn get driverId => integer().nullable().references(Drivers, #id)();
}

class Drivers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get phone => text().nullable()();
  TextColumn get licenseNumber => text().nullable()();
  DateTimeColumn get licenseExpiry => dateTime().nullable()();
}

class Maintenances extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get vehicleId =>
      integer().references(Vehicles, #id, onDelete: KeyAction.cascade)();
  TextColumn get type => text()();
  DateTimeColumn get date => dateTime()();
  RealColumn get cost => real().withDefault(const Constant(0))();
  IntColumn get mileageAtService => integer().nullable()();
  DateTimeColumn get nextDueDate => dateTime().nullable()();
  TextColumn get notes => text().nullable()();
}

class VehicleDocuments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get vehicleId =>
      integer().references(Vehicles, #id, onDelete: KeyAction.cascade)();
  TextColumn get type => text()();
  DateTimeColumn get expiryDate => dateTime()();
}

@DriftDatabase(tables: [Vehicles, Drivers, Maintenances, VehicleDocuments, FuelLogs])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'fleet_db'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
class FuelLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get vehicleId =>
      integer().references(Vehicles, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get date => dateTime()();
  RealColumn get liters => real()();
  RealColumn get cost => real()();
  IntColumn get mileage => integer().nullable()();
}