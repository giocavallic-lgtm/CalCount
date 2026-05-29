import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/user_provider.dart';
import '../onboarding/onboarding_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _caloriesController;
  late TextEditingController _proteinController;
  late TextEditingController _carbsController;
  late TextEditingController _fatController;
  late TextEditingController _sugarController;
  late TextEditingController _cheatCaloriesController;
  late TextEditingController _weightController;
  int _planDays = 6;
  String _goal = 'Perder Peso';

  @override
  void initState() {
    super.initState();
    final profile = context.read<UserProvider>().profile;
    _caloriesController = TextEditingController(text: profile?.targetCalories.toStringAsFixed(0) ?? '2000');
    _proteinController = TextEditingController(text: profile?.targetProtein.toStringAsFixed(0) ?? '50');
    _carbsController = TextEditingController(text: profile?.targetCarbs.toStringAsFixed(0) ?? '250');
    _fatController = TextEditingController(text: profile?.targetFat.toStringAsFixed(0) ?? '65');
    _sugarController = TextEditingController(text: profile?.targetSugar.toStringAsFixed(0) ?? '25');
    _cheatCaloriesController = TextEditingController(text: profile?.cheatCalories.toStringAsFixed(0) ?? '2500');
    _weightController = TextEditingController(text: profile?.weight.toStringAsFixed(1) ?? '70');
    _planDays = profile?.planDays ?? 6;
    _goal = profile?.goal ?? 'Perder Peso';
  }

  @override
  void dispose() {
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    _sugarController.dispose();
    _cheatCaloriesController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  void _save() {
    final provider = context.read<UserProvider>();
    final old = provider.profile;
    if (old == null) return;
    final now = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());

    final updated = old.copyWith(
      targetCalories: double.tryParse(_caloriesController.text) ?? old.targetCalories,
      targetProtein: double.tryParse(_proteinController.text) ?? old.targetProtein,
      targetCarbs: double.tryParse(_carbsController.text) ?? old.targetCarbs,
      targetFat: double.tryParse(_fatController.text) ?? old.targetFat,
      targetSugar: double.tryParse(_sugarController.text) ?? old.targetSugar,
      planDays: _planDays,
      cheatCalories: double.tryParse(_cheatCaloriesController.text) ?? old.cheatCalories,
      weight: double.tryParse(_weightController.text) ?? old.weight,
      goal: _goal,
      updatedAt: now,
    );

    provider.saveProfile(updated);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ajustes guardados')),
    );
    Navigator.of(context).pop();
  }

  void _resetOnboarding() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reiniciar configuración'),
        content: const Text('¿Volver a hacer las preguntas iniciales? Se borrarán tus datos actuales.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const OnboardingScreen()),
                (route) => false,
              );
            },
            child: const Text('Reiniciar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<UserProvider>();
    final profile = provider.profile;

    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (profile != null) ...[
            Card(
              child: ListTile(
                leading: CircleAvatar(child: Text(profile.name[0].toUpperCase())),
                title: Text(profile.name),
                subtitle: Text('${profile.age} años · ${profile.goal}'),
              ),
            ),
            const SizedBox(height: 16),
          ],
          Text('Objetivos diarios', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          TextFormField(
            controller: _caloriesController,
            decoration: const InputDecoration(labelText: 'Calorías objetivo', suffixText: 'kcal', prefixIcon: Icon(Icons.local_fire_department)),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: TextFormField(
                controller: _proteinController,
                decoration: const InputDecoration(labelText: 'Proteína', suffixText: 'g'),
                keyboardType: TextInputType.number,
              )),
              const SizedBox(width: 12),
              Expanded(child: TextFormField(
                controller: _carbsController,
                decoration: const InputDecoration(labelText: 'Carbs', suffixText: 'g'),
                keyboardType: TextInputType.number,
              )),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: TextFormField(
                controller: _fatController,
                decoration: const InputDecoration(labelText: 'Grasas', suffixText: 'g'),
                keyboardType: TextInputType.number,
              )),
              const SizedBox(width: 12),
              Expanded(child: TextFormField(
                controller: _sugarController,
                decoration: const InputDecoration(labelText: 'Azúcar', suffixText: 'g'),
                keyboardType: TextInputType.number,
              )),
            ],
          ),
          const SizedBox(height: 16),
          Text('Plan semanal', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _goal,
            decoration: const InputDecoration(labelText: 'Objetivo', prefixIcon: Icon(Icons.flag)),
            items: ['Perder Peso', 'Ganar Músculo', 'Mantener'].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
            onChanged: (v) => setState(() => _goal = v!),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _weightController,
            decoration: const InputDecoration(labelText: 'Peso actual', suffixText: 'kg', prefixIcon: Icon(Icons.monitor_weight)),
            keyboardType: TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Text('Días de plan:'),
              const Spacer(),
              IconButton.filled(
                onPressed: _planDays > 1 ? () => setState(() => _planDays--) : null,
                icon: const Icon(Icons.remove),
              ),
              const SizedBox(width: 12),
              Text('$_planDays / 7', style: theme.textTheme.titleMedium),
              const SizedBox(width: 12),
              IconButton.filled(
                onPressed: _planDays < 7 ? () => setState(() => _planDays++) : null,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          if (_planDays < 7) ...[
            const SizedBox(height: 12),
            TextFormField(
              controller: _cheatCaloriesController,
              decoration: const InputDecoration(labelText: 'Calorías día flexible', suffixText: 'kcal', prefixIcon: Icon(Icons.celebration)),
              keyboardType: TextInputType.number,
            ),
          ],
          const SizedBox(height: 24),
          FilledButton.icon(
            icon: const Icon(Icons.save),
            label: const Text('Guardar ajustes'),
            onPressed: _save,
          ),
          const SizedBox(height: 32),
          OutlinedButton.icon(
            icon: const Icon(Icons.refresh),
            label: const Text('Rehacer configuración inicial'),
            onPressed: _resetOnboarding,
          ),
          const SizedBox(height: 16),
          Text('CalCount v1.0.0 · Todos los datos se almacenan localmente',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
