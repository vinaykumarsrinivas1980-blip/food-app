part of '../home_screen.dart';

class CalzHomeScreenView extends StatefulWidget {
  const CalzHomeScreenView({super.key, required this.onSettingsTap});

  final VoidCallback onSettingsTap;

  @override
  State<CalzHomeScreenView> createState() => _CalzHomeScreenViewState();
}

class _CalzHomeScreenViewState extends State<CalzHomeScreenView> {
  late DateTime _now;
  int _selectedDayIndex = 0;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _selectedDayIndex = _now.weekday % 7;
  }

  List<Map<String, dynamic>> _buildDynamicWeekDays(List<FoodLogEntry> entries) {
    final sunday = _now.subtract(Duration(days: _now.weekday % 7));
    const dayNames = ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT'];
    final todayIndex = _now.weekday % 7;

    return List.generate(7, (index) {
      final dayDate = DateTime(
        sunday.year,
        sunday.month,
        sunday.day,
      ).add(Duration(days: index));
      var dayCals = 0.0;
      for (final e in entries) {
        if (e.timestamp.year == dayDate.year &&
            e.timestamp.month == dayDate.month &&
            e.timestamp.day == dayDate.day) {
          dayCals += e.calories ?? 0.0;
        }
      }
      return {
        'day': dayNames[index],
        'num': dayDate.day.toString(),
        'date': dayDate,
        'calories': dayCals.toInt(),
        'target': '2327',
        'active': index == _selectedDayIndex,
        'isToday': index == todayIndex,
      };
    });
  }

  String _monthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return months[month - 1];
  }

  String _fullDayName(int weekday) {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return days[weekday - 1];
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<FoodLogEntry>>(
      stream: FoodLogService.instance.entriesStream,
      initialData: FoodLogService.instance.currentEntries,
      builder: (context, snapshot) {
        final entries = snapshot.data ?? const [];
        final sunday = _now.subtract(Duration(days: _now.weekday % 7));
        final selectedDate = DateTime(
          sunday.year,
          sunday.month,
          sunday.day,
        ).add(Duration(days: _selectedDayIndex));
        final isViewingToday = _selectedDayIndex == (_now.weekday % 7);

        // Filter calories and macros strictly for the selected day (tracks that day only, matching steps tracking!)
        final dayEntries = entries
            .where(
              (e) =>
                  e.timestamp.year == selectedDate.year &&
                  e.timestamp.month == selectedDate.month &&
                  e.timestamp.day == selectedDate.day,
            )
            .toList();

        var totalCalories = 0.0;
        var totalCarbs = 0.0;
        var totalProtein = 0.0;
        var totalFat = 0.0;

        for (final entry in dayEntries) {
          final cal = entry.calories ?? 0.0;
          totalCalories += cal;
          totalProtein += entry.proteinG ?? ((cal * 0.25) / 4.0);
          totalCarbs += entry.carbsG ?? ((cal * 0.50) / 4.0);
          totalFat += entry.fatG ?? ((cal * 0.25) / 9.0);
        }

        const calorieTarget = 2327;
        const carbTarget = 87;
        const proteinTarget = 175;
        const fatTarget = 142;

        final weekDays = _buildDynamicWeekDays(entries);

        return ColoredBox(
          color: const Color(0xFFF9F9F8),
          child: SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                children: [
                  // 1. Header Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const _HomeProfileAvatar(),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                "${_monthName(selectedDate.month)} '${selectedDate.year.toString().substring(2)}",
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF111111),
                                ),
                              ),
                            ),
                            const SizedBox(height: 2),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                isViewingToday
                                    ? 'Today'
                                    : _fullDayName(selectedDate.weekday),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFFFF6A1B),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).pushNamed(AppRoutes.healthBand);
                        },
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: const BoxDecoration(
                            color: Color(0xFFF0EFEA),
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.bluetooth_connected_rounded,
                            color: Color(0xFF2F80ED),
                            size: 26,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // ESP32 Health Band Quick Action Card
                  const HealthBandQuickCard(),

                  const SizedBox(height: 12),

                  // 2. Weekday Calendar Selector Bar
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 76),
                    child: Row(
                      children: List.generate(weekDays.length, (index) {
                        final item = weekDays[index];
                        final isSelected = index == _selectedDayIndex;
                        final isToday = item['isToday'] == true;

                        if (isSelected) {
                          return Expanded(
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 2),
                              padding: const EdgeInsets.symmetric(
                                vertical: 8,
                                horizontal: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isToday
                                      ? const Color(0xFFFF6A1B)
                                      : const Color(0xFFEBEAE5),
                                  width: isToday ? 2.0 : 1.5,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x0E000000),
                                    blurRadius: 10,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      item['day'] as String,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: isToday
                                            ? const Color(0xFFFF6A1B)
                                            : const Color(0xFFB0BEC5),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      item['num'] as String,
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w900,
                                        color: isToday
                                            ? const Color(0xFFFF6A1B)
                                            : const Color(0xFF111111),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: isToday
                                          ? const Color(0xFFFF6A1B)
                                          : const Color(0xFFFFC107),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        return Expanded(
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _selectedDayIndex = index),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 2,
                                vertical: 6,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      item['day'] as String,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: isToday
                                            ? FontWeight.bold
                                            : FontWeight.w600,
                                        color: isToday
                                            ? const Color(0xFFFF6A1B)
                                            : const Color(0xFFC4C4C4),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      item['num'] as String,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: isToday
                                            ? FontWeight.w900
                                            : FontWeight.w700,
                                        color: isToday
                                            ? const Color(0xFFFF6A1B)
                                            : const Color(0xFFB0BEC5),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  if (isToday)
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFFFF6A1B),
                                        shape: BoxShape.circle,
                                      ),
                                    )
                                  else
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        item['target'] as String,
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: Color(0xFFD0D0D0),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 3. Mascot Graphic with Star Badge
                  const CalzMascotWidget(starPoints: 0),
                  const SizedBox(height: 20),

                  // 4. Main Calorie Display: "0 / 2327 CALORIES EATEN"
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '${totalCalories.toInt()}',
                          style: const TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF111111),
                            letterSpacing: -1,
                          ),
                        ),
                        Text(
                          ' / $calorieTarget',
                          style: const TextStyle(
                            fontSize: 44,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFFCFD8DC),
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'CALORIES EATEN',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF111111),
                      letterSpacing: 1.8,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // 5. Macro Breakdown Row
                  Row(
                    children: [
                      Expanded(
                        child: _MacroColumn(
                          label: 'CARBS',
                          value: totalCarbs.toInt(),
                          target: carbTarget,
                        ),
                      ),
                      Expanded(
                        child: _MacroColumn(
                          label: 'PROTEIN',
                          value: totalProtein.toInt(),
                          target: proteinTarget,
                        ),
                      ),
                      Expanded(
                        child: _MacroColumn(
                          label: 'FAT',
                          value: totalFat.toInt(),
                          target: fatTarget,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  ..._buildBottomHomeSections(dayEntries),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
