// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health/models/hourly_activity_view_model.dart';
import 'package:health/models/steps_snapshot.dart';
import 'package:health/models/user_profile.dart';
import 'package:health/widgets/hourly_activity_card.dart';

void main() {
  group('HourlyActivityViewModel', () {
    test('builds 30 rolling dates ending on anchor day', () {
      final anchor = DateTime(2026, 12, 12, 15, 30);
      final dates = HourlyActivityViewModel.buildRollingDates(now: anchor);

      expect(dates, hasLength(30));
      expect(dates.first, DateTime(2026, 11, 13));
      expect(dates.last, DateTime(2026, 12, 12));
    });

    test('formats day and hour labels cleanly', () {
      expect(
        HourlyActivityViewModel.formatDayLabel(
          DateTime(2026, 12, 12),
          isToday: true,
        ),
        'Today',
      );
      expect(
        HourlyActivityViewModel.formatDayLabel(
          DateTime(2026, 12, 5),
          isToday: false,
        ),
        '5/12',
      );
      expect(HourlyActivityViewModel.formatHourLabel(0), '12a');
      expect(HourlyActivityViewModel.formatHourLabel(9), '9a');
      expect(HourlyActivityViewModel.formatHourLabel(12), '12p');
      expect(HourlyActivityViewModel.formatHourLabel(18), '6p');
    });

    test('computes bar heights and step totals safely', () {
      final values = <int>[0, 500, 1000, 250];
      expect(HourlyActivityViewModel.totalSteps(values), 1750);
      expect(HourlyActivityViewModel.maxStepValue(values), 1000);
      expect(HourlyActivityViewModel.computeBarHeight(0, maxValue: 1000), 8.0);
      expect(
        HourlyActivityViewModel.computeBarHeight(1000, maxValue: 1000),
        95.0,
      );
      expect(HourlyActivityViewModel.computeBarHeight(500, maxValue: 0), 95.0);
    });

    test('resolves today vs historical hourly values', () {
      final today = List<int>.filled(24, 10);
      final historical = List<int>.filled(24, 42);

      expect(
        HourlyActivityViewModel.resolveHourlyValues(
          isToday: true,
          todayValues: today,
          historicalValues: historical,
        ),
        today,
      );
      expect(
        HourlyActivityViewModel.resolveHourlyValues(
          isToday: false,
          todayValues: today,
          historicalValues: historical,
        ),
        historical,
      );
      expect(
        HourlyActivityViewModel.resolveHourlyValues(
          isToday: false,
          todayValues: today,
          historicalValues: null,
        ),
        today,
      );
    });

    test('resolves profile display name, email, and live steps', () {
      const profile = UserProfile(
        uid: 'u1',
        name: 'Vinay Kumar',
        email: 'vinay@example.com',
        profileCompleted: true,
        age: 26,
        weight: 70,
        height: 175,
        goal: 'Stay Fit',
        stepsGoal: 8000,
      );

      expect(
        HourlyActivityViewModel.resolveDisplayName(
          profile,
          hasSignedInUser: true,
        ),
        'Vinay Kumar',
      );
      expect(
        HourlyActivityViewModel.resolveDisplayName(
          null,
          userEmail: 'alex@example.com',
          hasSignedInUser: true,
        ),
        'alex',
      );
      expect(
        HourlyActivityViewModel.resolveDisplayName(
          null,
          hasSignedInUser: false,
        ),
        'Guest',
      );
      expect(
        HourlyActivityViewModel.resolveEmailAddress(profile),
        'vinay@example.com',
      );
      expect(
        HourlyActivityViewModel.resolveEmailAddress(
          null,
          hasSignedInUser: false,
        ),
        'Guest preview',
      );
      expect(
        HourlyActivityViewModel.resolveEmailAddress(
          null,
          hasSignedInUser: true,
        ),
        'No email saved yet.',
      );

      expect(
        HourlyActivityViewModel.resolveStepsToday(
          StepsSnapshot(
            stepsToday: 3420,
            rawSteps: 3420,
            lastUpdated: DateTime(2026, 12, 12),
            status: StepsStatus.live,
          ),
        ),
        3420,
      );
      expect(
        HourlyActivityViewModel.resolveStepsToday(
          StepsSnapshot(
            stepsToday: 3420,
            rawSteps: 3420,
            lastUpdated: DateTime(2026, 12, 12),
            status: StepsStatus.unavailable,
          ),
        ),
        0,
      );
    });
  });

  group('HourlyActivityCard widget', () {
    testWidgets('switches between Today and historical dates via loader', (
      tester,
    ) async {
      final anchor = DateTime(2026, 12, 12, 10);
      final todayValues = List<int>.filled(24, 0)..[9] = 600;
      final historicalValues = List<int>.filled(24, 0)..[8] = 1250;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: HourlyActivityCard(
                values: todayValues,
                nowProvider: () => anchor,
                onLoadHourlyForDate: (_) async => historicalValues,
              ),
            ),
          ),
        ),
      );

      expect(find.text('24-Hour Activity (Today)'), findsOneWidget);
      expect(find.text('Total: 600 steps (12 AM to 12 AM)'), findsOneWidget);

      await tester.tap(find.text('11/12'));
      await tester.pumpAndSettle();

      expect(find.text('24-Hour Activity (11/12)'), findsOneWidget);
      expect(find.text('Total: 1250 steps (12 AM to 12 AM)'), findsOneWidget);

      await tester.tap(find.text('Today'));
      await tester.pumpAndSettle();

      expect(find.text('24-Hour Activity (Today)'), findsOneWidget);
      expect(find.text('Total: 600 steps (12 AM to 12 AM)'), findsOneWidget);
    });
  });
}
