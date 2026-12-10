part of '../home_screen.dart';

class ProgressTrackingCard extends StatelessWidget {
  const ProgressTrackingCard({super.key, required this.progress});

  final ProgressSnapshot progress;

  Future<void> _promptAddWeight(BuildContext context) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add weight'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Weight (kg)',
            hintText: 'Enter today’s weight',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop(controller.text.trim());
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    controller.dispose();

    if (result == null || result.isEmpty) {
      return;
    }

    final parsed = double.tryParse(result);
    if (parsed == null || parsed <= 0) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Enter a valid weight.')));
      return;
    }

    await WeightService.instance.addWeight(parsed);

    final uid = AuthService.currentUserOrNull?.uid;
    if (uid != null) {
      try {
        await AuthService().updateProfileDetails(
          uid: uid,
          weight: parsed,
          clearWeight: false,
        );
      } catch (_) {
        // Ignore profile update failures; local log is still saved.
      }
    }

    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Weight updated.')));
  }

  String _weightSummary(List<WeightEntry> entries) {
    if (entries.length < 2) {
      return '0 kg change';
    }
    final sorted = List<WeightEntry>.from(entries)
      ..sort((a, b) => a.date.compareTo(b.date));
    final delta = sorted.last.weight - sorted.first.weight;
    final formatted = delta.toStringAsFixed(1);
    return delta >= 0
        ? '+$formatted kg change'
        : '$formatted kg change';
  }

  List<WeightPoint> _buildWeightPoints(List<WeightEntry> entries) {
    const labels = ['W1', 'W2', 'W3', 'W4', 'W5', 'Now'];
    final points = List<WeightPoint>.generate(
      labels.length,
      (index) => WeightPoint(label: labels[index], value: 0),
    );

    if (entries.isEmpty) {
      return points;
    }

    final sorted = List<WeightEntry>.from(entries)
      ..sort((a, b) => a.date.compareTo(b.date));
    final subset =
        sorted.length <= labels.length
            ? sorted
            : sorted.sublist(sorted.length - labels.length);
    final startIndex = labels.length - subset.length;
    for (var i = 0; i < subset.length; i++) {
      points[startIndex + i] = WeightPoint(
        label: labels[startIndex + i],
        value: subset[i].weight,
      );
    }
    return points;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<WeightLogSnapshot>(
      stream: WeightService.instance.weightStream,
      builder: (context, weightSnapshot) {
        final entries = weightSnapshot.data?.entries ?? const [];
        final weightPoints = _buildWeightPoints(entries);
        final summary = _weightSummary(entries);

        return StreamBuilder<WeeklyStepsSnapshot>(
          stream: StepsService.instance.weeklyStepsStream,
          builder: (context, stepsSnapshot) {
            final avgSteps =
                stepsSnapshot.data?.averageSteps ?? 0;

            return StreamBuilder<WorkoutSummary>(
              stream: WorkoutService.instance.summaryStream,
              builder: (context, workoutSnapshot) {
                final weeklySessions =
                    workoutSnapshot.data?.weeklySessions ?? 0;

                return StreamBuilder<HydrationSnapshot>(
                  stream: HydrationService.instance.hydrationStream,
                  builder: (context, hydrationSnapshot) {
                    final weeklyWater =
                        hydrationSnapshot.data?.weeklyAverageLiters ?? 0;
                    final stats = [
                      WeeklyStatSnapshot(
                        label: 'Workouts',
                        value: weeklySessions.toString(),
                        detail: 'Sessions completed',
                      ),
                      WeeklyStatSnapshot(
                        label: 'Avg steps',
                        value: avgSteps.round().toString(),
                        detail: 'Steps logged',
                      ),
                      WeeklyStatSnapshot(
                        label: 'Water',
                        value: '${weeklyWater.toStringAsFixed(1)} L',
                        detail: 'Daily average',
                      ),
                    ];

                    return Container(
                      padding: const EdgeInsets.all(22),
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
                                  progress.headline,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        color: const Color(0xFF111111),
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ),
                              IconButton(
                                onPressed: () => _promptAddWeight(context),
                                icon: const Icon(Icons.add_circle_outline),
                                color: const Color(0xFF111111),
                                tooltip: 'Add weight',
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            summary,
                            style: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.copyWith(color: const Color(0xFF425066)),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 170,
                            child: _WeightTrendChart(points: weightPoints),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Weekly stats',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  color: const Color(0xFF111111),
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: stats
                                .map((stat) => _ProgressStatCard(stat: stat))
                                .toList(),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }
}

class _ProgressStatCard extends StatelessWidget {
  const _ProgressStatCard({required this.stat});

  final WeeklyStatSnapshot stat;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(150),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            stat.label,
            style: Theme.of(
              context,
            ).textTheme.labelLarge?.copyWith(color: const Color(0xFF44526A)),
          ),
          const SizedBox(height: 8),
          Text(
            stat.value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: const Color(0xFF111111),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            stat.detail,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: const Color(0xFF5E697E)),
          ),
        ],
      ),
    );
  }
}

class _WeightTrendChart extends StatelessWidget {
  const _WeightTrendChart({required this.points});

  final List<WeightPoint> points;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(150),
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.all(14),
      child: CustomPaint(
        painter: _WeightTrendPainter(points: points),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _WeightTrendPainter extends CustomPainter {
  const _WeightTrendPainter({required this.points});

  final List<WeightPoint> points;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) {
      return;
    }

    const verticalPadding = 18.0;
    final chartRect = Rect.fromLTWH(
      0,
      verticalPadding,
      size.width,
      size.height - (verticalPadding * 2),
    );

    final minValue = points.map((point) => point.value).reduce(math.min);
    final maxValue = points.map((point) => point.value).reduce(math.max);
    final range = math.max(maxValue - minValue, 0.4);

    final gridPaint = Paint()
      ..color = const Color(0xFFBEC9DA)
      ..strokeWidth = 1;

    for (var index = 0; index < 4; index++) {
      final y = chartRect.top + (chartRect.height / 3) * index;
      canvas.drawLine(
        Offset(chartRect.left, y),
        Offset(chartRect.right, y),
        gridPaint,
      );
    }

    final linePath = Path();
    final fillPath = Path();
    final dots = <Offset>[];

    for (var index = 0; index < points.length; index++) {
      final dx =
          chartRect.left + (chartRect.width / (points.length - 1)) * index;
      final normalized = (points[index].value - minValue) / range;
      final dy = chartRect.bottom - (normalized * chartRect.height);
      final offset = Offset(dx, dy);
      dots.add(offset);

      if (index == 0) {
        linePath.moveTo(dx, dy);
        fillPath
          ..moveTo(dx, chartRect.bottom)
          ..lineTo(dx, dy);
      } else {
        linePath.lineTo(dx, dy);
        fillPath.lineTo(dx, dy);
      }
    }

    fillPath
      ..lineTo(chartRect.right, chartRect.bottom)
      ..close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x55FF6A1B), Color(0x00FF6A1B)],
        ).createShader(chartRect),
    );

    canvas.drawPath(
      linePath,
      Paint()
        ..color = const Color(0xFFFF6A1B)
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    final labelStyle = TextStyle(
      color: const Color(0xFF5B677A),
      fontSize: 11,
      fontWeight: FontWeight.w600,
    );

    for (var index = 0; index < dots.length; index++) {
      final dot = dots[index];
      canvas.drawCircle(dot, 4.5, Paint()..color = const Color(0xFFFF6A1B));
      canvas.drawCircle(dot, 2.5, Paint()..color = Colors.white);

      final textPainter = TextPainter(
        text: TextSpan(text: points[index].label, style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(
        canvas,
        Offset(dot.dx - (textPainter.width / 2), chartRect.bottom + 8),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WeightTrendPainter oldDelegate) {
    return oldDelegate.points != points;
  }
}

