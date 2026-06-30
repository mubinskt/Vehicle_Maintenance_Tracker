import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:vehicle_maintenance_tracker/core/database/app_database.dart';
import 'package:vehicle_maintenance_tracker/features/vehicles/presentation/viewmodels/expense_reminder_view_model.dart';

class AddServiceRecordScreen extends ConsumerStatefulWidget {
  const AddServiceRecordScreen({super.key, required this.vehicleId});

  final int vehicleId;

  @override
  ConsumerState<AddServiceRecordScreen> createState() => _AddServiceRecordScreenState();
}

class _AddServiceRecordScreenState extends ConsumerState<AddServiceRecordScreen> {
  late TextEditingController _serviceTypeController;
  late TextEditingController _costController;
  late TextEditingController _notesController;
  late TextEditingController _odometerController;
  late DateTime _selectedDate;
  bool _isLoading = false;

  final List<String> _serviceTypes = [
    'Oil Change',
    'Tire Rotation',
    'Air Filter Replacement',
    'Brake Inspection',
    'Battery Check',
    'Fluid Top-up',
    'General Inspection',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _serviceTypeController = TextEditingController(text: 'General Inspection');
    _costController = TextEditingController();
    _notesController = TextEditingController();
    _odometerController = TextEditingController();
    _selectedDate = DateTime.now();
  }

  @override
  void dispose() {
    _serviceTypeController.dispose();
    _costController.dispose();
    _notesController.dispose();
    _odometerController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _saveServiceRecord() async {
    if (_odometerController.text.isEmpty) {
      _showError('Please enter odometer reading');
      return;
    }

    try {
      int.parse(_odometerController.text);
    } catch (e) {
      _showError('Odometer reading must be a number');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final cost = _costController.text.isNotEmpty ? double.parse(_costController.text) : 0.0;

      final record = ServiceRecordsCompanion(
        vehicleId: drift.Value(widget.vehicleId),
        serviceType: drift.Value(_serviceTypeController.text),
        serviceDate: drift.Value(_selectedDate),
        cost: drift.Value(cost),
        odometer: drift.Value(int.parse(_odometerController.text)),
        notes: drift.Value(_notesController.text.isNotEmpty ? _notesController.text : null),
      );

      await ref.read(addServiceRecordProvider(record).future);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Service record added successfully!')),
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
      appBar: AppBar(title: const Text('Add Service Record')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Service Details',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _serviceTypeController.text,
              onChanged: _isLoading ? null : (value) {
                if (value != null) {
                  _serviceTypeController.text = value;
                  setState(() {});
                }
              },
              items: _serviceTypes.map((type) {
                return DropdownMenuItem(value: type, child: Text(type));
              }).toList(),
              decoration: const InputDecoration(
                labelText: 'Service Type',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.build),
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
                        'Date: ${dateFormatter.format(_selectedDate)}',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _odometerController,
              decoration: const InputDecoration(
                labelText: 'Odometer Reading (km)',
                hintText: '0',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.speed),
              ),
              keyboardType: TextInputType.number,
              enabled: !_isLoading,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _costController,
              decoration: const InputDecoration(
                labelText: 'Cost (Optional)',
                hintText: '0.00',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.attach_money),
              ),
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              enabled: !_isLoading,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes (Optional)',
                hintText: 'Add any notes...',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.note),
              ),
              maxLines: 3,
              enabled: !_isLoading,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveServiceRecord,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Add Service Record'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
