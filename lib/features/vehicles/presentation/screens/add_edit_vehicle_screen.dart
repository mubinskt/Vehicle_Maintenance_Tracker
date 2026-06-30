import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:vehicle_maintenance_tracker/features/vehicles/domain/entities/vehicle.dart';
import 'package:vehicle_maintenance_tracker/features/vehicles/presentation/viewmodels/vehicle_view_model.dart';

class AddEditVehicleScreen extends ConsumerStatefulWidget {
  const AddEditVehicleScreen({
    super.key,
    this.vehicle,
  });

  final VehicleEntity? vehicle;

  @override
  ConsumerState<AddEditVehicleScreen> createState() => _AddEditVehicleScreenState();
}

class _AddEditVehicleScreenState extends ConsumerState<AddEditVehicleScreen> {
  late TextEditingController _nicknameController;
  late TextEditingController _manufacturerController;
  late TextEditingController _modelController;
  late TextEditingController _registrationController;
  late TextEditingController _odometerController;
  late DateTime _selectedPurchaseDate;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final vehicle = widget.vehicle;
    _nicknameController = TextEditingController(text: vehicle?.nickname ?? '');
    _manufacturerController = TextEditingController(text: vehicle?.manufacturer ?? '');
    _modelController = TextEditingController(text: vehicle?.model ?? '');
    _registrationController = TextEditingController(text: vehicle?.registrationNumber ?? '');
    _odometerController = TextEditingController(text: vehicle?.odometerReading.toString() ?? '');
    _selectedPurchaseDate = vehicle?.purchaseDate ?? DateTime.now();
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    _manufacturerController.dispose();
    _modelController.dispose();
    _registrationController.dispose();
    _odometerController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedPurchaseDate,
      firstDate: DateTime(1990),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _selectedPurchaseDate = picked);
    }
  }

  Future<void> _saveVehicle() async {
    if (!_validateInputs()) return;

    setState(() => _isLoading = true);

    try {
      final newVehicle = VehicleEntity(
        id: widget.vehicle?.id,
        nickname: _nicknameController.text.trim(),
        manufacturer: _manufacturerController.text.trim(),
        model: _modelController.text.trim(),
        registrationNumber: _registrationController.text.trim(),
        purchaseDate: _selectedPurchaseDate,
        odometerReading: int.parse(_odometerController.text.trim()),
      );

      if (widget.vehicle == null) {
        await ref.read(addVehicleProvider(newVehicle).future);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vehicle added successfully!')),
        );
      } else {
        await ref.read(updateVehicleProvider(newVehicle).future);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vehicle updated successfully!')),
        );
      }

      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  bool _validateInputs() {
    if (_nicknameController.text.isEmpty) {
      _showError('Please enter a nickname');
      return false;
    }
    if (_manufacturerController.text.isEmpty) {
      _showError('Please enter manufacturer');
      return false;
    }
    if (_modelController.text.isEmpty) {
      _showError('Please enter model');
      return false;
    }
    if (_registrationController.text.isEmpty) {
      _showError('Please enter registration number');
      return false;
    }
    if (_odometerController.text.isEmpty) {
      _showError('Please enter odometer reading');
      return false;
    }
    try {
      int.parse(_odometerController.text.trim());
    } catch (e) {
      _showError('Odometer reading must be a number');
      return false;
    }
    return true;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.vehicle != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Vehicle' : 'Add Vehicle'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nicknameController,
              decoration: const InputDecoration(
                labelText: 'Nickname',
                hintText: 'e.g., My Car, Family SUV',
                border: OutlineInputBorder(),
              ),
              enabled: !_isLoading,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _manufacturerController,
              decoration: const InputDecoration(
                labelText: 'Manufacturer',
                hintText: 'e.g., Toyota, Honda',
                border: OutlineInputBorder(),
              ),
              enabled: !_isLoading,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _modelController,
              decoration: const InputDecoration(
                labelText: 'Model',
                hintText: 'e.g., Camry, Civic',
                border: OutlineInputBorder(),
              ),
              enabled: !_isLoading,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _registrationController,
              decoration: const InputDecoration(
                labelText: 'Registration Number',
                hintText: 'e.g., ABC123',
                border: OutlineInputBorder(),
              ),
              enabled: !_isLoading,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isLoading ? null : () => _selectDate(context),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Column(
                        children: [
                          const Text('Purchase Date'),
                          const SizedBox(height: 8),
                          Text(
                            '${_selectedPurchaseDate.year}-${_selectedPurchaseDate.month.toString().padLeft(2, '0')}-${_selectedPurchaseDate.day.toString().padLeft(2, '0')}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _odometerController,
              decoration: const InputDecoration(
                labelText: 'Odometer Reading (km)',
                hintText: '0',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              enabled: !_isLoading,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveVehicle,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(isEditing ? 'Update Vehicle' : 'Add Vehicle'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
