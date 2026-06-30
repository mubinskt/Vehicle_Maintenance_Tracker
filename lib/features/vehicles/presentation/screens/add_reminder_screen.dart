import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:vehicle_maintenance_tracker/core/database/app_database.dart';
import 'package:vehicle_maintenance_tracker/features/vehicles/presentation/viewmodels/expense_reminder_view_model.dart';

class AddReminderScreen extends ConsumerStatefulWidget {
  const AddReminderScreen({super.key, required this.vehicleId});

  final int vehicleId;

  @override
  ConsumerState<AddReminderScreen> createState() => _AddReminderScreenState();
}

class _AddReminderScreenState extends ConsumerState<AddReminderScreen> {
  late TextEditingController _titleController;
  late TextEditingController _typeController;
  late DateTime _selectedDate;
  bool _isRepeating = false;
  bool _isLoading = false;

  final List<String> _reminderTypes = [
    'Service Due',
    'Inspection',
    'Registration Renewal',
    'Insurance Renewal',
    'MOT Test',
    'Maintenance Task',
    'Other',
  ];

  late TextEditingController _repeatIntervalController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _typeController = TextEditingController(text: 'Maintenance Task');
    _repeatIntervalController = TextEditingController(text: '30');
    _selectedDate = DateTime.now().add(const Duration(days: 30));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _typeController.dispose();
    _repeatIntervalController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _saveReminder() async {
    if (_titleController.text.isEmpty) {
      _showError('Please enter a reminder title');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final reminder = RemindersCompanion(
        vehicleId: drift.Value(widget.vehicleId),
        title: drift.Value(_titleController.text),
        type: drift.Value(_typeController.text),
        dueDate: drift.Value(_selectedDate),
        isRepeating: drift.Value(_isRepeating),
        repeatIntervalDays: _isRepeating ? drift.Value(int.tryParse(_repeatIntervalController.text) ?? 30) : const drift.Value(null),
        isCompleted: const drift.Value(false),
      );

      await ref.read(addReminderProvider(reminder).future);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reminder added successfully!')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        _showError('Error: ${e.toString()}');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateFormatter = DateFormat.yMMMMd();

    return Scaffold(
      appBar: AppBar(title: const Text('Add Reminder')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Reminder Details',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Reminder Title',
                hintText: 'e.g., Check tire pressure',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.title),
              ),
              enabled: !_isLoading,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _typeController.text,
              onChanged: _isLoading ? null : (value) {
                if (value != null) {
                  _typeController.text = value;
                  setState(() {});
                }
              },
              items: _reminderTypes.map((type) {
                return DropdownMenuItem(value: type, child: Text(type));
              }).toList(),
              decoration: const InputDecoration(
                labelText: 'Reminder Type',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.category),
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: _isLoading ? null : () => _selectDate(context),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Due Date: ${dateFormatter.format(_selectedDate)}',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Repeat Reminder?', style: TextStyle(fontWeight: FontWeight.bold)),
                        Switch(
                          value: _isRepeating,
                          onChanged: _isLoading ? null : (value) => setState(() => _isRepeating = value),
                        ),
                      ],
                    ),
                    if (_isRepeating) ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: _repeatIntervalController,
                        decoration: const InputDecoration(
                          labelText: 'Repeat every (days)',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        enabled: !_isLoading,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveReminder,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Add Reminder'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
