// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health/main.dart';
import 'package:health/screens/forgot_password_screen.dart';
import 'package:health/screens/health_band_screen.dart';
import 'package:health/screens/signup_screen.dart';
import 'package:health/screens/welcome_screen.dart';
import 'package:health/widgets/calz_mascot_widget.dart';
import 'package:health/widgets/gamified_badges_card.dart';
import 'package:health/widgets/health_band_card.dart';
import 'package:health/widgets/roboflow_meal_analyzer_widget.dart';
import 'package:health/widgets/water_tracker_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('WelcomeScreen renders guest and sign-in actions', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp(home: WelcomeScreen()));

    expect(find.text('Welcome Back!'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
    expect(find.text('Explore as Guest'), findsOneWidget);
  });

  testWidgets('SignUpScreen validates mismatched and short passwords', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp(home: SignUpScreen()));

    await tester.enterText(find.byType(TextFormField).at(1), 'bad-email');
    await tester.enterText(find.byType(TextFormField).at(2), '123');
    await tester.enterText(find.byType(TextFormField).at(3), '456');

    final signUpBtn = find.widgetWithText(ElevatedButton, 'Sign up');
    await tester.ensureVisible(signUpBtn);
    await tester.tap(signUpBtn);
    await tester.pump();

    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(find.text('Use at least 6 characters.'), findsOneWidget);
    expect(find.text('Passwords do not match.'), findsOneWidget);
  });

  testWidgets('ForgotPasswordScreen validates empty email', (tester) async {
    await tester.pumpWidget(const MyApp(home: ForgotPasswordScreen()));

    await tester.tap(find.widgetWithText(ElevatedButton, 'Send reset link'));
    await tester.pump();

    expect(find.text('Enter your email.'), findsOneWidget);
  });

  testWidgets('HealthBandScreen toggles Demo Simulator cleanly', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp(home: HealthBandScreen()));

    expect(find.text('ESP32 Health Band'), findsOneWidget);
    await tester.tap(find.text('Demo Sim'));
    await tester.pump();

    expect(find.text('Stop Sim'), findsOneWidget);

    await tester.tap(find.text('Stop Sim'));
    await tester.pump();
    expect(find.text('Demo Sim'), findsOneWidget);
  });

  testWidgets('Dashboard cards render without runtime exceptions', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                WaterTrackerCard(),
                GamifiedBadgesCard(),
                CalzMascotWidget(size: 80),
                HealthBandQuickCard(),
                RoboflowMealAnalyzerWidget(),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.textContaining('Water & Hydration Tracker'), findsOneWidget);
    expect(find.textContaining('Health Explorer'), findsOneWidget);
    expect(find.text('ESP32 Wrist Band'), findsOneWidget);
    expect(find.text('Scan Meal Image'), findsOneWidget);
  });
}
