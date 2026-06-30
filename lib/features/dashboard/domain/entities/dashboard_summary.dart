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

class DashboardSummary {
  const DashboardSummary({
    required this.totalVehicles,
    required this.upcomingReminders,
    required this.recentExpenseTotal,
    required this.nextServiceDue,
    required this.recentExpenses,
  });

  final int totalVehicles;
  final int upcomingReminders;
  final double recentExpenseTotal;
  final DateTime? nextServiceDue;
  final List<DashboardExpenseItem> recentExpenses;
}
