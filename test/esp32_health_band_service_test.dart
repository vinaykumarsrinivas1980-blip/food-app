import 'package:flutter_test/flutter_test.dart';
import 'package:health/services/esp32_health_band_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('ESP32HealthBandService', () {
    test('constructs initial data and supports copyWith', () {
      final initial = HealthBandData.initial();
      expect(initial.bpm, 0);
      expect(initial.spo2, 0);
      expect(initial.isConnected, isFalse);
      expect(initial.deviceName, 'Disconnected');

      final updated = initial.copyWith(
        bpm: 76,
        spo2: 98,
        steps: 1200,
        isConnected: true,
        deviceName: 'ESP32-Health-Band',
      );
      expect(updated.bpm, 76);
      expect(updated.spo2, 98);
      expect(updated.steps, 1200);
      expect(updated.isConnected, isTrue);
      expect(updated.deviceName, 'ESP32-Health-Band');
    });

    test('runs demo simulator and disconnects cleanly', () async {
      final service = ESP32HealthBandService.instance;
      final events = <HealthBandData>[];
      final sub = service.dataStream.listen(events.add);

      service.startSimulator();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(service.currentData.isSimulating, isTrue);
      expect(service.currentData.isConnected, isTrue);
      expect(service.currentData.bpm, greaterThan(0));

      service.stopSimulator();
      expect(service.currentData.isSimulating, isFalse);

      await service.disconnect();
      expect(service.currentData.isConnected, isFalse);
      expect(events, isNotEmpty);

      await sub.cancel();
    });
  });
}
