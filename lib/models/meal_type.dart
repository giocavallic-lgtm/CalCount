class MealType {
  final int? id;
  final String name;
  final int orderIndex;
  final String defaultTime;
  final String icon;

  MealType({
    this.id,
    required this.name,
    required this.orderIndex,
    required this.defaultTime,
    required this.icon,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'orderIndex': orderIndex,
        'defaultTime': defaultTime,
        'icon': icon,
      };

  factory MealType.fromMap(Map<String, dynamic> map) => MealType(
        id: map['id'] as int?,
        name: map['name'] as String,
        orderIndex: map['orderIndex'] as int,
        defaultTime: map['defaultTime'] as String,
        icon: map['icon'] as String,
      );

  static List<MealType> defaults() => [
        MealType(name: 'Desayuno', orderIndex: 1, defaultTime: '07:00', icon: '🌅'),
        MealType(name: 'Media Mañana', orderIndex: 2, defaultTime: '10:30', icon: '🍎'),
        MealType(name: 'Almuerzo', orderIndex: 3, defaultTime: '13:00', icon: '🍽️'),
        MealType(name: 'Merienda', orderIndex: 4, defaultTime: '17:00', icon: '☕'),
        MealType(name: 'Cena', orderIndex: 5, defaultTime: '20:30', icon: '🌙'),
      ];
}
