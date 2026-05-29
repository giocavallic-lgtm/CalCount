import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/user_provider.dart';
import '../../models/user_profile.dart';
import '../home/home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  int _currentPage = 0;

  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();

  String _gender = 'Masculino';
  String _activityLevel = 'Moderado';
  String _goal = 'Perder Peso';
  int _planDays = 6;

  bool get _canContinue {
    switch (_currentPage) {
      case 0: return true;
      case 1: return _nameController.text.trim().isNotEmpty;
      case 2: return _ageController.text.isNotEmpty && _weightController.text.isNotEmpty && _heightController.text.isNotEmpty;
      default: return true;
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  void _next() {
    if (!_canContinue) return;
    if (_currentPage < 5) {
      _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    } else {
      _finish();
    }
  }

  Future<void> _finish() async {
    final provider = context.read<UserProvider>();
    final weight = double.tryParse(_weightController.text) ?? 0;
    final height = double.tryParse(_heightController.text) ?? 0;
    final age = int.tryParse(_ageController.text) ?? 0;

    if (weight <= 0 || height <= 0 || age <= 0) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Revisa los datos en la página 2')),
        );
      }
      return;
    }

    final bmr = UserProvider.calculateBMR(weight, height, age, _gender);
    final tdee = UserProvider.calculateTDEE(bmr, _activityLevel);
    final targets = UserProvider.calculateTargets(tdee: tdee, goal: _goal, planDays: _planDays);
    final now = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());

    final profile = UserProfile(
      name: _nameController.text.trim(),
      age: age,
      weight: weight,
      height: height,
      gender: _gender,
      activityLevel: _activityLevel,
      goal: _goal,
      targetCalories: targets['targetCalories']!,
      targetProtein: targets['targetProtein']!,
      targetCarbs: targets['targetCarbs']!,
      targetFat: targets['targetFat']!,
      targetSugar: targets['targetSugar']!,
      planDays: _planDays,
      cheatCalories: targets['cheatCalories']!,
      createdAt: now,
      updatedAt: now,
    );

    await provider.saveProfile(profile);
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (i) => setState(() => _currentPage = i),
                children: [
                  _buildWelcomePage(theme),
                  _buildPersonalPage(theme),
                  _buildBodyPage(theme),
                  _buildGoalPage(theme),
                  _buildPlanPage(theme),
                  _buildSummaryPage(theme),
                ],
              ),
            ),
            _buildBottomBar(theme),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomePage(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('🥗', style: TextStyle(fontSize: 80)),
          const SizedBox(height: 24),
          Text('Bienvenido a CalCount', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Text(
            'Vamos a configurar tu perfil para calcular tus objetivos nutricionales personalizados.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          Text(
            'Tus datos se guardan solo en tu dispositivo.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalPage(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('¿Cómo te llamas?', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Nombre', prefixIcon: Icon(Icons.person)),
            textCapitalization: TextCapitalization.words,
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
    );
  }

  Widget _buildBodyPage(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Tus datos físicos', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          TextField(
            controller: _ageController,
            decoration: const InputDecoration(labelText: 'Edad', prefixIcon: Icon(Icons.cake), suffixText: 'años'),
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _weightController,
            decoration: const InputDecoration(labelText: 'Peso', prefixIcon: Icon(Icons.monitor_weight), suffixText: 'kg'),
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _heightController,
            decoration: const InputDecoration(labelText: 'Altura', prefixIcon: Icon(Icons.height), suffixText: 'cm'),
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _gender,
            decoration: const InputDecoration(labelText: 'Género', prefixIcon: Icon(Icons.wc)),
            items: ['Masculino', 'Femenino', 'Otro'].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
            onChanged: (v) => setState(() => _gender = v!),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalPage(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Tu objetivo', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          _GoalOption(
            icon: '🔥',
            title: 'Perder Peso',
            desc: 'Déficit calórico controlado para bajar de peso',
            selected: _goal == 'Perder Peso',
            onTap: () => setState(() => _goal = 'Perder Peso'),
          ),
          const SizedBox(height: 12),
          _GoalOption(
            icon: '💪',
            title: 'Ganar Músculo',
            desc: 'Superávit calórico para ganar masa muscular',
            selected: _goal == 'Ganar Músculo',
            onTap: () => setState(() => _goal = 'Ganar Músculo'),
          ),
          const SizedBox(height: 12),
          _GoalOption(
            icon: '⚖️',
            title: 'Mantener',
            desc: 'Mantener tu peso actual de forma equilibrada',
            selected: _goal == 'Mantener',
            onTap: () => setState(() => _goal = 'Mantener'),
          ),
          const SizedBox(height: 16),
          Text('Nivel de actividad', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _activityLevel,
            items: [
              'Sedentario', 'Ligero', 'Moderado', 'Activo', 'Muy Activo'
            ].map((a) => DropdownMenuItem(value: a, child: Text(a))).toList(),
            onChanged: (v) => setState(() => _activityLevel = v!),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanPage(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Tu plan semanal', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Text(
            '¿Cuántos días a la semana quieres seguir tu plan?',
            style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton.filled(
                onPressed: _planDays > 1 ? () => setState(() => _planDays--) : null,
                icon: const Icon(Icons.remove),
              ),
              const SizedBox(width: 24),
              Text('$_planDays / 7 días', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(width: 24),
              IconButton.filled(
                onPressed: _planDays < 7 ? () => setState(() => _planDays++) : null,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('💡 Cómo funciona:', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Text(
                    'Los días de "descanso" tendrán un límite calórico más alto, '
                    'y los otros días se ajustarán para compensar. '
                    'Así puedes tener un día más flexible sin perder el control.',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryPage(ThemeData theme) {
    final weight = double.tryParse(_weightController.text) ?? 0;
    final height = double.tryParse(_heightController.text) ?? 0;
    final age = int.tryParse(_ageController.text) ?? 0;
    final bmr = UserProvider.calculateBMR(weight, height, age, _gender);
    final tdee = UserProvider.calculateTDEE(bmr, _activityLevel);
    final targets = UserProvider.calculateTargets(tdee: tdee, goal: _goal, planDays: _planDays);

    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Resumen', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          _SummaryRow(label: 'Objetivo', value: _goal),
          _SummaryRow(label: 'Calorías diarias', value: '${targets['targetCalories']!.toInt()} kcal'),
          _SummaryRow(label: 'Proteína', value: '${targets['targetProtein']!.toInt()}g'),
          _SummaryRow(label: 'Carbohidratos', value: '${targets['targetCarbs']!.toInt()}g'),
          _SummaryRow(label: 'Grasas', value: '${targets['targetFat']!.toInt()}g'),
          _SummaryRow(label: 'Azúcar máx.', value: '${targets['targetSugar']!.toInt()}g'),
          _SummaryRow(label: 'Plan', value: '$_planDays días'),
          if (_planDays < 7)
            _SummaryRow(label: 'Día flexible', value: '${targets['cheatCalories']!.toInt()} kcal'),
          const SizedBox(height: 24),
          Text('¡Puedes ajustar todo esto después desde Ajustes!',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }

  Widget _buildBottomBar(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          if (_currentPage > 0)
            TextButton(
              onPressed: () => _pageController.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut),
              child: const Text('Atrás'),
            ),
          const Spacer(),
          FilledButton(
            onPressed: _next,
            child: Text(_currentPage < 5 ? 'Siguiente' : '¡Comenzar!'),
          ),
        ],
      ),
    );
  }
}

class _GoalOption extends StatelessWidget {
  final String icon;
  final String title;
  final String desc;
  final bool selected;
  final VoidCallback onTap;

  const _GoalOption({required this.icon, required this.title, required this.desc, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: selected ? theme.colorScheme.primaryContainer : null,
      child: ListTile(
        leading: Text(icon, style: const TextStyle(fontSize: 32)),
        title: Text(title, style: TextStyle(fontWeight: selected ? FontWeight.bold : null)),
        subtitle: Text(desc),
        trailing: selected ? Icon(Icons.check_circle, color: theme.colorScheme.primary) : null,
        onTap: onTap,
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  const _SummaryRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
