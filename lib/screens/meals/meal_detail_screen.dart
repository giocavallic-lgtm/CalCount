import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/meal_provider.dart';
import 'add_meal_screen.dart';

class MealDetailScreen extends StatelessWidget {
  final String entryId;

  const MealDetailScreen({super.key, required this.entryId});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MealProvider>();
    final entry = provider.entries.where((e) => e.id == entryId).firstOrNull;

    if (entry == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Comida')),
        body: const Center(child: Text('Comida no encontrada')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(entry.foodName),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final mealType = provider.mealTypes.firstWhere(
                (mt) => mt.id == entry.mealTypeId,
              );
              final result = await Navigator.of(context).push<bool>(
                MaterialPageRoute(
                  builder: (_) => AddMealScreen(
                    date: DateTime.parse(entry.date),
                    mealType: mealType,
                    editEntry: entry,
                  ),
                ),
              );
              if (result == true && context.mounted) {
                Navigator.of(context).pop(true);
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Eliminar comida'),
                  content: Text('¿Eliminar "${entry.foodName}"?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
                    FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Eliminar')),
                  ],
                ),
              );
              if (confirm == true) {
                await context.read<MealProvider>().deleteEntry(entry.id);
                if (context.mounted) Navigator.of(context).pop(true);
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (entry.imagePath != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                File(entry.imagePath!),
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
            const SizedBox(height: 16),
          ],
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _MacroRow(icon: Icons.local_fire_department, label: 'Calorías', value: '${entry.calories.toInt()} kcal', color: Colors.orange),
                  const Divider(),
                  _MacroRow(icon: Icons.fitness_center, label: 'Proteína', value: '${entry.protein.toStringAsFixed(1)}g', color: const Color(0xFF42A5F5)),
                  const Divider(),
                  _MacroRow(icon: Icons.grain, label: 'Carbohidratos', value: '${entry.carbs.toStringAsFixed(1)}g', color: const Color(0xFFEF5350)),
                  const Divider(),
                  _MacroRow(icon: Icons.water_drop, label: 'Grasas', value: '${entry.fat.toStringAsFixed(1)}g', color: const Color(0xFFFFCA28)),
                  const Divider(),
                  _MacroRow(icon: Icons.science, label: 'Azúcar', value: '${entry.sugar.toStringAsFixed(1)}g', color: const Color(0xFFAB47BC)),
                  if (entry.fiber > 0) ...[
                    const Divider(),
                    _MacroRow(icon: Icons.grass, label: 'Fibra', value: '${entry.fiber.toStringAsFixed(1)}g', color: Colors.green),
                  ],
                ],
              ),
            ),
          ),
          if (entry.servingSize != null) ...[
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.straighten),
                title: const Text('Porción'),
                subtitle: Text(entry.servingSize!),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.calendar_today),
              title: Text(entry.date),
              subtitle: Text('Registrado el ${entry.createdAt}'),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            icon: const Icon(Icons.favorite_border),
            label: const Text('Guardar como favorita'),
            onPressed: () async {
              await context.read<MealProvider>().addToFavorites(entry);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Guardada en favoritas')),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}

class _MacroRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _MacroRow({required this.icon, required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Text(label, style: const TextStyle(fontSize: 16)),
          const Spacer(),
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}
