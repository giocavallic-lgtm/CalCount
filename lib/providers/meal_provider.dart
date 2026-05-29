import 'package:flutter/material.dart';
import '../models/meal_entry.dart';
import '../models/meal_type.dart';
import '../services/database_service.dart';

class MealProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();
  List<MealEntry> _entries = [];
  List<MealType> _mealTypes = [];
  String _selectedDate = '';
  bool _isLoading = false;

  List<MealEntry> get entries => _entries;
  List<MealType> get mealTypes => _mealTypes;
  String get selectedDate => _selectedDate;
  bool get isLoading => _isLoading;

  Future<void> loadMealTypes() async {
    _mealTypes = await _db.getMealTypes();
    notifyListeners();
  }

  Future<void> loadMealsForDate(String date) async {
    _isLoading = true;
    _selectedDate = date;
    notifyListeners();
    _entries = await _db.getMealsForDate(date);
    _isLoading = false;
    notifyListeners();
  }

  List<MealEntry> getMealsForType(int mealTypeId) {
    return _entries.where((e) => e.mealTypeId == mealTypeId).toList();
  }

  Map<String, double> getMacrosForType(int mealTypeId) {
    final meals = getMealsForType(mealTypeId);
    return {
      'calories': meals.fold(0.0, (s, e) => s + e.calories),
      'protein': meals.fold(0.0, (s, e) => s + e.protein),
      'carbs': meals.fold(0.0, (s, e) => s + e.carbs),
      'fat': meals.fold(0.0, (s, e) => s + e.fat),
      'sugar': meals.fold(0.0, (s, e) => s + e.sugar),
    };
  }

  Map<String, double> get totalMacros {
    return {
      'calories': _entries.fold(0.0, (s, e) => s + e.calories),
      'protein': _entries.fold(0.0, (s, e) => s + e.protein),
      'carbs': _entries.fold(0.0, (s, e) => s + e.carbs),
      'fat': _entries.fold(0.0, (s, e) => s + e.fat),
      'sugar': _entries.fold(0.0, (s, e) => s + e.sugar),
    };
  }

  Future<void> addEntry(MealEntry entry) async {
    await _db.insertMealEntry(entry);
    _entries.add(entry);
    notifyListeners();
  }

  Future<void> updateEntry(MealEntry entry) async {
    await _db.updateMealEntry(entry);
    final index = _entries.indexWhere((e) => e.id == entry.id);
    if (index >= 0) {
      _entries[index] = entry;
    }
    notifyListeners();
  }

  Future<void> deleteEntry(String id) async {
    await _db.deleteMealEntry(id);
    _entries.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  Future<void> addToFavorites(MealEntry entry) async {
    await _db.addFavoriteFromEntry(entry);
  }

  Future<List<MealEntry>> getFavorites() async {
    return await _db.getFavoriteMeals();
  }

  Future<Map<String, double>> getMacrosForDate(String date) async {
    return await _db.getTotalMacrosForDate(date);
  }

  Future<List<Map<String, dynamic>>> getWeeklySummary(String start, String end) async {
    return await _db.getWeeklySummary(start, end);
  }

  void updateDate(String date) {
    _selectedDate = date;
    loadMealsForDate(date);
  }
}
