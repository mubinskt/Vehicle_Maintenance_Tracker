import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:vehicle_maintenance_tracker/features/vehicles/domain/entities/vehicle.dart';
import 'package:vehicle_maintenance_tracker/features/vehicles/presentation/screens/add_edit_vehicle_screen.dart';
import 'package:vehicle_maintenance_tracker/features/vehicles/presentation/screens/add_expense_screen.dart';
import 'package:vehicle_maintenance_tracker/features/vehicles/presentation/screens/add_reminder_screen.dart';
import 'package:vehicle_maintenance_tracker/features/vehicles/presentation/screens/add_service_record_screen.dart';
import 'package:vehicle_maintenance_tracker/core/database/app_database.dart';
import 'package:vehicle_maintenance_tracker/features/vehicles/presentation/viewmodels/vehicle_view_model.dart';
import 'package:vehicle_maintenance_tracker/features/vehicles/presentation/viewmodels/expense_reminder_view_model.dart';

class VehicleDetailScreen extends ConsumerWidget {
  const VehicleDetailScreen({
    super.key,
    required this.vehicle,
  });

  final VehicleEntity vehicle;

  void _editVehicle(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AddEditVehicleScreen(vehicle: vehicle),
      ),
    );
  }

  Future<void> _deleteVehicle(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Vehicle'),
        content: Text(
          'Are you sure you want to delete ${vehicle.nickname}? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      try {
        await ref.read(deleteVehicleProvider(vehicle.id!).future);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Vehicle deleted successfully')),
          );
          context.pop();
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${e.toString()}')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dateFormatter = DateFormat.yMMMMd();

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Vehicle Details'),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => _editVehicle(context),
              tooltip: 'Edit vehicle',
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _deleteVehicle(context, ref),
              tooltip: 'Delete vehicle',
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Info', icon: Icon(Icons.info)),
              Tab(text: 'Expenses', icon: Icon(Icons.receipt)),
              Tab(text: 'Service', icon: Icon(Icons.build)),
              Tab(text: 'Reminders', icon: Icon(Icons.notifications)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Info Tab
            _VehicleInfoTab(vehicle: vehicle, dateFormatter: dateFormatter),
            // Expenses Tab
            _ExpensesTab(vehicleId: vehicle.id!, dateFormatter: dateFormatter),
            // Service Tab
            _ServiceTab(vehicleId: vehicle.id!, dateFormatter: dateFormatter),
            // Reminders Tab
            _RemindersTab(vehicleId: vehicle.id!, dateFormatter: dateFormatter),
          ],
        ),
      ),
    );
  }
}

class _VehicleInfoTab extends StatelessWidget {
  const _VehicleInfoTab({
    required this.vehicle,
    required this.dateFormatter,
  });

  final VehicleEntity vehicle;
  final DateFormat dateFormatter;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _DetailRow(label: 'Nickname', value: vehicle.nickname),
                  const Divider(),
                  _DetailRow(label: 'Manufacturer', value: vehicle.manufacturer),
                  const Divider(),
                  _DetailRow(label: 'Model', value: vehicle.model),
                  const Divider(),
                  _DetailRow(label: 'Registration Number', value: vehicle.registrationNumber),
                  const Divider(),
                  _DetailRow(
                    label: 'Purchase Date',
                    value: dateFormatter.format(vehicle.purchaseDate),
                  ),
                  const Divider(),
                  _DetailRow(
                    label: 'Odometer Reading',
                    value: '${vehicle.odometerReading} km',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpensesTab extends ConsumerWidget {
  const _ExpensesTab({
    required this.vehicleId,
    required this.dateFormatter,
  });

  final int vehicleId;
  final DateFormat dateFormatter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expensesState = ref.watch(expensesProvider(vehicleId));

    return expensesState.when(
      data: (expenses) {
        final total = expenses.fold<double>(0, (sum, e) => sum + e.amount);

        if (expenses.isEmpty) {
          return _EmptyStateWidget(
            icon: Icons.receipt_long_outlined,
            title: 'No Expenses',
            message: 'Add your first expense to track spending',
            onAddPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => AddExpenseScreen(vehicleId: vehicleId),
              ),
            ),
          );
        }

        return Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.blue[50],
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total Expenses', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(
                    NumberFormat.currency(symbol: '\$').format(total),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(8),
                itemCount: expenses.length,
                itemBuilder: (context, index) {
                  final expense = expenses[index];
                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.receipt_long_outlined),
                      title: Text(expense.category),
                      subtitle: Text(dateFormatter.format(expense.expenseDate)),
                      trailing: Text(
                        NumberFormat.currency(symbol: '\$').format(expense.amount),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => AddExpenseScreen(vehicleId: vehicleId),
                    ),
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Expense'),
                ),
              ),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }
}

class _ServiceTab extends ConsumerWidget {
  const _ServiceTab({
    required this.vehicleId,
    required this.dateFormatter,
  });

  final int vehicleId;
  final DateFormat dateFormatter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recordsState = ref.watch(serviceRecordsProvider(vehicleId));

    return recordsState.when(
      data: (records) {
        if (records.isEmpty) {
          return _EmptyStateWidget(
            icon: Icons.build_circle_outlined,
            title: 'No Service Records',
            message: 'Log your first service to track maintenance',
            onAddPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => AddServiceRecordScreen(vehicleId: vehicleId),
              ),
            ),
          );
        }

        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(8),
                itemCount: records.length,
                itemBuilder: (context, index) {
                  final record = records[index];
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                record.serviceType,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              Text(
                                dateFormatter.format(record.serviceDate),
                                style: const TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Odometer: ${record.odometer} km'),
                              Text(
                                'Cost: \$${record.cost.toStringAsFixed(2)}',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          if (record.notes != null && record.notes!.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text('Notes: ${record.notes}', style: const TextStyle(fontSize: 12)),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => AddServiceRecordScreen(vehicleId: vehicleId),
                    ),
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Service Record'),
                ),
              ),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }
}

class _RemindersTab extends ConsumerWidget {
  const _RemindersTab({
    required this.vehicleId,
    required this.dateFormatter,
  });

  final int vehicleId;
  final DateFormat dateFormatter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final remindersState = ref.watch(remindersProvider(vehicleId));

    return remindersState.when(
      data: (reminders) {
        if (reminders.isEmpty) {
          return _EmptyStateWidget(
            icon: Icons.notifications_active_outlined,
            title: 'No Reminders',
            message: 'Add a reminder for upcoming maintenance',
            onAddPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => AddReminderScreen(vehicleId: vehicleId),
              ),
            ),
          );
        }

        final upcomingReminders = reminders.where((r) => !r.isCompleted).toList();
        final completedReminders = reminders.where((r) => r.isCompleted).toList();

        return ListView(
          padding: const EdgeInsets.all(8),
          children: [
            if (upcomingReminders.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  'Upcoming (${upcomingReminders.length})',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
              ...upcomingReminders.map((reminder) => _ReminderCard(
                reminder: reminder,
                dateFormatter: dateFormatter,
                vehicleId: vehicleId,
              )),
            ],
            if (completedReminders.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
                child: Text(
                  'Completed (${completedReminders.length})',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.grey),
                ),
              ),
              ...completedReminders.map((reminder) => _ReminderCard(
                reminder: reminder,
                dateFormatter: dateFormatter,
                vehicleId: vehicleId,
              )),
            ],
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => AddReminderScreen(vehicleId: vehicleId),
                    ),
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Reminder'),
                ),
              ),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
    );
  }
}

class _ReminderCard extends ConsumerWidget {
  const _ReminderCard({
    required this.reminder,
    required this.dateFormatter,
    required this.vehicleId,
  });

  final Reminder reminder;
  final DateFormat dateFormatter;
  final int vehicleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: ListTile(
        leading: Checkbox(
          value: reminder.isCompleted,
          onChanged: (value) async {
            if (value != null) {
              await ref.read(updateReminderProvider((reminder, value)).future);
            }
          },
        ),
        title: Text(
          reminder.title,
          style: TextStyle(
            decoration: reminder.isCompleted ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(reminder.type),
            Text(dateFormatter.format(reminder.dueDate)),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: () async {
            await ref.read(deleteReminderProvider(reminder.id).future);
          },
        ),
      ),
    );
  }
}

class _EmptyStateWidget extends StatelessWidget {
  const _EmptyStateWidget({
    required this.icon,
    required this.title,
    required this.message,
    required this.onAddPressed,
  });

  final IconData icon;
  final String title;
  final String message;
  final VoidCallback onAddPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: onAddPressed,
            icon: const Icon(Icons.add),
            label: const Text('Add Now'),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }
}
