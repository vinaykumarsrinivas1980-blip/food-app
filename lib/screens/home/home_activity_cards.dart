part of '../home_screen.dart';

class RecentActivitiesCard extends StatelessWidget {
  const RecentActivitiesCard({super.key, required this.activities});

  final List<ActivitySnapshot> activities;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFDCE6F6),
        borderRadius: BorderRadius.circular(30),
        boxShadow: _softCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Recent activities',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: const Color(0xFF111111),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'See all',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: const Color(0xFF111111),
                  decoration: TextDecoration.underline,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _ActivityFilterChip(label: 'All', active: true),
              _ActivityFilterChip(label: 'Morning activities'),
              _ActivityFilterChip(label: 'Recovery'),
            ],
          ),
          const SizedBox(height: 18),
          ...activities.map(
            (activity) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _ActivityRow(activity: activity),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityFilterChip extends StatelessWidget {
  const _ActivityFilterChip({required this.label, this.active = false});

  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: active ? const Color(0xFF0D0D0D) : Colors.transparent,
        border: Border.all(color: const Color(0xFF8692A7)),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: active ? Colors.white : const Color(0xFF253044),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({required this.activity});

  final ActivitySnapshot activity;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(150),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            activity.category,
            style: Theme.of(
              context,
            ).textTheme.labelLarge?.copyWith(color: const Color(0xFF5B6577)),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  activity.title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: const Color(0xFF111111),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4F1EC),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  activity.metricLabel,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: const Color(0xFF111111),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            activity.detail,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: const Color(0xFF566172)),
          ),
        ],
      ),
    );
  }
}

class WeeklyGoalCard extends StatelessWidget {
  const WeeklyGoalCard({super.key, required this.weeklyGoal});

  final WeeklyGoalSnapshot weeklyGoal;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: _softCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  'Weekly goal',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: const Color(0xFF111111),
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                flex: 2,
                child: Text(
                  weeklyGoal.dateRangeLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF565656),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right_rounded, size: 20),
            ],
          ),
          const SizedBox(height: 18),
          _WeeklyGoalBars(bars: weeklyGoal.bars),
        ],
      ),
    );
  }
}

class _WeeklyGoalBars extends StatelessWidget {
  const _WeeklyGoalBars({required this.bars});

  final List<GoalBarSnapshot> bars;

  @override
  Widget build(BuildContext context) {
    final maxAmount = bars.map((bar) => bar.amount).reduce(math.max);
    final safeMax = maxAmount <= 0 ? 1.0 : maxAmount;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: bars
          .map(
            (bar) => Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Column(
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        bar.displayValue,
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(color: const Color(0xFF929292)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      height: 146,
                      alignment: Alignment.bottomCenter,
                      child: FractionallySizedBox(
                        widthFactor: 0.72,
                        child: Container(
                          height: 42 + (bar.amount / safeMax) * 82,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF6A1B),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        bar.dayLabel,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: const Color(0xFF1A1A1A),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}

class WorkoutSectionCard extends StatelessWidget {
  const WorkoutSectionCard({super.key, required this.workout});

  final WorkoutSnapshot workout;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<WorkoutSummary>(
      stream: WorkoutService.instance.summaryStream,
      builder: (context, snapshot) {
        final summary = snapshot.data;
        final displayDuration = summary == null
            ? workout.duration
            : '${summary.todayMinutes} min';
        final completedLabel = summary == null
            ? '${workout.completedWorkouts} workouts'
            : '${summary.weeklySessions} workouts';
        final intensityLabel = summary == null
            ? workout.intensity
            : summary.intensityLabel;
        final logs = summary == null ? workout.exercises : summary.recentLogs;
        final isActive = summary?.isActive ?? false;
        final activeSeconds = summary?.activeSeconds ?? 0;
        final timerLabel = isActive
            ? _formatDuration(activeSeconds)
            : 'Start Workout';

        return Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: const Color(0xFFFF6A1B),
            borderRadius: BorderRadius.circular(30),
            boxShadow: _softCardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Workout section',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.black,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                workout.title,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Colors.black,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _WorkoutStatPill(label: 'Today', value: displayDuration),
                  _WorkoutStatPill(label: 'Completed', value: completedLabel),
                  _WorkoutStatPill(label: 'Intensity', value: intensityLabel),
                ],
              ),
              const SizedBox(height: 18),
              ...logs
                  .take(3)
                  .map(
                    (exercise) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          const Icon(Icons.bolt_rounded, color: Colors.black),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              exercise,
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(color: Colors.black),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () async {
                    if (!isActive) {
                      await WorkoutService.instance.startSession();
                      if (!context.mounted) {
                        return;
                      }
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          const SnackBar(content: Text('Workout started.')),
                        );
                    }
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF111111),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  icon: Icon(
                    isActive
                        ? Icons.timelapse_rounded
                        : Icons.play_arrow_rounded,
                  ),
                  label: Text(isActive ? timerLabel : 'Start Workout'),
                ),
              ),
              if (isActive) ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await WorkoutService.instance.endSession();
                      if (!context.mounted) {
                        return;
                      }
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          const SnackBar(
                            content: Text('Workout session saved.'),
                          ),
                        );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.black,
                      side: const BorderSide(color: Colors.black),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    icon: const Icon(Icons.stop_rounded),
                    label: const Text('End Session'),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainder = seconds % 60;
    final mm = minutes.toString().padLeft(2, '0');
    final ss = remainder.toString().padLeft(2, '0');
    return '$mm:$ss';
  }
}

class _WorkoutStatPill extends StatelessWidget {
  const _WorkoutStatPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(210),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: const Color(0xFF4D4037)),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.black,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
