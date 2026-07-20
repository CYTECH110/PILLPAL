import 'package:flutter/material.dart';
import '../models/medication.dart';
import '../services/database_helper.dart';
import '../services/alarm_service.dart';
import 'add_medication_screen.dart';
import 'confirmation_screen.dart';
import 'caregiver_screen.dart';
import 'history_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Medication> _medications = [];

  @override
  void initState() {
    super.initState();
    _loadMedications();
  }

  Future<void> _loadMedications() async {
    final meds = await DatabaseHelper.instance.getAllMedications();
    setState(() => _medications = meds);
  }

  Future<void> _deleteMedication(Medication med) async {
    await DatabaseHelper.instance.deleteMedication(med.id!);
    await AlarmService.instance.cancelAlarm(med.id!);
    _loadMedications();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Medications', style: TextStyle(fontSize: 24)),
        actions: [
          IconButton(
            iconSize: 30,
            icon: const Icon(Icons.history),
            tooltip: "Today's history",
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HistoryScreen()),
            ),
          ),
          IconButton(
            iconSize: 30,
            icon: const Icon(Icons.people),
            tooltip: 'Caregiver view',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CaregiverScreen()),
            ),
          ),
        ],
      ),
      body: _medications.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24.0),
                child: Text(
                  'No medications yet.\nTap the + button to add your first reminder.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 20),
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _medications.length,
              itemBuilder: (context, index) {
                final med = _medications[index];
                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    title: Text(
                      med.name,
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      '${med.dosage}  •  ${med.timeLabel}',
                      style: const TextStyle(fontSize: 18),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          iconSize: 28,
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    AddMedicationScreen(editingMedication: med),
                              ),
                            );
                            _loadMedications();
                          },
                        ),
                        IconButton(
                          iconSize: 28,
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => _deleteMedication(med),
                        ),
                      ],
                    ),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ConfirmationScreen(medication: med),
                        ),
                      );
                      _loadMedications();
                    },
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add, size: 28),
        label: const Text('Add Medication', style: TextStyle(fontSize: 18)),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddMedicationScreen()),
          );
          _loadMedications();
        },
      ),
    );
  }
}