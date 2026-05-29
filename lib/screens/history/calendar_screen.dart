import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import '../../providers/meal_provider.dart';
import '../../providers/user_provider.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _selectedDate = DateTime.now();
  DateTime _focusedDate = DateTime.now();
  Map<DateTime, Map<String, double>> _dailyMacros = {};

  @override
  void initState() {
    super.initState();
    _loadMonthMacros();
  }

  Future<void> _loadMonthMacros() async {
    final provider = context.read<MealProvider>();
    final first = DateTime(_focusedDate.year, _focusedDate.month, 1);
    final last = DateTime(_focusedDate.year, _focusedDate.month + 1, 0);
    final startStr = DateFormat('yyyy-MM-dd').format(first);
    final endStr = DateFormat('yyyy-MM-dd').format(last);

    final summary = await provider.getWeeklySummary(startStr, endStr);
    final map = <DateTime, Map<String, double>>{};
    for (final row in summary) {
      final date = DateTime.parse(row['date'] as String);
      map[date] = {
        'calories': (row['calories'] as num?)?.toDouble() ?? 0,
        'protein': (row['protein'] as num?)?.toDouble() ?? 0,
        'carbs': (row['carbs'] as num?)?.toDouble() ?? 0,
        'fat': (row['fat'] as num?)?.toDouble() ?? 0,
        'sugar': (row['sugar'] as num?)?.toDouble() ?? 0,
      };
    }
    setState(() => _dailyMacros = map);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final userProvider = context.watch<UserProvider>();
    final targetCal = userProvider.targetCalories;
    final todayMacros = _dailyMacros[_selectedDate];

    return Scaffold(
      appBar: AppBar(title: const Text('Historial')),
      body: Column(
        children: [
          TableCalendar(
            firstDay: DateTime(2024),
            lastDay: DateTime(2030),
            focusedDay: _focusedDate,
            selectedDayPredicate: (day) => isSameDay(_selectedDate, day),
            locale: 'es_ES',
            onDaySelected: (selected, focused) {
              setState(() {
                _selectedDate = selected;
                _focusedDate = focused;
              });
            },
            onPageChanged: (focused) {
              setState(() => _focusedDate = focused);
              _loadMonthMacros();
            },
            calendarStyle: CalendarStyle(
              todayDecoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              selectedDecoration: BoxDecoration(
                color: theme.colorScheme.primary,
                shape: BoxShape.circle,
              ),
            ),
            calendarBuilders: CalendarBuilders(
              markerBuilder: (context, date, events) {
                final macros = _dailyMacros[date];
                if (macros == null) return null;
                final cal = macros['calories']!;
                final ratio = targetCal > 0 ? (cal / targetCal).clamp(0.0, 1.0) : 0.0;
                return Positioned(
                  bottom: 1,
                  child: Container(
                    width: 24,
                    height: 3,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(1),
                      color: ratio > 0.9
                          ? (ratio > 1.0 ? Colors.red : Colors.green)
                          : Colors.orange,
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(),
          if (todayMacros != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat('EEEE, d MMMM', 'es').format(_selectedDate),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _CalRow('Calorías', todayMacros['calories']!.toInt(), targetCal.toInt(), Colors.orange),
                      _CalRow('Proteína', todayMacros['protein']!.toInt(), userProvider.targetProtein.toInt(), const Color(0xFF42A5F5)),
                      _CalRow('Carbs', todayMacros['carbs']!.toInt(), userProvider.targetCarbs.toInt(), const Color(0xFFEF5350)),
                      _CalRow('Grasas', todayMacros['fat']!.toInt(), userProvider.targetFat.toInt(), const Color(0xFFFFCA28)),
                      _CalRow('Azúcar', todayMacros['sugar']!.toInt(), userProvider.targetSugar.toInt(), const Color(0xFFAB47BC)),
                    ],
                  ),
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: Text(
                  'No hay datos para este día',
                  style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
            ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton.icon(
              icon: const Icon(Icons.check),
              label: const Text('Seleccionar este día'),
              onPressed: () => Navigator.of(context).pop(_selectedDate),
            ),
          ),
        ],
      ),
    );
  }
}

class _CalRow extends StatelessWidget {
  final String label;
  final int current;
  final int target;
  final Color color;

  const _CalRow(this.label, this.current, this.target, this.color);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 8),
          SizedBox(width: 80, child: Text(label)),
          Text('$current', style: TextStyle(fontWeight: FontWeight.bold, color: current > target ? Colors.red : null)),
          Text(' / $target', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}
