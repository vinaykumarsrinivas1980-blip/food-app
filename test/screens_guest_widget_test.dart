// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health/screens/activity_screen.dart';
import 'package:health/screens/dashboard_shell.dart';
import 'package:health/screens/home_screen.dart';
import 'package:health/screens/stats_screen.dart';
import 'package:health/screens/wellness_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('HomeScreen renders guest dashboard header and cards', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: HomeScreen(showBottomNav: false)),
    );
    await tester.pump();

    expect(find.text('ESP32 Wrist Band'), findsOneWidget);
    expect(find.text('Open Band Control Center'), findsOneWidget);
  });

  testWidgets('ActivityScreen renders guest activity and workout sections', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: ActivityScreen(showBottomNav: false)),
    );
    await tester.pump();

    expect(find.text('Activity & Workout'), findsOneWidget);
  });

  testWidgets('StatsScreen renders guest stats and progress view', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: StatsScreen(showBottomNav: false)),
    );
    await tester.pump();

    expect(find.text('Stats & Progress'), findsOneWidget);
  });

  testWidgets('WellnessScreen renders hydration and analytics sections', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: WellnessScreen(showBottomNav: false)),
    );
    await tester.pump();

    expect(find.text('Wellness & Hydration'), findsOneWidget);
  });

  testWidgets('DashboardShell switches tabs cleanly', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: DashboardShell()));
    await tester.pump();

    expect(find.text('Ask ARTI AI'), findsOneWidget);

    await tester.tap(find.text('Activity'));
    await tester.pump();
    expect(find.text('Activity & Workout'), findsOneWidget);

    await tester.tap(find.text('Weight'));
    await tester.pump();
    expect(find.text('Stats & Progress'), findsOneWidget);

    await tester.tap(find.text('Wellness'));
    await tester.pump();
    expect(find.text('Wellness & Hydration'), findsOneWidget);
  });
}
