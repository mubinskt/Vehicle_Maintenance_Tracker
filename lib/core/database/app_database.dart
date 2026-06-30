import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

class Vehicles extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nickname => text()();
  TextColumn get manufacturer => text()();
  TextColumn get model => text()();
  TextColumn get registrationNumber => text().unique()();
  DateTimeColumn get purchaseDate => dateTime()();
  IntColumn get odometerReading => integer()();
}

class ServiceRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get vehicleId =>
      integer().customConstraint('NOT NULL REFERENCES vehicles(id)')();
  DateTimeColumn get serviceDate => dateTime()();
  TextColumn get serviceType => text()();
  RealColumn get cost => real()();
  TextColumn get notes => text().nullable()();
  IntColumn get odometer => integer()();
}

class Expenses extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get vehicleId =>
      integer().customConstraint('NOT NULL REFERENCES vehicles(id)')();
  TextColumn get category => text()();
  RealColumn get amount => real()();
  DateTimeColumn get expenseDate => dateTime()();
  TextColumn get notes => text().nullable()();
}

class Reminders extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get vehicleId =>
      integer().nullable().customConstraint('NULL REFERENCES vehicles(id)')();
  TextColumn get title => text()();
  TextColumn get type => text()();
  DateTimeColumn get dueDate => dateTime()();
  BoolColumn get isRepeating => boolean().withDefault(const Constant(false))();
  IntColumn get repeatIntervalDays => integer().nullable()();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
}

@DriftDatabase(tables: [Vehicles, ServiceRecords, Expenses, Reminders])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  Stream<List<Vehicle>> watchVehicles() => select(vehicles).watch();

  Future<List<Vehicle>> getVehicles() => select(vehicles).get();

  Future<int> createVehicle(VehiclesCompanion vehicle) => into(vehicles).insert(vehicle);

  Future<bool> updateVehicleById(int id, VehiclesCompanion vehicle) {
    return update(vehicles).replace(vehicle.copyWith(id: Value(id)));
  }

  Future<int> deleteVehicleById(int id) {
    return (delete(vehicles)..where((tbl) => tbl.id.equals(id))).go();
  }

  Future<List<Vehicle>> searchVehicles(String query) {
    final normalized = '%${query.trim()}%';
    return (select(vehicles)
          ..where(
            (tbl) =>
                tbl.nickname.like(normalized) |
                tbl.manufacturer.like(normalized) |
                tbl.model.like(normalized) |
                tbl.registrationNumber.like(normalized),
          )
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.nickname)]))
        .get();
  }

  Future<int> getTotalVehiclesCount() async {
    final result = await customSelect('SELECT COUNT(*) AS count FROM vehicles').getSingle();
    return result.read<int>('count');
  }

  Future<int> getUpcomingReminderCount({required DateTime until}) async {
    final result = await customSelect(
      'SELECT COUNT(*) AS count FROM reminders WHERE is_completed = 0 AND due_date <= ?',
      variables: [Variable<DateTime>(until)],
    ).getSingle();
    return result.read<int>('count');
  }

  Future<double> getRecentExpenseTotal({required DateTime from}) async {
    final result = await customSelect(
      'SELECT COALESCE(SUM(amount), 0) AS total FROM expenses WHERE expense_date >= ?',
      variables: [Variable<DateTime>(from)],
    ).getSingle();
    return result.read<double>('total');
  }

  Future<DateTime?> getNextServiceDueDate() async {
    final result = await customSelect(
      '''
      SELECT MIN(due_date) AS next_due
      FROM reminders
      WHERE is_completed = 0
        AND type = ?
        AND due_date >= ?
      ''',
      variables: [
        Variable<String>('Service Due'),
        Variable<DateTime>(DateTime.now()),
      ],
    ).getSingle();
    return result.readNullable<DateTime>('next_due');
  }

  Future<List<Expense>> getRecentExpenses({int limit = 5}) {
    return (select(expenses)
          ..orderBy([(tbl) => OrderingTerm.desc(tbl.expenseDate)])
          ..limit(limit))
        .get();
  }

  Future<List<ServiceRecord>> getRecentServiceRecords({int limit = 5}) {
    return (select(serviceRecords)
          ..orderBy([(tbl) => OrderingTerm.desc(tbl.serviceDate)])
          ..limit(limit))
        .get();
  }
}

QueryExecutor _openConnection() {
  return driftDatabase(
    name: 'vehicle_maintenance_tracker.sqlite',
    native: DriftNativeOptions(
      databaseDirectory: () async {
        final Directory documents = await getApplicationDocumentsDirectory();
        return p.join(documents.path, 'databases');
      },
    ),
  );
}
