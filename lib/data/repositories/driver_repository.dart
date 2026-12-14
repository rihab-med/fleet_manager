import 'package:drift/drift.dart';
import '../database/app_database.dart';

class DriverRepository {
  final AppDatabase db;
  DriverRepository(this.db);

  Stream<List<Driver>> watchAll() => db.select(db.drivers).watch();

  Future<int> add({required String name, String? phone, String? licenseNumber}) {
    return db.into(db.drivers).insert(
          DriversCompanion.insert(
            name: name,
            phone: Value(phone),
            licenseNumber: Value(licenseNumber),
          ),
        );
  }

  Future<bool> update(Driver d) => db.update(db.drivers).replace(d);

  Future<int> delete(int id) =>
      (db.delete(db.drivers)..where((t) => t.id.equals(id))).go();
}