import 'package:vehicle_maintenance_tracker/core/database/app_database.dart';
import 'package:vehicle_maintenance_tracker/features/vehicles/data/models/vehicle_model.dart';
import 'package:vehicle_maintenance_tracker/features/vehicles/domain/entities/vehicle.dart';
import 'package:vehicle_maintenance_tracker/features/vehicles/domain/repositories/vehicle_repository.dart';

class VehicleRepositoryImpl implements VehicleRepository {
  VehicleRepositoryImpl(this._database);

  final AppDatabase _database;

  @override
  Stream<List<VehicleEntity>> watchVehicles() {
    return _database.watchVehicles().map(
          (rows) => rows.map(VehicleModel.fromDrift).toList(),
        );
  }

  @override
  Future<List<VehicleEntity>> searchVehicles(String query) async {
    final rows = await _database.searchVehicles(query);
    return rows.map(VehicleModel.fromDrift).toList();
  }

  @override
  Future<void> addVehicle(VehicleEntity vehicle) async {
    final model = VehicleModel(
      nickname: vehicle.nickname,
      manufacturer: vehicle.manufacturer,
      model: vehicle.model,
      registrationNumber: vehicle.registrationNumber,
      purchaseDate: vehicle.purchaseDate,
      odometerReading: vehicle.odometerReading,
    );

    await _database.createVehicle(model.toCompanion());
  }

  @override
  Future<void> updateVehicle(VehicleEntity vehicle) async {
    if (vehicle.id == null) {
      throw ArgumentError('Vehicle id is required for update.');
    }

    final model = VehicleModel(
      id: vehicle.id,
      nickname: vehicle.nickname,
      manufacturer: vehicle.manufacturer,
      model: vehicle.model,
      registrationNumber: vehicle.registrationNumber,
      purchaseDate: vehicle.purchaseDate,
      odometerReading: vehicle.odometerReading,
    );

    await _database.updateVehicleById(vehicle.id!, model.toCompanion());
  }

  @override
  Future<void> deleteVehicle(int id) async {
    await _database.deleteVehicleById(id);
  }
}
