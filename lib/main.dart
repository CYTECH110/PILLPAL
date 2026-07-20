import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'services/notification_service.dart';
import 'services/alarm_service.dart';
import 'services/database_helper.dart';
import 'screens/home_screen.dart';
import 'screens/confirmation_screen.dart';

final navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Kept only so its permission prompts (notifications, exact alarms)
  // still appear on first launch. It no longer schedules any reminders.
  await NotificationService.instance.init();

  AlarmService.instance.init(
    onAlarmConfirmed: (id) => _openConfirmationForId(id),
  );

  final initialId = await AlarmService.instance.getInitialAlarmPayload();

  runApp(MediRemindApp(initialMedicationId: initialId));
}

Future<void> _openConfirmationForId(int id) async {
  final med = await DatabaseHelper.instance.getMedicationById(id);
  if (med == null) return;

  navigatorKey.currentState?.push(
    MaterialPageRoute(builder: (_) => ConfirmationScreen(medication: med)),
  );
}

class MediRemindApp extends StatefulWidget {
  final int? initialMedicationId;
  const MediRemindApp({super.key, this.initialMedicationId});

  @override
  State<MediRemindApp> createState() => _MediRemindAppState();
}

class _MediRemindAppState extends State<MediRemindApp> {
  @override
  void initState() {
    super.initState();
    if (widget.initialMedicationId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _openConfirmationForId(widget.initialMedicationId!);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'MediRemind',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        textTheme: const TextTheme(bodyMedium: TextStyle(fontSize: 18)),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(64, 56),
            textStyle: const TextStyle(fontSize: 18),
          ),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}