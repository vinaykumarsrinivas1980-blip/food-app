part of 'steps_service.dart';

extension _StepsServiceStorage on StepsService {
  Map<String, int> _loadDailyTotals(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return {};
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return {};
      }
      return decoded.map<String, int>(
        (key, value) => MapEntry(key.toString(), (value as num?)?.toInt() ?? 0),
      );
    } catch (error) {
      AppLogger.warn(
        'StepsService',
        'Failed to decode daily step totals',
        error: error,
      );
      return {};
    }
  }

  void _pruneDailyTotals(String todayKey) {
    final today = DateTime.tryParse(todayKey) ?? DateTime.now();
    final cutoff = today.subtract(const Duration(days: 29));
    _dailyTotals.removeWhere((key, value) {
      final date = DateTime.tryParse(key);
      return date == null || date.isBefore(cutoff);
    });
  }

  List<int> _computeLastSevenDays(DateTime now) {
    final result = <int>[];
    for (var i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final key = _formatDate(date);
      result.add(_dailyTotals[key] ?? 0);
    }
    return result;
  }

  List<int> _computeWeekSteps(DateTime now, {int weeksAgo = 0}) {
    final today = DateTime(now.year, now.month, now.day);
    final monday = today.subtract(Duration(days: today.weekday - 1));
    final weekStart = monday.subtract(Duration(days: weeksAgo * 7));
    final result = <int>[];
    for (var i = 0; i < 7; i++) {
      final date = weekStart.add(Duration(days: i));
      result.add(_dailyTotals[_formatDate(date)] ?? 0);
    }
    return result;
  }

  List<DailyStepsEntry> _computeLastThirtyDaysHistory(DateTime now) {
    final result = <DailyStepsEntry>[];
    for (var i = 29; i >= 0; i--) {
      final date = DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(Duration(days: i));
      result.add(
        DailyStepsEntry(
          date: date,
          steps: _dailyTotals[_formatDate(date)] ?? 0,
        ),
      );
    }
    return result;
  }

  List<int> _loadHourlySteps(String? raw, String? rawDate, String today) {
    if (raw == null || raw.trim().isEmpty) {
      return List<int>.filled(24, 0);
    }
    if (rawDate != null && rawDate != today) {
      return List<int>.filled(24, 0);
    }
    final parts = raw.split(',');
    if (parts.length != 24) {
      return List<int>.filled(24, 0);
    }
    return parts
        .map((value) => int.tryParse(value) ?? 0)
        .toList(growable: false);
  }

  String _serializeHourlySteps(List<int> values) {
    return values.map((value) => value.toString()).join(',');
  }

  int _applyCalibration(int value) {
    final calibrated = (value * _calibrationFactor).round();
    return calibrated.clamp(0, 999999);
  }

  Future<void> _loadStoredState({
    required SharedPreferences prefs,
    required bool emitLiveSnapshot,
  }) async {
    _baseline = prefs.getInt(StepsService._baselineKey);
    _baselineDate = prefs.getString(StepsService._baselineDateKey);
    _lastSteps = prefs.getInt(StepsService._lastStepsKey);
    _hourlyDate = prefs.getString(StepsService._hourlyDateKey);
    _calibrationFactor = prefs.getDouble(StepsService._calibrationKey) ?? 1.0;

    final now = DateTime.now();
    final todayKey = _formatDate(now);
    _dailyTotals = _loadDailyTotals(
      prefs.getString(StepsService._dailyTotalsKey),
    );
    final storedDailyTotals = Map<String, int>.from(_dailyTotals);
    _pruneDailyTotals(todayKey);
    if (!mapEquals(storedDailyTotals, _dailyTotals)) {
      await prefs.setString(
        StepsService._dailyTotalsKey,
        jsonEncode(_dailyTotals),
      );
    }
    _hourlySteps = _loadHourlySteps(
      prefs.getString(StepsService._hourlyKey),
      _hourlyDate,
      todayKey,
    );

    final hasBaselineToday =
        _baseline != null && _baselineDate == todayKey && _lastSteps != null;
    final initialSteps = hasBaselineToday
        ? _applyCalibration((_lastSteps! - (_baseline ?? 0)).clamp(0, 999999))
        : (_dailyTotals[todayKey] ?? 0);

    final currentSum = _hourlySteps.fold<int>(0, (s, v) => s + v);
    if (initialSteps > currentSum) {
      _hourlySteps[now.hour] =
          (_hourlySteps[now.hour] + (initialSteps - currentSum)).clamp(
            0,
            999999,
          );
    }

    _controller.add(
      StepsSnapshot(
        stepsToday: initialSteps,
        rawSteps: _lastSteps,
        lastUpdated: now,
        status: emitLiveSnapshot ? StepsStatus.live : StepsStatus.unavailable,
      ),
    );
    _hourlyController.add(
      HourlyActivitySnapshot(
        stepsPerHour: List<int>.from(_hourlySteps),
        lastUpdated: now,
      ),
    );
    _emitWeeklySnapshot(now);
  }

  Future<void> _startBackgroundTracking() async {
    if (kIsWeb || !Platform.isAndroid) {
      return;
    }

    try {
      await StepsService._backgroundChannel.invokeMethod<void>(
        'startBackgroundTracking',
      );
    } catch (error) {
      AppLogger.debug(
        'StepsService',
        'Background tracking channel unavailable: $error',
      );
    }
  }
}
