import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:vehicle_maintenance_tracker/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:vehicle_maintenance_tracker/features/dashboard/presentation/viewmodels/dashboard_view_model.dart';
import 'package:vehicle_maintenance_tracker/features/vehicles/presentation/screens/vehicle_list_screen.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _selectedIndex == 0 ? const _DashboardView() : const VehicleListScreen(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.directions_car),
            label: 'Vehicles',
          ),
        ],
      ),
    );
  }
}

class _DashboardView extends ConsumerWidget {
  const _DashboardView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryState = ref.watch(dashboardViewModelProvider);

    return summaryState.when(
      data: (summary) => _DashboardContent(summary: summary),
      loading: () => const Scaffold(
        appBar: DashboardAppBar(),
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        appBar: const DashboardAppBar(),
        body: Center(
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

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({required this.summary});

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(symbol: '\$');
    final dateFormatter = DateFormat.yMMMd();

    return Scaffold(
      appBar: const DashboardAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Metrics Grid
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.6,
              children: [
                _MetricCard(
                  title: 'Total Vehicles',
                  value: summary.totalVehicles.toString(),
                  icon: Icons.directions_car_filled_outlined,
                  onTap: () {},
                ),
                _MetricCard(
                  title: 'Upcoming Reminders',
                  value: summary.upcomingReminders.toString(),
                  icon: Icons.notifications_active_outlined,
                  onTap: () {},
                ),
                _MetricCard(
                  title: 'Total Expenses',
                  value: currency.format(summary.recentExpenseTotal),
                  icon: Icons.payments_outlined,
                  onTap: () {},
                ),
                _MetricCard(
                  title: 'Next Service',
                  value: summary.nextServiceDue == null
                      ? 'Not scheduled'
                      : dateFormatter.format(summary.nextServiceDue!),
                  icon: Icons.build_circle_outlined,
                  onTap: () {},
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Recent Activity Section
            Text(
              'Recent Activity',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            // Services Section
            if (summary.recentServices.isNotEmpty) ...[
              Text(
                'Recent Services',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Card(
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: summary.recentServices.take(3).length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = summary.recentServices[index];
                    return ListTile(
                      leading: const Icon(Icons.build, color: Colors.blue),
                      title: Text(item.serviceType),
                      subtitle: Text(dateFormatter.format(item.serviceDate)),
                      trailing: Text(
                        '\$${item.cost.toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],
            // Expenses Section
            if (summary.recentExpenses.isNotEmpty) ...[
              Text(
                'Recent Expenses',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Card(
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: summary.recentExpenses.take(3).length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = summary.recentExpenses[index];
                    return ListTile(
                      leading: const Icon(Icons.receipt_long_outlined, color: Colors.orange),
                      title: Text(item.category),
                      subtitle: Text(dateFormatter.format(item.expenseDate)),
                      trailing: Text(
                        currency.format(item.amount),
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
                      ),
                    );
                  },
                ),
              ),
            ] else
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No expenses or services recorded yet.'),
                ),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class DashboardAppBar extends StatelessWidget implements PreferredSizeWidget {
  const DashboardAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const Text('Vehicle Maintenance Tracker'),
      elevation: 0,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
    this.onTap,
  });

  final String title;
  final String value;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: color.primaryContainer,
                child: Icon(icon, size: 24, color: color.onPrimaryContainer),
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: Theme.of(context).textTheme.bodyLarge,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
