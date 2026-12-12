import '../models/steps_snapshot.dart';
import '../models/user_profile.dart';

/// Pure presentation helpers for activity charts and profile fallbacks.
abstract final class HourlyActivityViewModel {
  static List<DateTime> buildRollingDates({DateTime? now, int days = 30}) {
    final anchor = now ?? DateTime.now();
    final today = DateTime(anchor.year, anchor.month, anchor.day);
    return List<DateTime>.generate(
      days,
      (index) => today.subtract(Duration(days: (days - 1) - index)),
    );
  }

  static String formatDayLabel(DateTime date, {required bool isToday}) {
    return isToday ? 'Today' : '${date.day}/${date.month}';
  }

  static String formatHourLabel(int hour) {
    if (hour == 0) return '12a';
    if (hour == 12) return '12p';
    if (hour < 12) return '${hour}a';
    return '${hour - 12}p';
  }

  static List<int> resolveHourlyValues({
    required bool isToday,
    required List<int> todayValues,
    List<int>? historicalValues,
  }) {
    if (isToday || historicalValues == null) {
      return todayValues;
    }
    return historicalValues;
  }

  static int totalSteps(List<int> values) {
    return values.fold<int>(0, (sum, value) => sum + value);
  }

  static int maxStepValue(List<int> values) {
    return values.fold<int>(0, (max, value) => value > max ? value : max);
  }

  static double computeBarHeight(
    num value, {
    required int maxValue,
    double minHeight = 8.0,
    double maxHeight = 95.0,
  }) {
    if (value <= 0) {
      return minHeight;
    }
    final safeMax = maxValue <= 0 ? 100.0 : maxValue.toDouble();
    final ratio = (value.toDouble() / safeMax).clamp(0.0, 1.0);
    return minHeight + ratio * (maxHeight - minHeight);
  }

  static int? resolveStepsToday(StepsSnapshot? stepsData) {
    return stepsData?.status == StepsStatus.live ? stepsData?.stepsToday : 0;
  }

  static String resolveDisplayName(
    UserProfile? profile, {
    String? userEmail,
    bool hasSignedInUser = false,
  }) {
    final name = profile?.name?.trim();
    if (name != null && name.isNotEmpty) {
      return name;
    }

    final email = (userEmail ?? profile?.email ?? '').trim();
    if (email.isEmpty || !email.contains('@')) {
      return hasSignedInUser ? 'there' : 'Guest';
    }

    return email.split('@').first;
  }

  static String resolveEmailAddress(
    UserProfile? profile, {
    String? userEmail,
    bool hasSignedInUser = false,
  }) {
    final storedEmail = profile?.email.trim() ?? '';
    final email = storedEmail.isNotEmpty
        ? storedEmail
        : (userEmail?.trim() ?? '');
    if (email.isEmpty) {
      return hasSignedInUser ? 'No email saved yet.' : 'Guest preview';
    }
    return email;
  }
}
