class StepsSnapshot {
  const StepsSnapshot({
    required this.stepsToday,
    required this.lastUpdated,
    this.rawSteps,
    this.status = StepsStatus.live,
  });

  final int stepsToday;
  final int? rawSteps;
  final DateTime lastUpdated;
  final StepsStatus status;
}

class HourlyActivitySnapshot {
  const HourlyActivitySnapshot({
    required this.stepsPerHour,
    required this.lastUpdated,
  });

  final List<int> stepsPerHour;
  final DateTime lastUpdated;
}

class DailyStepsEntry {
  const DailyStepsEntry({required this.date, required this.steps});

  final DateTime date;
  final int steps;
}

class WeeklyStepsSnapshot {
  const WeeklyStepsSnapshot({
    required this.dailySteps,
    required this.currentWeekSteps,
    required this.previousWeekSteps,
    required this.monthlyHistory,
    required this.averageSteps,
    required this.lastUpdated,
  });

  final List<int> dailySteps;
  final List<int> currentWeekSteps;
  final List<int> previousWeekSteps;
  final List<DailyStepsEntry> monthlyHistory;
  final double averageSteps;
  final DateTime lastUpdated;
}

enum StepsStatus { live, permissionRequired, unavailable }

