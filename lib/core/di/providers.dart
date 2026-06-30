import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vehicle_maintenance_tracker/core/database/app_database.dart';
import 'package:vehicle_maintenance_tracker/core/notifications/notification_service.dart';
import 'package:vehicle_maintenance_tracker/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:vehicle_maintenance_tracker/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:vehicle_maintenance_tracker/features/vehicles/data/repositories/vehicle_repository_impl.dart';
import 'package:vehicle_maintenance_tracker/features/vehicles/domain/repositories/vehicle_repository.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Override sharedPreferencesProvider in main().'),
);

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => throw UnimplementedError('Override notificationServiceProvider in main().'),
);

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

final vehicleRepositoryProvider = Provider<VehicleRepository>((ref) {
  return VehicleRepositoryImpl(ref.watch(appDatabaseProvider));
});

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  return DashboardRepositoryImpl(ref.watch(appDatabaseProvider));
});
