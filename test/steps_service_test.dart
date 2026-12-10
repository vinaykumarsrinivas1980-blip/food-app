import 'package:flutter_test/flutter_test.dart';
import 'package:health/services/steps_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('StepsService', () {
    test('calibrates and updates band step snapshots cleanly', () async {
      final service = StepsService.instance;
      await service.setCalibrationFactor(1.2);
      expect(service.calibrationFactor, 1.2);

      // Clamps extreme calibration factors within [0.5, 1.6]
      await service.setCalibrationFactor(9.9);
      expect(service.calibrationFactor, 1.6);
      await service.setCalibrationFactor(1.0);

      final nextSnapshot = service.stepsStream.first;
      service.updateBandSteps(3450);
      final emitted = await nextSnapshot;
      expect(emitted.stepsToday, 3450);
      expect(emitted.status, StepsStatus.live);

      final hourly = await service.getHourlyActivityForDate(DateTime.now());
      expect(hourly, hasLength(24));

      final weekly = service.currentWeeklySnapshot;
      expect(weekly.dailySteps, hasLength(7));
      expect(weekly.currentWeekSteps, hasLength(7));
      expect(weekly.previousWeekSteps, hasLength(7));
      expect(weekly.monthlyHistory, hasLength(30));
    });
  });
}
