import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:vehicle_maintenance_tracker/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:vehicle_maintenance_tracker/features/dashboard/presentation/viewmodels/dashboard_view_model.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryState = ref.watch(dashboardViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vehicle Maintenance Tracker'),
      ),
      body: summaryState.when(
        data: (summary) => _DashboardView(summary: summary),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Failed to load dashboard. ${error.toString()}',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView({required this.summary});

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(symbol: '\$');
    final dateFormatter = DateFormat.yMMMd();

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth > 840
            ? 4
            : constraints.maxWidth > 560
                ? 2
                : 1;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GridView.count(
                crossAxisCount: columns,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.8,
                children: [
                  _MetricCard(
                    title: 'Total Vehicles',
                    value: summary.totalVehicles.toString(),
                    icon: Icons.directions_car_filled_outlined,
                  ),
                  _MetricCard(
                    title: 'Upcoming Reminders',
                    value: summary.upcomingReminders.toString(),
                    icon: Icons.notifications_active_outlined,
                  ),
                  _MetricCard(
                    title: 'Recent Expenses',
                    value: currency.format(summary.recentExpenseTotal),
                    icon: Icons.payments_outlined,
                  ),
                  _MetricCard(
                    title: 'Next Service Due',
                    value: summary.nextServiceDue == null
                        ? 'Not scheduled'
                        : dateFormatter.format(summary.nextServiceDue!),
                    icon: Icons.build_circle_outlined,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Recent Expense Activity',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              if (summary.recentExpenses.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No expenses recorded yet.'),
                  ),
                )
              else
                Card(
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: summary.recentExpenses.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final item = summary.recentExpenses[index];
                      return ListTile(
                        leading: const Icon(Icons.receipt_long_outlined),
                        title: Text(item.category),
                        subtitle: Text(dateFormatter.format(item.expenseDate)),
                        trailing: Text(currency.format(item.amount)),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CircleAvatar(
              backgroundColor: color.primaryContainer,
              child: Icon(icon, color: color.onPrimaryContainer),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
