class UserProfile {
  final int? id;
  final String name;
  final int age;
  final double weight;
  final double height;
  final String gender;
  final String activityLevel;
  final String goal;
  final double targetCalories;
  final double targetProtein;
  final double targetCarbs;
  final double targetFat;
  final double targetSugar;
  final int planDays;
  final double cheatCalories;
  final String createdAt;
  final String updatedAt;

  UserProfile({
    this.id,
    required this.name,
    required this.age,
    required this.weight,
    required this.height,
    required this.gender,
    required this.activityLevel,
    required this.goal,
    required this.targetCalories,
    required this.targetProtein,
    required this.targetCarbs,
    required this.targetFat,
    required this.targetSugar,
    required this.planDays,
    required this.cheatCalories,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'age': age,
        'weight': weight,
        'height': height,
        'gender': gender,
        'activityLevel': activityLevel,
        'goal': goal,
        'targetCalories': targetCalories,
        'targetProtein': targetProtein,
        'targetCarbs': targetCarbs,
        'targetFat': targetFat,
        'targetSugar': targetSugar,
        'planDays': planDays,
        'cheatCalories': cheatCalories,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };

  factory UserProfile.fromMap(Map<String, dynamic> map) => UserProfile(
        id: map['id'] as int?,
        name: map['name'] as String,
        age: map['age'] as int,
        weight: map['weight'] as double,
        height: map['height'] as double,
        gender: map['gender'] as String,
        activityLevel: map['activityLevel'] as String,
        goal: map['goal'] as String,
        targetCalories: map['targetCalories'] as double,
        targetProtein: map['targetProtein'] as double,
        targetCarbs: map['targetCarbs'] as double,
        targetFat: map['targetFat'] as double,
        targetSugar: map['targetSugar'] as double,
        planDays: map['planDays'] as int,
        cheatCalories: map['cheatCalories'] as double,
        createdAt: map['createdAt'] as String,
        updatedAt: map['updatedAt'] as String,
      );

  UserProfile copyWith({
    int? id,
    String? name,
    int? age,
    double? weight,
    double? height,
    String? gender,
    String? activityLevel,
    String? goal,
    double? targetCalories,
    double? targetProtein,
    double? targetCarbs,
    double? targetFat,
    double? targetSugar,
    int? planDays,
    double? cheatCalories,
    String? createdAt,
    String? updatedAt,
  }) =>
      UserProfile(
        id: id ?? this.id,
        name: name ?? this.name,
        age: age ?? this.age,
        weight: weight ?? this.weight,
        height: height ?? this.height,
        gender: gender ?? this.gender,
        activityLevel: activityLevel ?? this.activityLevel,
        goal: goal ?? this.goal,
        targetCalories: targetCalories ?? this.targetCalories,
        targetProtein: targetProtein ?? this.targetProtein,
        targetCarbs: targetCarbs ?? this.targetCarbs,
        targetFat: targetFat ?? this.targetFat,
        targetSugar: targetSugar ?? this.targetSugar,
        planDays: planDays ?? this.planDays,
        cheatCalories: cheatCalories ?? this.cheatCalories,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}
