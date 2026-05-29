import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/meal_provider.dart';
import '../../providers/user_provider.dart';
import '../../models/meal_type.dart';
import '../../theme/app_theme.dart';
import '../meals/add_meal_screen.dart';
import '../meals/meal_detail_screen.dart';
import '../history/calendar_screen.dart';
import '../settings/settings_screen.dart';
import '../../widgets/meal_card.dart';
import '../../widgets/macro_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);
    context.read<MealProvider>().loadMealsForDate(dateStr);
    context.read<MealProvider>().loadMealTypes();
  }

  Future<void> _openAddMeal(MealType mealType) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AddMealScreen(
          date: _selectedDate,
          mealType: mealType,
        ),
      ),
    );
    if (result == true) _loadData();
  }

  Future<void> _openMealDetail(String entryId) async {
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => MealDetailScreen(entryId: entryId),
      ),
    );
    if (result == true) _loadData();
  }

  void _changeDate(int days) {
    setState(() {
      _selectedDate = _selectedDate.add(Duration(days: days));
      _loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final userProvider = context.watch<UserProvider>();
    final mealProvider = context.watch<MealProvider>();
    final macros = mealProvider.totalMacros;
    final isToday = DateFormat('yyyy-MM-dd').format(_selectedDate) == DateFormat('yyyy-MM-dd').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text(
              DateFormat("EEEE, d MMMM", "es").format(_selectedDate)[0].toUpperCase() +
              DateFormat("EEEE, d MMMM", "es").format(_selectedDate).substring(1),
              style: theme.textTheme.titleSmall,
            ),
            if (!isToday)
              Text('${mealProvider.entries.length} comidas registradas',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month),
            onPressed: () async {
              final date = await Navigator.of(context).push<DateTime>(
                MaterialPageRoute(builder: (_) => const CalendarScreen()),
              );
              if (date != null) {
                setState(() {
                  _selectedDate = date;
                  _loadData();
                });
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ).then((_) => _loadData()),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => _loadData(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildProgressBar(theme, userProvider, macros),
            const SizedBox(height: 16),
            _buildDateNavigator(theme),
            const SizedBox(height: 16),
            if (mealProvider.isLoading)
              const Center(child: CircularProgressIndicator())
            else
              ...mealProvider.mealTypes.map((mt) => _buildMealSection(theme, mealProvider, mt)),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressBar(ThemeData theme, UserProvider userProvider, Map<String, double> macros) {
    final targetCal = userProvider.targetCalories;
    final targetProtein = userProvider.targetProtein;
    final targetCarbs = userProvider.targetCarbs;
    final targetFat = userProvider.targetFat;
    final isCheatDay = _isCheatDay();

    final effectiveCal = isCheatDay && userProvider.profile != null
        ? userProvider.profile!.cheatCalories
        : targetCal;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total del día', style: theme.textTheme.titleMedium),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${macros['calories']!.toInt()} / ${effectiveCal.toInt()} kcal',
                      style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    if (isCheatDay)
                      Text('🍕 Día flexible', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.tertiary)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: effectiveCal > 0 ? (macros['calories']! / effectiveCal).clamp(0.0, 1.0) : 0,
                minHeight: 8,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: 16),
            MacroBar(
              label: 'Proteína',
              current: macros['protein']!,
              target: targetProtein,
              color: const Color(0xFF42A5F5),
            ),
            const SizedBox(height: 8),
            MacroBar(
              label: 'Carbs',
              current: macros['carbs']!,
              target: targetCarbs,
              color: const Color(0xFFEF5350),
            ),
            const SizedBox(height: 8),
            MacroBar(
              label: 'Grasas',
              current: macros['fat']!,
              target: targetFat,
              color: const Color(0xFFFFCA28),
            ),
            const SizedBox(height: 8),
            MacroBar(
              label: 'Azúcar',
              current: macros['sugar']!,
              target: userProvider.targetSugar,
              color: const Color(0xFFAB47BC),
            ),
          ],
        ),
      ),
    );
  }

  bool _isCheatDay() {
    final profile = context.read<UserProvider>().profile;
    if (profile == null || profile.planDays >= 7) return false;
    final startOfWeek = _selectedDate.subtract(Duration(days: _selectedDate.weekday - 1));
    final daysSinceStart = _selectedDate.difference(startOfWeek).inDays;
    return daysSinceStart >= profile.planDays;
  }

  Widget _buildDateNavigator(ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(onPressed: () => _changeDate(-1), icon: const Icon(Icons.chevron_left)),
        TextButton.icon(
          icon: const Icon(Icons.today),
          label: Text('Hoy'),
          onPressed: () {
            setState(() {
              _selectedDate = DateTime.now();
              _loadData();
            });
          },
        ),
        IconButton(onPressed: () => _changeDate(1), icon: const Icon(Icons.chevron_right)),
      ],
    );
  }

  Widget _buildMealSection(ThemeData theme, MealProvider mealProvider, MealType mealType) {
    final meals = mealProvider.getMealsForType(mealType.id!);
    final typeMacros = mealProvider.getMacrosForType(mealType.id!);
    final color = AppTheme.mealColors[mealType.name] ?? theme.colorScheme.primary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: MealCard(
        mealType: mealType,
        entries: meals,
        totalCalories: typeMacros['calories']!,
        totalProtein: typeMacros['protein']!,
        totalCarbs: typeMacros['carbs']!,
        totalFat: typeMacros['fat']!,
        color: color,
        onAdd: () => _openAddMeal(mealType),
        onTap: (entry) => _openMealDetail(entry.id),
        onDuplicate: (entry) async {
          final provider = context.read<MealProvider>();
          final newEntry = entry.copyWith(
            id: entry.id,
            date: DateFormat('yyyy-MM-dd').format(_selectedDate),
            mealTypeId: mealType.id!,
          );
          await provider.addEntry(newEntry);
        },
      ),
    );
  }
}
