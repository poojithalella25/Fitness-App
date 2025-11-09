import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  Map<String, bool> _dayStatus = {}; // Stores true if all 10 done
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _loadCompletionData();
  }

  Future<void> _loadCompletionData() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys();
    final Map<String, Map<String, bool>> dailyProgress = {};

    // ✅ Step 1: Collect all progress_ keys properly
    for (var key in keys) {
      if (key.startsWith('progress_')) {
        final parts = key.split('_');
        if (parts.length >= 4) {
          final category = parts[1];
          final dateStr = parts[2];
          final done = prefs.getBool(key) ?? false;

          dailyProgress.putIfAbsent(dateStr, () => {});
          dailyProgress[dateStr]!['${category}_$key'] = done;
        }
      }
    }

    // ✅ Step 2: Mark a day as completed only if *all 10 exercises* are true
    final Map<String, bool> result = {};
    dailyProgress.forEach((date, exercises) {
      // Only mark green if exactly 10 progress keys exist and all are true
      if (exercises.isNotEmpty &&
          exercises.length >= 10 &&
          exercises.values.every((v) => v)) {
        result[date] = true;
      }
    });

    if (mounted) {
      setState(() {
        _dayStatus = result;
      });
    }
  }

  String _dateKey(DateTime d) =>
      '${d.year}${d.month.toString().padLeft(2, '0')}${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout Calendar'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: TableCalendar(
          focusedDay: _focusedDay,
          firstDay: DateTime.utc(2024, 1, 1),
          lastDay: DateTime.utc(2100, 12, 31),
          calendarFormat: CalendarFormat.month,
          availableCalendarFormats: const {CalendarFormat.month: 'Month'},
          headerStyle: const HeaderStyle(
            formatButtonVisible: false,
            titleCentered: true,
          ),
          selectedDayPredicate: (day) => isSameDay(day, _selectedDay),
          onDaySelected: (selectedDay, focusedDay) {
            setState(() {
              _selectedDay = selectedDay;
              _focusedDay = focusedDay;
            });
          },
          calendarBuilders: CalendarBuilders(
            defaultBuilder: (context, date, _) {
              final key = _dateKey(date);
              final isDone = _dayStatus[key] ?? false;

              if (isDone) {
                return Container(
                  margin: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.green.shade600,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${date.day}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              } else {
                return Center(
                  child: Text(
                    '${date.day}',
                    style: TextStyle(
                      color: colors.onSurface.withOpacity(0.6),
                    ),
                  ),
                );
              }
            },
            todayBuilder: (context, date, _) {
              final key = _dateKey(date);
              final done = _dayStatus[key] ?? false;

              return AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: done
                      ? Colors.green.shade700
                      : Colors.blueAccent.withOpacity(0.25),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    if (done)
                      BoxShadow(
                        color: Colors.green.withOpacity(0.4),
                        blurRadius: 6,
                        spreadRadius: 1,
                      ),
                  ],
                ),
                alignment: Alignment.center,
                child: Text(
                  '${date.day}',
                  style: TextStyle(
                    color: done ? Colors.white : Colors.blueAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
