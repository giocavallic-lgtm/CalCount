import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../services/database_service.dart';

class UserProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();
  UserProfile? _profile;
  bool _isLoading = false;

  UserProfile? get profile => _profile;
  bool get isLoading => _isLoading;
  bool get isOnboarded => _profile != null;

  Future<void> loadProfile() async {
    _isLoading = true;
    notifyListeners();
    _profile = await _db.getUserProfile();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> saveProfile(UserProfile profile) async {
    _isLoading = true;
    notifyListeners();
    await _db.saveUserProfile(profile);
    _profile = profile;
    _isLoading = false;
    notifyListeners();
  }

  double get targetCalories {
    if (_profile == null) return 2000;
    return _profile!.targetCalories;
  }

  double get targetProtein => _profile?.targetProtein ?? 50;
  double get targetCarbs => _profile?.targetCarbs ?? 250;
  double get targetFat => _profile?.targetFat ?? 65;
  double get targetSugar => _profile?.targetSugar ?? 25;

  static double calculateBMR(double weight, double height, int age, String gender) {
    if (gender == 'Masculino') {
      return (10 * weight) + (6.25 * height) - (5 * age) + 5;
    }
    return (10 * weight) + (6.25 * height) - (5 * age) - 161;
  }

  static double calculateTDEE(double bmr, String activityLevel) {
    switch (activityLevel) {
      case 'Sedentario':
        return bmr * 1.2;
      case 'Ligero':
        return bmr * 1.375;
      case 'Moderado':
        return bmr * 1.55;
      case 'Activo':
        return bmr * 1.725;
      case 'Muy Activo':
        return bmr * 1.9;
      default:
        return bmr * 1.2;
    }
  }

  static Map<String, double> calculateTargets({
    required double tdee,
    required String goal,
    required int planDays,
  }) {
    double targetCalories;
    double cheatCalories = tdee;

    switch (goal) {
      case 'Perder Peso':
        targetCalories = tdee - 400;
        cheatCalories = tdee + 100;
        break;
      case 'Ganar Músculo':
        targetCalories = tdee + 350;
        cheatCalories = tdee + 500;
        break;
      default:
        targetCalories = tdee;
        cheatCalories = tdee;
    }

    if (planDays < 7 && planDays > 0) {
      final extraPerDay = (cheatCalories - targetCalories) / planDays;
      targetCalories -= extraPerDay;
    }

    final proteinRatio = goal == 'Ganar Músculo' ? 0.3 : (goal == 'Perder Peso' ? 0.35 : 0.25);
    final fatRatio = goal == 'Perder Peso' ? 0.25 : 0.25;

    return {
      'targetCalories': targetCalories,
      'targetProtein': (targetCalories * proteinRatio / 4),
      'targetCarbs': (targetCalories * (1 - proteinRatio - fatRatio) / 4),
      'targetFat': (targetCalories * fatRatio / 9),
      'targetSugar': 25,
      'cheatCalories': cheatCalories,
    };
  }
}
