import 'package:drift/drift.dart' as drift;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vehicle_maintenance_tracker/core/database/app_database.dart';
import 'package:vehicle_maintenance_tracker/core/di/providers.dart';

// Expense Providers
final expensesProvider = StreamProvider.autoDispose.family<List<Expense>, int?>((ref, vehicleId) {
  final database = ref.watch(appDatabaseProvider);
  
  if (vehicleId == null) {
    return database.select(database.expenses).watch();
  }
  
  return (database.select(database.expenses)..where((e) => e.vehicleId.equals(vehicleId))).watch();
});

final addExpenseProvider = FutureProvider.family<void, ExpensesCompanion>((ref, expense) async {
  final database = ref.watch(appDatabaseProvider);
  await database.into(database.expenses).insert(expense);
  ref.invalidate(expensesProvider);
});

final deleteExpenseProvider = FutureProvider.family<void, int>((ref, expenseId) async {
  final database = ref.watch(appDatabaseProvider);
  await (database.delete(database.expenses)..where((e) => e.id.equals(expenseId))).go();
  ref.invalidate(expensesProvider);
});

// Service Record Providers
final serviceRecordsProvider = StreamProvider.autoDispose.family<List<ServiceRecord>, int?>((ref, vehicleId) {
  final database = ref.watch(appDatabaseProvider);
  
  if (vehicleId == null) {
    return database.select(database.serviceRecords).watch();
  }
  
  return (database.select(database.serviceRecords)..where((s) => s.vehicleId.equals(vehicleId))).watch();
});

final addServiceRecordProvider = FutureProvider.family<void, ServiceRecordsCompanion>((ref, record) async {
  final database = ref.watch(appDatabaseProvider);
  await database.into(database.serviceRecords).insert(record);
  ref.invalidate(serviceRecordsProvider);
});

final deleteServiceRecordProvider = FutureProvider.family<void, int>((ref, recordId) async {
  final database = ref.watch(appDatabaseProvider);
  await (database.delete(database.serviceRecords)..where((s) => s.id.equals(recordId))).go();
  ref.invalidate(serviceRecordsProvider);
});

// Reminder Providers
final remindersProvider = StreamProvider.autoDispose.family<List<Reminder>, int?>((ref, vehicleId) {
  final database = ref.watch(appDatabaseProvider);
  
  if (vehicleId == null) {
    return database.select(database.reminders).watch();
  }
  
  return (database.select(database.reminders)..where((r) => r.vehicleId.equals(vehicleId))).watch();
});

final upcomingRemindersProvider = StreamProvider.autoDispose<List<Reminder>>((ref) {
  final database = ref.watch(appDatabaseProvider);
  final now = DateTime.now();
  final nextDays = now.add(const Duration(days: 30));
  
  return (database.select(database.reminders)
    ..where((r) => r.isCompleted.equals(false) & r.dueDate.isSmallerOrEqual(drift.Variable(nextDays)))
    ..orderBy([(tbl) => drift.OrderingTerm.asc(tbl.dueDate)])).watch();
});

final addReminderProvider = FutureProvider.family<void, RemindersCompanion>((ref, reminder) async {
  final database = ref.watch(appDatabaseProvider);
  await database.into(database.reminders).insert(reminder);
  ref.invalidate(remindersProvider);
  ref.invalidate(upcomingRemindersProvider);
});

final updateReminderProvider = FutureProvider.family<void, (Reminder, bool)>((ref, params) async {
  final (reminder, isCompleted) = params;
  final database = ref.watch(appDatabaseProvider);
  
  await database.update(database.reminders).replace(
    reminder.copyWith(isCompleted: isCompleted),
  );
  
  ref.invalidate(remindersProvider);
  ref.invalidate(upcomingRemindersProvider);
});

final deleteReminderProvider = FutureProvider.family<void, int>((ref, reminderId) async {
  final database = ref.watch(appDatabaseProvider);
  await (database.delete(database.reminders)..where((r) => r.id.equals(reminderId))).go();
  ref.invalidate(remindersProvider);
  ref.invalidate(upcomingRemindersProvider);
});
