// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/hourly_activity_view_model.dart';
import '../services/steps_service.dart';

typedef HourlyActivityLoader = Future<List<int>> Function(DateTime date);

class HourlyActivityCard extends StatefulWidget {
  const HourlyActivityCard({
    super.key,
    required this.values,
    this.onLoadHourlyForDate,
    this.nowProvider,
  });

  final List<int> values;
  final HourlyActivityLoader? onLoadHourlyForDate;
  final DateTime Function()? nowProvider;

  @override
  State<HourlyActivityCard> createState() => _HourlyActivityCardState();
}

class _HourlyActivityCardState extends State<HourlyActivityCard> {
  static const List<BoxShadow> _softCardShadow = [
    BoxShadow(color: Color(0x12000000), blurRadius: 22, offset: Offset(0, 10)),
  ];

  int _selectedDateIndex = 29; // Today default
  final ScrollController _dateScrollController = ScrollController();
  List<int>? _historicalHourlyValues;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_dateScrollController.hasClients) {
        _dateScrollController.jumpTo(
          _dateScrollController.position.maxScrollExtent,
        );
      }
    });
  }

  @override
  void dispose() {
    _dateScrollController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(int index, DateTime date) async {
    setState(() {
      _selectedDateIndex = index;
    });
    if (index == 29) {
      setState(() {
        _historicalHourlyValues = null;
      });
      return;
    }

    final loader =
        widget.onLoadHourlyForDate ??
        StepsService.instance.getHourlyActivityForDate;
    final hourly = await loader(date);
    if (mounted) {
      setState(() {
        _historicalHourlyValues = hourly;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = (widget.nowProvider ?? DateTime.now)();
    final days30 = HourlyActivityViewModel.buildRollingDates(now: now);
    final safeIndex = _selectedDateIndex.clamp(0, days30.length - 1);
    final selectedDate = days30[safeIndex];
    final isToday = safeIndex == days30.length - 1;
    final dateTitle = HourlyActivityViewModel.formatDayLabel(
      selectedDate,
      isToday: isToday,
    );

    final activeHourly = HourlyActivityViewModel.resolveHourlyValues(
      isToday: isToday,
      todayValues: widget.values,
      historicalValues: _historicalHourlyValues,
    );
    final totalDaySteps = HourlyActivityViewModel.totalSteps(activeHourly);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: _softCardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '24-Hour Activity ($dateTitle)',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: const Color(0xFF111111),
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Total: $totalDaySteps steps (12 AM to 12 AM)',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFF2E7D32),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 38,
            child: SingleChildScrollView(
              controller: _dateScrollController,
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: List.generate(days30.length, (index) {
                  final date = days30[index];
                  final isSelected = index == safeIndex;
                  final isCurrentDay = index == days30.length - 1;
                  final label = HourlyActivityViewModel.formatDayLabel(
                    date,
                    isToday: isCurrentDay,
                  );

                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(
                        label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: isSelected
                              ? Colors.white
                              : (isCurrentDay
                                    ? const Color(0xFFFF6A1B)
                                    : const Color(0xFF6F6A64)),
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: const Color(0xFFFF6A1B),
                      backgroundColor: const Color(0xFFF4F1EC),
                      side: BorderSide.none,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      onSelected: (_) => _selectDate(index, date),
                    ),
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 16),
          _HourlyBarChart(
            values: activeHourly,
            isToday: isToday,
            currentHour: isToday ? now.hour : -1,
          ),
        ],
      ),
    );
  }
}

class _HourlyBarChart extends StatelessWidget {
  const _HourlyBarChart({
    required this.values,
    required this.currentHour,
    this.isToday = true,
  });

  final List<int> values;
  final bool isToday;
  final int currentHour;

  @override
  Widget build(BuildContext context) {
    final maxValue = HourlyActivityViewModel.maxStepValue(values);

    return SizedBox(
      height: 150,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(24, (index) {
            final value = (index < values.length) ? values[index] : 0;
            final isCurrentHour = isToday && index == currentHour;
            final height = HourlyActivityViewModel.computeBarHeight(
              value,
              maxValue: maxValue,
            );

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: SizedBox(
                width: 26,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (value > 0)
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          value.toString(),
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: isCurrentHour
                                ? const Color(0xFFFF6A1B)
                                : const Color(0xFF8A8580),
                          ),
                        ),
                      )
                    else
                      const SizedBox(height: 12),
                    const SizedBox(height: 4),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: isCurrentHour ? 14 : 10,
                      height: height,
                      decoration: BoxDecoration(
                        color: isCurrentHour
                            ? const Color(0xFFFF6A1B)
                            : (value > 0
                                  ? const Color(0xFF2F80ED)
                                  : const Color(0xFFE2DDD5)),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      HourlyActivityViewModel.formatHourLabel(index),
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: isCurrentHour
                            ? FontWeight.bold
                            : FontWeight.normal,
                        color: isCurrentHour
                            ? const Color(0xFFFF6A1B)
                            : const Color(0xFF8A8580),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
