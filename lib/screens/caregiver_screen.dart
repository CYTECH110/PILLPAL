import 'package:flutter/material.dart';
import '../services/caregiver_service.dart';

class CaregiverScreen extends StatelessWidget {
  const CaregiverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Caregiver View', style: TextStyle(fontSize: 22))),
      body: StreamBuilder(
        stream: CaregiverService.instance.watchPatientEvents('demo-patient'),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24.0),
                child: Text(
                  'Could not load caregiver data.\nCheck your Firebase setup.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18),
                ),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(
              child: Text('No dose events yet.', style: TextStyle(fontSize: 18)),
            );
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final status = data['status'] as String;
              final isMissed = status == 'missed';

              return ListTile(
                leading: Icon(
                  isMissed ? Icons.warning_amber_rounded : Icons.check_circle,
                  color: isMissed ? Colors.red : Colors.green,
                  size: 32,
                ),
                title: Text(data['medicationName'] ?? '',
                    style: const TextStyle(fontSize: 18)),
                subtitle: Text(data['scheduledFor'] ?? ''),
                trailing: Text(
                  isMissed ? 'MISSED' : 'Taken',
                  style: TextStyle(
                    color: isMissed ? Colors.red : Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}