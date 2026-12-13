import 'package:drift/drift.dart';
import '../database/app_database.dart';

class VehicleRepository {
  final AppDatabase db;
  VehicleRepository(this.db);

  Stream<List<Vehicle>> watchAll() => db.select(db.vehicles).watch();

  Future<int> add({
    required String plate,
    required String brand,
    required String model,
    required int year,
    required int mileage,
     int? driverId,
  }) {
    return db.into(db.vehicles).insert(
          VehiclesCompanion.insert(
            plate: plate,
            brand: brand,
            model: model,
            year: year,
            mileage: Value(mileage),
            driverId: Value(driverId),
          ),
        );
  }

  Future<int> delete(int id) =>
      (db.delete(db.vehicles)..where((t) => t.id.equals(id))).go();
        Future<bool> update(Vehicle v) => db.update(db.vehicles).replace(v);
}