class MealEntry {
  final String id;
  final String date;
  final int mealTypeId;
  final String foodName;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final double sugar;
  final double fiber;
  final String? servingSize;
  final String? imagePath;
  final bool isFavorite;
  final String createdAt;

  MealEntry({
    required this.id,
    required this.date,
    required this.mealTypeId,
    required this.foodName,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.sugar,
    this.fiber = 0,
    this.servingSize,
    this.imagePath,
    this.isFavorite = false,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'date': date,
        'mealTypeId': mealTypeId,
        'foodName': foodName,
        'calories': calories,
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
        'sugar': sugar,
        'fiber': fiber,
        'servingSize': servingSize,
        'imagePath': imagePath,
        'isFavorite': isFavorite ? 1 : 0,
        'createdAt': createdAt,
      };

  factory MealEntry.fromMap(Map<String, dynamic> map) => MealEntry(
        id: map['id'] as String,
        date: map['date'] as String,
        mealTypeId: map['mealTypeId'] as int,
        foodName: map['foodName'] as String,
        calories: (map['calories'] as num).toDouble(),
        protein: (map['protein'] as num).toDouble(),
        carbs: (map['carbs'] as num).toDouble(),
        fat: (map['fat'] as num).toDouble(),
        sugar: (map['sugar'] as num).toDouble(),
        fiber: (map['fiber'] as num).toDouble(),
        servingSize: map['servingSize'] as String?,
        imagePath: map['imagePath'] as String?,
        isFavorite: map['isFavorite'] == 1,
        createdAt: map['createdAt'] as String,
      );

  MealEntry copyWith({
    String? id,
    String? date,
    int? mealTypeId,
    String? foodName,
    double? calories,
    double? protein,
    double? carbs,
    double? fat,
    double? sugar,
    double? fiber,
    String? servingSize,
    String? imagePath,
    bool? isFavorite,
    String? createdAt,
  }) =>
      MealEntry(
        id: id ?? this.id,
        date: date ?? this.date,
        mealTypeId: mealTypeId ?? this.mealTypeId,
        foodName: foodName ?? this.foodName,
        calories: calories ?? this.calories,
        protein: protein ?? this.protein,
        carbs: carbs ?? this.carbs,
        fat: fat ?? this.fat,
        sugar: sugar ?? this.sugar,
        fiber: fiber ?? this.fiber,
        servingSize: servingSize ?? this.servingSize,
        imagePath: imagePath ?? this.imagePath,
        isFavorite: isFavorite ?? this.isFavorite,
        createdAt: createdAt ?? this.createdAt,
      );

  Map<String, dynamic> toFavoriteMap() => {
        'id': id,
        'name': foodName,
        'foodName': foodName,
        'calories': calories,
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
        'sugar': sugar,
        'fiber': fiber,
        'servingSize': servingSize,
        'createdAt': createdAt,
      };
}
