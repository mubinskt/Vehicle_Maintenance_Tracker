import 'package:drift/drift.dart';
import 'package:vehicle_maintenance_tracker/core/database/app_database.dart';
import 'package:vehicle_maintenance_tracker/features/vehicles/domain/entities/vehicle.dart';

class VehicleModel extends VehicleEntity {
  const VehicleModel({
    super.id,
    required super.nickname,
    required super.manufacturer,
    required super.model,
    required super.registrationNumber,
    required super.purchaseDate,
    required super.odometerReading,
  });

  factory VehicleModel.fromDrift(Vehicle vehicle) {
    return VehicleModel(
      id: vehicle.id,
      nickname: vehicle.nickname,
      manufacturer: vehicle.manufacturer,
      model: vehicle.model,
      registrationNumber: vehicle.registrationNumber,
      purchaseDate: vehicle.purchaseDate,
      odometerReading: vehicle.odometerReading,
    );
  }

  VehiclesCompanion toCompanion() {
    return VehiclesCompanion(
      id: id == null ? const Value.absent() : Value(id!),
      nickname: Value(nickname),
      manufacturer: Value(manufacturer),
      model: Value(model),
      registrationNumber: Value(registrationNumber),
      purchaseDate: Value(purchaseDate),
      odometerReading: Value(odometerReading),
    );
  }
}
