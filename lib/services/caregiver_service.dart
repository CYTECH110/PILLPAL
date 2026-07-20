import 'package:cloud_firestore/cloud_firestore.dart';

class CaregiverService {
  CaregiverService._privateConstructor();
  static final CaregiverService instance =
      CaregiverService._privateConstructor();

  final _collection = FirebaseFirestore.instance.collection('dose_events');

  Future<void> reportDoseEvent({
    required String patientId,
    required String medicationName,
    required DateTime scheduledFor,
    required String status,
  }) async {
    try {
      await _collection.add({
        'patientId': patientId,
        'medicationName': medicationName,
        'scheduledFor': scheduledFor.toIso8601String(),
        'status': status,
        'reportedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      // ignore: avoid_print
      print('CaregiverService: could not sync dose event ($e)');
    }
  }

  Stream<QuerySnapshot> watchPatientEvents(String patientId) {
    return _collection
        .where('patientId', isEqualTo: patientId)
        .orderBy('reportedAt', descending: true)
        .limit(50)
        .snapshots();
  }
}