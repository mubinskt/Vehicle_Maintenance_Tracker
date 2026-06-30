import 'package:vehicle_maintenance_tracker/core/database/app_database.dart';
import 'package:vehicle_maintenance_tracker/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:vehicle_maintenance_tracker/features/dashboard/domain/repositories/dashboard_repository.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl(this._database);

  final AppDatabase _database;

  @override
  Future<DashboardSummary> getSummary() async {
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1);
    final next30Days = now.add(const Duration(days: 30));

    final totalVehicles = await _database.getTotalVehiclesCount();
    final upcomingReminders =
        await _database.getUpcomingReminderCount(until: next30Days);
    final recentExpenseTotal =
        await _database.getRecentExpenseTotal(from: monthStart);
    final nextServiceDue = await _database.getNextServiceDueDate();
    final recentExpensesRows = await _database.getRecentExpenses(limit: 5);
    final recentServiceRows = await _database.getRecentServiceRecords(limit: 5);

    final recentExpenses = recentExpensesRows
        .map(
          (item) => DashboardExpenseItem(
            category: item.category,
            amount: item.amount,
            expenseDate: item.expenseDate,
          ),
        )
        .toList();

    final recentServices = recentServiceRows
        .map(
          (item) => DashboardServiceItem(
            serviceType: item.serviceType,
            cost: item.cost,
            serviceDate: item.serviceDate,
            odometer: item.odometer,
          ),
        )
        .toList();

    return DashboardSummary(
      totalVehicles: totalVehicles,
      upcomingReminders: upcomingReminders,
      recentExpenseTotal: recentExpenseTotal,
      nextServiceDue: nextServiceDue,
      recentExpenses: recentExpenses,
      recentServices: recentServices,
    );
  }
}
