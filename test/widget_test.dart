// Basic smoke test: confirms the app launches without crashing and
// shows the home screen title.

import 'package:flutter_test/flutter_test.dart';

import 'package:medicine_re/main.dart';

void main() {
  testWidgets('App launches and shows home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const MediRemindApp());

    // Verify the home screen title appears.
    expect(find.text('My Medications'), findsOneWidget);
  });
}