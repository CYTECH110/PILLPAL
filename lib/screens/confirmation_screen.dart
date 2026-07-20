import 'package:flutter/material.dart';
import '../models/medication.dart';
import '../services/database_helper.dart';
import '../services/caregiver_service.dart';

class ConfirmationScreen extends StatefulWidget {
  final Medication medication;
  const ConfirmationScreen({super.key, required this.medication});

  @override
  State<ConfirmationScreen> createState() => _ConfirmationScreenState();
}

class _ConfirmationScreenState extends State<ConfirmationScreen> {
  bool _submitted = false;

  Future<void> _respond(String status) async {
    final now = DateTime.now();

    final log = DoseLog(
      medicationId: widget.medication.id!,
      medicationName: widget.medication.name,
      scheduledFor: now,
      status: status,
    );
    await DatabaseHelper.instance.insertDoseLog(log);

    CaregiverService.instance.reportDoseEvent(
      patientId: 'demo-patient',
      medicationName: widget.medication.name,
      scheduledFor: now,
      status: status,
    );

    if (!mounted) return;
    setState(() => _submitted = true);
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final med = widget.medication;

    if (_submitted) {
      return const Scaffold(
        body: Center(
          child: Icon(Icons.check_circle, color: Colors.green, size: 100),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Confirm', style: TextStyle(fontSize: 22))),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(med.name,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(med.dosage, style: const TextStyle(fontSize: 22, color: Colors.grey)),
            if (med.notes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(med.notes,
                  style: const TextStyle(fontSize: 18, fontStyle: FontStyle.italic)),
            ],
            const SizedBox(height: 48),
            const Text('Did you take this medication?',
                style: TextStyle(fontSize: 22), textAlign: TextAlign.center),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 80,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green, foregroundColor: Colors.white),
                icon: const Icon(Icons.check, size: 32),
                label: const Text('Yes, I took it', style: TextStyle(fontSize: 24)),
                onPressed: () => _respond('taken'),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 80,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red[400], foregroundColor: Colors.white),
                icon: const Icon(Icons.close, size: 32),
                label: const Text('Not yet', style: TextStyle(fontSize: 24)),
                onPressed: () => _respond('missed'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}