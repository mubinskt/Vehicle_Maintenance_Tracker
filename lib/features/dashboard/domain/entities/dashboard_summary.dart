class DashboardExpenseItem {
  const DashboardExpenseItem({
    required this.category,
    required this.amount,
    required this.expenseDate,
  });

  final String category;
  final double amount;
  final DateTime expenseDate;
}

class DashboardServiceItem {
  const DashboardServiceItem({
    required this.serviceType,
    required this.cost,
    required this.serviceDate,
    required this.odometer,
  });

  final String serviceType;
  final double cost;
  final DateTime serviceDate;
  final int odometer;
}

class DashboardSummary {
  const DashboardSummary({
    required this.totalVehicles,
    required this.upcomingReminders,
    required this.recentExpenseTotal,
    required this.nextServiceDue,
    required this.recentExpenses,
    required this.recentServices,
  });

  final int totalVehicles;
  final int upcomingReminders;
  final double recentExpenseTotal;
  final DateTime? nextServiceDue;
  final List<DashboardExpenseItem> recentExpenses;
  final List<DashboardServiceItem> recentServices;
}
