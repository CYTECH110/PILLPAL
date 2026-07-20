import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/medication.dart';
import '../services/database_helper.dart';
import '../services/alarm_service.dart';
class AddMedicationScreen extends StatefulWidget {
  final Medication? editingMedication;

  const AddMedicationScreen({super.key, this.editingMedication});

  @override
  State<AddMedicationScreen> createState() => _AddMedicationScreenState();
}

class _AddMedicationScreenState extends State<AddMedicationScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _dosageController;
  late final TextEditingController _notesController;
  late TimeOfDay _selectedTime;

  bool get _isEditing => widget.editingMedication != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.editingMedication;

    _nameController = TextEditingController(text: existing?.name ?? '');
    _dosageController = TextEditingController(text: existing?.dosage ?? '');
    _notesController = TextEditingController(text: existing?.notes ?? '');
    _selectedTime = existing != null
        ? TimeOfDay(hour: existing.hour, minute: existing.minute)
        : TimeOfDay.now();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.2)),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    if (_isEditing) {
      final updatedMed = Medication(
        id: widget.editingMedication!.id,
        name: _nameController.text.trim(),
        dosage: _dosageController.text.trim(),
        hour: _selectedTime.hour,
        minute: _selectedTime.minute,
        notes: _notesController.text.trim(),
      );
      await DatabaseHelper.instance.updateMedication(updatedMed);
      await AlarmService.instance.scheduleAlarm(updatedMed);
    } else {
      final med = Medication(
        name: _nameController.text.trim(),
        dosage: _dosageController.text.trim(),
        hour: _selectedTime.hour,
        minute: _selectedTime.minute,
        notes: _notesController.text.trim(),
      );
      final id = await DatabaseHelper.instance.insertMedication(med);
      final savedMed = Medication(
        id: id,
        name: med.name,
        dosage: med.dosage,
        hour: med.hour,
        minute: med.minute,
        notes: med.notes,
      );
      // ignore: avoid_print
      print('>>> ABOUT TO SCHEDULE: ${savedMed.name} at ${savedMed.hour}:${savedMed.minute}');
      await AlarmService.instance.scheduleAlarm(savedMed);
      // ignore: avoid_print
      print('>>> SCHEDULE CALL COMPLETED SUCCESSFULLY');
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Edit Medication' : 'Add Medication',
          style: const TextStyle(fontSize: 22),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                style: const TextStyle(fontSize: 20),
                decoration: const InputDecoration(
                  labelText: 'Medication name',
                  labelStyle: TextStyle(fontSize: 18),
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter a name' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _dosageController,
                style: const TextStyle(fontSize: 20),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                ],
                decoration: const InputDecoration(
                  labelText: 'Dosage (numbers only, e.g. 1 or 0.5)',
                  labelStyle: TextStyle(fontSize: 18),
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Enter a dosage';
                  if (double.tryParse(v.trim()) == null) {
                    return 'Numbers only';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                style: const TextStyle(fontSize: 20),
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  labelStyle: TextStyle(fontSize: 18),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              ListTile(
                tileColor: Colors.grey[200],
                title: const Text('Reminder time', style: TextStyle(fontSize: 18)),
                subtitle: Text(
                  _selectedTime.format(context),
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                trailing: const Icon(Icons.access_time, size: 28),
                onTap: _pickTime,
              ),
              const SizedBox(height: 32),
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: _save,
                  child: Text(
                    _isEditing ? 'Save Changes' : 'Save Reminder',
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}