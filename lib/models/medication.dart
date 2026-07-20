class Medication {
  final int? id;
  final String name;
  final String dosage;
  final int hour;
  final int minute;
  final String notes;

  Medication({
    this.id,
    required this.name,
    required this.dosage,
    required this.hour,
    required this.minute,
    this.notes = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'dosage': dosage,
      'hour': hour,
      'minute': minute,
      'notes': notes,
    };
  }

  factory Medication.fromMap(Map<String, dynamic> map) {
    return Medication(
      id: map['id'] as int?,
      name: map['name'] as String,
      dosage: map['dosage'] as String,
      hour: map['hour'] as int,
      minute: map['minute'] as int,
      notes: map['notes'] as String? ?? '',
    );
  }

  String get timeLabel {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}

class DoseLog {
  final int? id;
  final int medicationId;
  final String medicationName;
  final DateTime scheduledFor;
  String status;

  DoseLog({
    this.id,
    required this.medicationId,
    required this.medicationName,
    required this.scheduledFor,
    this.status = 'pending',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'medicationId': medicationId,
      'medicationName': medicationName,
      'scheduledFor': scheduledFor.toIso8601String(),
      'status': status,
    };
  }

  factory DoseLog.fromMap(Map<String, dynamic> map) {
    return DoseLog(
      id: map['id'] as int?,
      medicationId: map['medicationId'] as int,
      medicationName: map['medicationName'] as String,
      scheduledFor: DateTime.parse(map['scheduledFor'] as String),
      status: map['status'] as String,
    );
  }
}