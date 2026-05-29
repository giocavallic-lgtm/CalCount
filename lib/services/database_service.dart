import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../models/user_profile.dart';
import '../models/meal_type.dart';
import '../models/meal_entry.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = join(dir.path, 'calcount.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createTables,
    );
  }

  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE user_profiles (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        age INTEGER NOT NULL,
        weight REAL NOT NULL,
        height REAL NOT NULL,
        gender TEXT NOT NULL,
        activityLevel TEXT NOT NULL,
        goal TEXT NOT NULL,
        targetCalories REAL NOT NULL,
        targetProtein REAL NOT NULL,
        targetCarbs REAL NOT NULL,
        targetFat REAL NOT NULL,
        targetSugar REAL NOT NULL,
        planDays INTEGER NOT NULL DEFAULT 6,
        cheatCalories REAL NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE meal_types (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        orderIndex INTEGER NOT NULL,
        defaultTime TEXT NOT NULL,
        icon TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE meal_entries (
        id TEXT PRIMARY KEY,
        date TEXT NOT NULL,
        mealTypeId INTEGER NOT NULL,
        foodName TEXT NOT NULL,
        calories REAL NOT NULL,
        protein REAL NOT NULL DEFAULT 0,
        carbs REAL NOT NULL DEFAULT 0,
        fat REAL NOT NULL DEFAULT 0,
        sugar REAL NOT NULL DEFAULT 0,
        fiber REAL NOT NULL DEFAULT 0,
        servingSize TEXT,
        imagePath TEXT,
        isFavorite INTEGER NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL,
        FOREIGN KEY (mealTypeId) REFERENCES meal_types(id)
      )
    ''');
    await db.execute('''
      CREATE TABLE favorite_meals (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        foodName TEXT NOT NULL,
        calories REAL NOT NULL,
        protein REAL NOT NULL DEFAULT 0,
        carbs REAL NOT NULL DEFAULT 0,
        fat REAL NOT NULL DEFAULT 0,
        sugar REAL NOT NULL DEFAULT 0,
        fiber REAL NOT NULL DEFAULT 0,
        servingSize TEXT,
        createdAt TEXT NOT NULL
      )
    ''');

    final defaults = MealType.defaults();
    for (final mt in defaults) {
      await db.insert('meal_types', mt.toMap());
    }
  }

  Future<UserProfile?> getUserProfile() async {
    final db = await database;
    final maps = await db.query('user_profiles', limit: 1);
    if (maps.isEmpty) return null;
    return UserProfile.fromMap(maps.first);
  }

  Future<int> saveUserProfile(UserProfile profile) async {
    final db = await database;
    final existing = await getUserProfile();
    if (existing != null) {
      return await db.update(
        'user_profiles',
        profile.copyWith(id: existing.id).toMap(),
        where: 'id = ?',
        whereArgs: [existing.id],
      );
    }
    return await db.insert('user_profiles', profile.toMap());
  }

  Future<List<MealType>> getMealTypes() async {
    final db = await database;
    final maps = await db.query('meal_types', orderBy: 'orderIndex ASC');
    return maps.map((m) => MealType.fromMap(m)).toList();
  }

  Future<List<MealEntry>> getMealsForDate(String date) async {
    final db = await database;
    final maps = await db.query(
      'meal_entries',
      where: 'date = ?',
      whereArgs: [date],
      orderBy: 'mealTypeId ASC, createdAt ASC',
    );
    return maps.map((m) => MealEntry.fromMap(m)).toList();
  }

  Future<List<MealEntry>> getMealsForMealType(String date, int mealTypeId) async {
    final db = await database;
    final maps = await db.query(
      'meal_entries',
      where: 'date = ? AND mealTypeId = ?',
      whereArgs: [date, mealTypeId],
    );
    return maps.map((m) => MealEntry.fromMap(m)).toList();
  }

  Future<List<MealEntry>> getMealsForRange(String startDate, String endDate) async {
    final db = await database;
    final maps = await db.query(
      'meal_entries',
      where: 'date BETWEEN ? AND ?',
      whereArgs: [startDate, endDate],
      orderBy: 'date ASC, mealTypeId ASC',
    );
    return maps.map((m) => MealEntry.fromMap(m)).toList();
  }

  Future<double> getTotalCaloriesForDate(String date) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COALESCE(SUM(calories), 0) as total FROM meal_entries WHERE date = ?',
      [date],
    );
    return (result.first['total'] as num).toDouble();
  }

  Future<void> insertMealEntry(MealEntry entry) async {
    final db = await database;
    await db.insert('meal_entries', entry.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateMealEntry(MealEntry entry) async {
    final db = await database;
    await db.update(
      'meal_entries',
      entry.toMap(),
      where: 'id = ?',
      whereArgs: [entry.id],
    );
  }

  Future<void> deleteMealEntry(String id) async {
    final db = await database;
    await db.delete('meal_entries', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> addFavoriteFromEntry(MealEntry entry) async {
    final db = await database;
    await db.insert('favorite_meals', entry.toFavoriteMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<MealEntry>> getFavoriteMeals() async {
    final db = await database;
    final maps = await db.query('favorite_meals', orderBy: 'createdAt DESC');
    return maps.map((m) => MealEntry.fromMap({
      ...m,
      'date': '',
      'mealTypeId': 0,
      'isFavorite': 1,
      'imagePath': null,
    })).toList();
  }

  Future<void> deleteFavoriteMeal(String id) async {
    final db = await database;
    await db.delete('favorite_meals', where: 'id = ?', whereArgs: [id]);
  }

  Future<Map<String, double>> getTotalMacrosForDate(String date) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT 
        COALESCE(SUM(calories), 0) as calories,
        COALESCE(SUM(protein), 0) as protein,
        COALESCE(SUM(carbs), 0) as carbs,
        COALESCE(SUM(fat), 0) as fat,
        COALESCE(SUM(sugar), 0) as sugar,
        COALESCE(SUM(fiber), 0) as fiber
      FROM meal_entries WHERE date = ?
    ''', [date]);
    return {
      'calories': (result.first['calories'] as num).toDouble(),
      'protein': (result.first['protein'] as num).toDouble(),
      'carbs': (result.first['carbs'] as num).toDouble(),
      'fat': (result.first['fat'] as num).toDouble(),
      'sugar': (result.first['sugar'] as num).toDouble(),
      'fiber': (result.first['fiber'] as num).toDouble(),
    };
  }

  Future<List<Map<String, dynamic>>> getWeeklySummary(String startDate, String endDate) async {
    final db = await database;
    return await db.rawQuery('''
      SELECT date, SUM(calories) as calories, SUM(protein) as protein,
             SUM(carbs) as carbs, SUM(fat) as fat, SUM(sugar) as sugar
      FROM meal_entries
      WHERE date BETWEEN ? AND ?
      GROUP BY date
      ORDER BY date ASC
    ''', [startDate, endDate]);
  }
}
