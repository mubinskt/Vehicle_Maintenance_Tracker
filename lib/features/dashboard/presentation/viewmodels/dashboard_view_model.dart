import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vehicle_maintenance_tracker/core/di/providers.dart';
import 'package:vehicle_maintenance_tracker/features/dashboard/domain/entities/dashboard_summary.dart';

final dashboardViewModelProvider =
    FutureProvider.autoDispose<DashboardSummary>(
  (ref) async {
    final repository = ref.watch(dashboardRepositoryProvider);
    return repository.getSummary();
  },
);
