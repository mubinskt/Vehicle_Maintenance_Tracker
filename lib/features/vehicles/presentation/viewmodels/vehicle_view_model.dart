import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vehicle_maintenance_tracker/core/di/providers.dart';
import 'package:vehicle_maintenance_tracker/features/vehicles/domain/entities/vehicle.dart';

final vehiclesListProvider = StreamProvider.autoDispose<List<VehicleEntity>>((ref) {
  final repository = ref.watch(vehicleRepositoryProvider);
  return repository.watchVehicles();
});

final addVehicleProvider = FutureProvider.family<void, VehicleEntity>((ref, vehicle) async {
  final repository = ref.watch(vehicleRepositoryProvider);
  await repository.addVehicle(vehicle);
  // Invalidate the list to trigger a refresh
  ref.invalidate(vehiclesListProvider);
});

final updateVehicleProvider = FutureProvider.family<void, VehicleEntity>((ref, vehicle) async {
  final repository = ref.watch(vehicleRepositoryProvider);
  await repository.updateVehicle(vehicle);
  // Invalidate the list to trigger a refresh
  ref.invalidate(vehiclesListProvider);
});

final deleteVehicleProvider = FutureProvider.family<void, int>((ref, vehicleId) async {
  final repository = ref.watch(vehicleRepositoryProvider);
  await repository.deleteVehicle(vehicleId);
  // Invalidate the list to trigger a refresh
  ref.invalidate(vehiclesListProvider);
});
