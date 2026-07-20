import 'package:flutter/services.dart';
import '../models/medication.dart';

class AlarmService {
  AlarmService._privateConstructor();
  static final AlarmService instance = AlarmService._privateConstructor();

  static const MethodChannel _channel =
      MethodChannel('com.example.medicine_re/alarm');

  void Function(int medicationId)? onAlarmConfirmed;

  void init({required void Function(int medicationId) onAlarmConfirmed}) {
    this.onAlarmConfirmed = onAlarmConfirmed;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'openConfirmation') {
        final id = call.arguments as int;
        this.onAlarmConfirmed?.call(id);
      }
    });
  }

  Future<int?> getInitialAlarmPayload() async {
    return await _channel.invokeMethod<int?>('getInitialAlarmPayload');
  }

  Future<void> scheduleAlarm(Medication med) async {
    if (med.id == null) return;
    await _channel.invokeMethod('scheduleAlarm', {
      'id': med.id,
      'hour': med.hour,
      'minute': med.minute,
      'name': med.name,
      'dosage': med.dosage,
    });
  }

  Future<void> cancelAlarm(int id) async {
    await _channel.invokeMethod('cancelAlarm', {'id': id});
  }
}