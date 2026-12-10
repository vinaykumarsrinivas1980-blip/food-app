part of '../home_screen.dart';

class _HydrationBottle extends StatelessWidget {
  const _HydrationBottle({
    required this.progress,
    required this.liters,
    required this.goal,
  });

  final double progress;
  final double liters;
  final double goal;

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    return SizedBox(
      width: 78,
      height: 170,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFBFD7F2), width: 2),
              color: const Color(0xFFF4FAFF),
            ),
          ),
          Positioned.fill(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: FractionallySizedBox(
                heightFactor: clamped,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.vertical(
                      bottom: const Radius.circular(22),
                      top: Radius.circular(clamped > 0.95 ? 22 : 10),
                    ),
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF7EC8FF), Color(0xFF4BA7FF)],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 12,
            left: 0,
            right: 0,
            child: Column(
              children: [
                Text(
                  '${(clamped * 100).round()}%',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: const Color(0xFF1A3D66),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${liters.toStringAsFixed(1)} / ${goal.toStringAsFixed(1)} L',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: const Color(0xFF5A6B7F),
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

class _WaterQuickAdd extends StatelessWidget {
  const _WaterQuickAdd({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFF1A3D66),
        side: const BorderSide(color: Color(0xFF9CCBFF)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
      child: Text(label),
    );
  }
}

class _HydrationSheet extends StatefulWidget {
  const _HydrationSheet();

  @override
  State<_HydrationSheet> createState() => _HydrationSheetState();
}

class _HydrationSheetState extends State<_HydrationSheet> {
  final TextEditingController _controller = TextEditingController();
  late final StreamSubscription<HydrationSnapshot> _subscription;
  HydrationSnapshot _snapshot = HydrationSnapshot(
    todayLiters: 0,
    goalLiters: 0,
    weeklyAverageLiters: 0,
    lastUpdated: DateTime.now(),
  );
  String? _error;
  double _goalValue = 0;
  bool _goalDirty = false;

  @override
  void initState() {
    super.initState();
    _subscription = HydrationService.instance.hydrationStream.listen((value) {
      if (!mounted) {
        return;
      }
      setState(() {
        _snapshot = value;
        if (!_goalDirty) {
          _goalValue = value.goalLiters;
        }
      });
    });
  }

  @override
  void dispose() {
    _subscription.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final today = _snapshot.todayLiters;
    final goal = _snapshot.goalLiters;
    final progress = goal <= 0 ? 0.0 : (today / goal).clamp(0.0, 1.0);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          8,
          20,
          20 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                _HydrationBottle(
                  progress: progress,
                  liters: today,
                  goal: goal,
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Water intake',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${today.toStringAsFixed(1)} L today',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Goal: ${goal.toStringAsFixed(1)} L',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF6F6A64),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _WaterQuickAdd(
                  label: '+0.2 L',
                  onTap: () {
                    HydrationService.instance.addWater(0.2);
                  },
                ),
                _WaterQuickAdd(
                  label: '+0.5 L',
                  onTap: () {
                    HydrationService.instance.addWater(0.5);
                  },
                ),
                _WaterQuickAdd(
                  label: '+1.0 L',
                  onTap: () {
                    HydrationService.instance.addWater(1.0);
                  },
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Add custom (L)',
                    ),
                    onChanged: (_) {
                      if (_error != null) {
                        setState(() {
                          _error = null;
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton(
                  onPressed: () {
                    final parsed = double.tryParse(_controller.text.trim());
                    if (parsed == null || parsed <= 0) {
                      setState(() {
                        _error = 'Enter a valid water amount.';
                      });
                      return;
                    }
                    _controller.clear();
                    setState(() {
                      _error = null;
                    });
                    HydrationService.instance.addWater(parsed);
                  },
                  child: const Text('Add'),
                ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  _error!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.redAccent,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 18),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Daily goal (max 6 L)',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Slider(
              value: _goalValue,
              min: 0,
              max: 6,
              divisions: 12,
              label: '${_goalValue.toStringAsFixed(1)} L',
              onChanged: (value) {
                setState(() {
                  _goalDirty = true;
                  _goalValue = value;
                });
              },
            ),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  _goalDirty = false;
                  HydrationService.instance.setGoal(_goalValue);
                },
                icon: const Icon(Icons.water_drop_outlined),
                label: const Text('Set goal'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

