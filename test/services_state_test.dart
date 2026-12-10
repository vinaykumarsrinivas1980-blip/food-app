import 'package:flutter_test/flutter_test.dart';
import 'package:health/services/food_log_service.dart';
import 'package:health/services/gamification_service.dart';
import 'package:health/services/hydration_service.dart';
import 'package:health/services/weight_service.dart';
import 'package:health/services/workout_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('HydrationService', () {
    test(
      'logs water intake, ignores non-positive amounts, and clamps goals',
      () async {
        final service = HydrationService.instance;
        await service.setGoal(2.5);
        expect(service.currentSnapshot.goalLiters, 2.5);

        await service.setGoal(99.0);
        expect(service.currentSnapshot.goalLiters, 6.0);

        final before = service.currentSnapshot.todayLiters;
        await service.addWater(0.5);
        await service.addWater(-1.0);
        expect(
          service.currentSnapshot.todayLiters,
          closeTo(before + 0.5, 0.0001),
        );
      },
    );
  });

  group('WeightService', () {
    test('logs today weight and supports JSON serialization', () async {
      final service = WeightService.instance;
      await service.addWeight(72.4);
      await service.addWeight(71.9);

      expect(service.entries, isNotEmpty);
      expect(service.entries.last.weight, 71.9);

      final roundTrip = WeightEntry.fromJson(service.entries.last.toJson());
      expect(roundTrip, isNotNull);
      expect(roundTrip!.weight, 71.9);
    });
  });

  group('WorkoutService', () {
    test('tracks start and end of a workout session', () async {
      final service = WorkoutService.instance;
      final summaries = <WorkoutSummary>[];
      final sub = service.summaryStream.listen(summaries.add);

      await service.startSession();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await service.endSession();
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(summaries, isNotEmpty);
      expect(summaries.last.isActive, isFalse);
      expect(summaries.last.todayMinutes, greaterThanOrEqualTo(1));

      await sub.cancel();
    });
  });

  group('FoodLogService & GamificationService', () {
    test('sanitizes and aggregates food logs and XP state', () async {
      final logService = FoodLogService.instance;
      await logService.addEntry(
        name: '<b>Paneer Bowl</b>',
        calories: 420,
        proteinG: 24,
        carbsG: 32,
        fatG: 18,
      );

      final todayEntries = logService.getTodayEntries();
      expect(todayEntries, isNotEmpty);
      expect(todayEntries.first.name, 'bPaneer Bowl/b');
      expect(logService.getTodayCalories(), greaterThanOrEqualTo(420));

      final macros = logService.getTodayMacros();
      expect(macros['protein'], greaterThanOrEqualTo(24));

      final gamification = GamificationService.instance;
      final startXp = gamification.currentState.xpPoints;
      gamification.addXP(50);
      expect(gamification.currentState.xpPoints, startXp + 50);
      expect(gamification.currentState.badges, hasLength(4));

      await logService.removeEntry(todayEntries.first.id);
    });
  });
}
