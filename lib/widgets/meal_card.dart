import 'package:flutter/material.dart';
import '../models/meal_type.dart';
import '../models/meal_entry.dart';

class MealCard extends StatelessWidget {
  final MealType mealType;
  final List<MealEntry> entries;
  final double totalCalories;
  final double totalProtein;
  final double totalCarbs;
  final double totalFat;
  final Color color;
  final VoidCallback onAdd;
  final void Function(MealEntry) onTap;
  final void Function(MealEntry) onDuplicate;

  const MealCard({
    super.key,
    required this.mealType,
    required this.entries,
    required this.totalCalories,
    required this.totalProtein,
    required this.totalCarbs,
    required this.totalFat,
    required this.color,
    required this.onAdd,
    required this.onTap,
    required this.onDuplicate,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 4,
                  height: 24,
                  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
                ),
                const SizedBox(width: 8),
                Text(mealType.icon, style: const TextStyle(fontSize: 20)),
                const SizedBox(width: 8),
                Text(mealType.name, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                const Spacer(),
                Text('${totalCalories.toInt()} kcal',
                  style: TextStyle(fontWeight: FontWeight.bold, color: color)),
              ],
            ),
            if (entries.isNotEmpty) ...[
              const SizedBox(height: 8),
              ...entries.map((e) => _MealEntryTile(
                entry: e,
                onTap: () => onTap(e),
                onDuplicate: () => onDuplicate(e),
                color: color,
              )),
            ],
            const SizedBox(height: 8),
            if (entries.any((e) => e.protein > 0 || e.carbs > 0 || e.fat > 0))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'P: ${totalProtein.toStringAsFixed(0)}g · C: ${totalCarbs.toStringAsFixed(0)}g · G: ${totalFat.toStringAsFixed(0)}g',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.add, size: 18),
                label: Text('Añadir ${entries.isEmpty ? mealType.name : 'más'}',
                  style: const TextStyle(fontSize: 13)),
                onPressed: onAdd,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  side: BorderSide(color: color.withValues(alpha: 0.3)),
                  foregroundColor: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MealEntryTile extends StatelessWidget {
  final MealEntry entry;
  final VoidCallback onTap;
  final VoidCallback onDuplicate;
  final Color color;

  const _MealEntryTile({
    required this.entry,
    required this.onTap,
    required this.onDuplicate,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
        child: Row(
          children: [
            const Icon(Icons.restaurant, size: 16),
            const SizedBox(width: 8),
            Expanded(
              child: Text(entry.foodName, style: const TextStyle(fontSize: 14)),
            ),
            Text('${entry.calories.toInt()} kcal',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: color)),
            const SizedBox(width: 4),
            InkWell(
              onTap: onDuplicate,
              child: const Icon(Icons.copy, size: 16, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
