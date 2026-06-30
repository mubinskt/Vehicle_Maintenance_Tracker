import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vehicle_maintenance_tracker/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:vehicle_maintenance_tracker/features/vehicles/presentation/screens/vehicle_list_screen.dart';

final appRouterProvider = Provider<GoRouter>(
  (ref) => GoRouter(
    initialLocation: '/dashboard',
    routes: [
      GoRoute(
        path: '/dashboard',
        name: 'dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/vehicles',
        name: 'vehicles',
        builder: (context, state) => const VehicleListScreen(),
      ),
    ],
  ),
);
