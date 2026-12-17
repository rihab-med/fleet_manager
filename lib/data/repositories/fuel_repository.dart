import 'package:drift/drift.dart';
import '../database/app_database.dart';

class FuelRepository {
  final AppDatabase db;
  FuelRepository(this.db);

  Stream<List<FuelLog>> watchForVehicle(int vehicleId) {
    return (db.select(db.fuelLogs)
          ..where((t) => t.vehicleId.equals(vehicleId))
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .watch();
  }
    Stream<List<FuelLog>> watchAll() => db.select(db.fuelLogs).watch();

  Future<int> add({
    required int vehicleId,
    required DateTime date,
    required double liters,
    required double cost,
    int? mileage,
  }) {
    return db.into(db.fuelLogs).insert(
          FuelLogsCompanion.insert(
            vehicleId: vehicleId,
            date: date,
            liters: liters,
            cost: cost,
            mileage: Value(mileage),
          ),
        );
  }

  Future<int> delete(int id) =>
      (db.delete(db.fuelLogs)..where((t) => t.id.equals(id))).go();
}