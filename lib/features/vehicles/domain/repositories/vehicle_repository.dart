import 'package:vehicle_maintenance_tracker/features/vehicles/domain/entities/vehicle.dart';

abstract class VehicleRepository {
  Stream<List<VehicleEntity>> watchVehicles();

  Future<List<VehicleEntity>> searchVehicles(String query);

  Future<void> addVehicle(VehicleEntity vehicle);

  Future<void> updateVehicle(VehicleEntity vehicle);

  Future<void> deleteVehicle(int id);
}
