part of 'activity_details_screen.dart';

class _StepsStatusBanner extends StatelessWidget {
  const _StepsStatusBanner({required this.status});

  final StepsStatus status;

  @override
  Widget build(BuildContext context) {
    final isPermission = status == StepsStatus.permissionRequired;
    final title = isPermission ? 'Enable activity access' : 'Steps unavailable';
    final description = isPermission
        ? 'Allow Physical Activity permission to track steps.'
        : 'Retry if permissions changed or the sensor was restarted.';
    final actionLabel = isPermission ? 'Allow' : 'Retry';
    void onPressed() => StepsService.instance.requestPermission();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: ActivityDetailsScreen._softCardShadow,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isPermission
                ? Icons.directions_walk_rounded
                : Icons.info_outline_rounded,
            color: const Color(0xFF111111),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: const Color(0xFF111111),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF6F6A64),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton(onPressed: onPressed, child: Text(actionLabel)),
        ],
      ),
    );
  }
}

class _SummaryStrip extends StatelessWidget {
  const _SummaryStrip({required this.totalSteps, required this.peakHourLabel});

  final int totalSteps;
  final String peakHourLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: ActivityDetailsScreen._softCardShadow,
      ),
      child: Row(
        children: [
          Expanded(
            child: _SummaryItem(
              label: 'Total steps',
              value: '$totalSteps steps',
              icon: Icons.route_rounded,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _SummaryItem(
              label: 'Peak hour',
              value: peakHourLabel,
              icon: Icons.access_time_rounded,
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.goal, required this.onEdit});

  final int? goal;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final goalValue = goal ?? 0;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: ActivityDetailsScreen._softCardShadow,
      ),
      child: Row(
        children: [
          const Icon(Icons.flag_rounded, color: Color(0xFF111111)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Daily step goal',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: const Color(0xFF6F6A64),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  goalValue == 0 ? '0 steps' : '$goalValue steps',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: const Color(0xFF111111),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onEdit,
            child: Text(goalValue == 0 ? 'Set' : 'Edit'),
          ),
        ],
      ),
    );
  }
}

class _CalibrationCard extends StatelessWidget {
  const _CalibrationCard({
    required this.factor,
    required this.onCalibrate,
    this.onReset,
  });

  final double factor;
  final VoidCallback onCalibrate;
  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context) {
    final label = 'Calibration x${factor.toStringAsFixed(2)}';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: ActivityDetailsScreen._softCardShadow,
      ),
      child: Row(
        children: [
          const Icon(Icons.tune_rounded, color: Color(0xFF111111)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Step calibration',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: const Color(0xFF6F6A64),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: const Color(0xFF111111),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          if (onReset != null)
            Flexible(
              flex: 0,
              child: TextButton(onPressed: onReset, child: const Text('Reset')),
            ),
          Flexible(
            flex: 0,
            child: TextButton(
              onPressed: onCalibrate,
              child: const Text('Calibrate'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F1EC),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: const Color(0xFF111111)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: const Color(0xFF6F6A64),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: const Color(0xFF111111),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HourlyActivityCard extends StatelessWidget {
  const _HourlyActivityCard({required this.values});

  final List<int> values;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: ActivityDetailsScreen._softCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '24-hour activity',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: const Color(0xFF111111),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Steps taken by hour (12 AM to 12 AM)',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: const Color(0xFF6F6A64)),
          ),
          const SizedBox(height: 16),
          _HourlyBarChart(values: values),
        ],
      ),
    );
  }
}
