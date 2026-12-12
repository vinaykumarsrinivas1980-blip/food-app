class OverviewTileSnapshot {
  const OverviewTileSnapshot({
    required this.kind,
    required this.title,
    required this.value,
    required this.detail,
  });

  final OverviewTileKind kind;
  final String title;
  final String value;
  final String detail;
}

enum OverviewTileKind { activity, hydration, calories, weeklyGoal }

class DailyStatSnapshot {
  const DailyStatSnapshot({
    required this.label,
    required this.displayValue,
    required this.targetLabel,
    required this.progress,
  });

  final String label;
  final String displayValue;
  final String targetLabel;
  final double progress;
}

class WeeklyGoalSnapshot {
  const WeeklyGoalSnapshot({
    required this.dateRangeLabel,
    required this.completionLabel,
    required this.changeLabel,
    required this.bars,
  });

  final String dateRangeLabel;
  final String completionLabel;
  final String changeLabel;
  final List<GoalBarSnapshot> bars;
}

class GoalBarSnapshot {
  const GoalBarSnapshot({
    required this.dayLabel,
    required this.displayValue,
    required this.amount,
  });

  final String dayLabel;
  final String displayValue;
  final double amount;
}

class ActivitySnapshot {
  const ActivitySnapshot({
    required this.category,
    required this.title,
    required this.detail,
    required this.metricLabel,
  });

  final String category;
  final String title;
  final String detail;
  final String metricLabel;
}

class WorkoutSnapshot {
  const WorkoutSnapshot({
    required this.title,
    required this.duration,
    required this.intensity,
    required this.completedWorkouts,
    required this.exercises,
    required this.recentWorkouts,
  });

  final String title;
  final String duration;
  final String intensity;
  final int completedWorkouts;
  final List<String> exercises;
  final List<String> recentWorkouts;
}

class ProgressSnapshot {
  const ProgressSnapshot({
    required this.headline,
    required this.summary,
    required this.weightPoints,
    required this.weeklyStats,
  });

  final String headline;
  final String summary;
  final List<WeightPoint> weightPoints;
  final List<WeeklyStatSnapshot> weeklyStats;
}

class WeightPoint {
  const WeightPoint({required this.label, required this.value});

  final String label;
  final double value;
}

class WeeklyStatSnapshot {
  const WeeklyStatSnapshot({
    required this.label,
    required this.value,
    required this.detail,
  });

  final String label;
  final String value;
  final String detail;
}
