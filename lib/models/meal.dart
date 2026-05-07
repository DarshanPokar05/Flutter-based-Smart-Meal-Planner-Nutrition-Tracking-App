// Clean model classes — no Hive, no code generation needed

class Meal {
  final String id;
  final String mealType;
  final String foodName;
  final double quantity;
  final double calories;
  final double protein;
  final double carbs;
  final double fats;
  final DateTime date;

  Meal({
    required this.id,
    required this.mealType,
    required this.foodName,
    required this.quantity,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
    required this.date,
  });

  Map<String, dynamic> toMap(int userId) => {
        'id': id,
        'user_id': userId,
        'meal_type': mealType,
        'food_name': foodName,
        'quantity': quantity,
        'calories': calories,
        'protein': protein,
        'carbs': carbs,
        'fats': fats,
        'date': date.toIso8601String(),
      };

  factory Meal.fromMap(Map<String, dynamic> map) => Meal(
        id: map['id'] as String,
        mealType: map['meal_type'] as String,
        foodName: map['food_name'] as String,
        quantity: (map['quantity'] as num).toDouble(),
        calories: (map['calories'] as num).toDouble(),
        protein: (map['protein'] as num).toDouble(),
        carbs: (map['carbs'] as num).toDouble(),
        fats: (map['fats'] as num).toDouble(),
        date: DateTime.parse(map['date'] as String),
      );
}

class NutritionGoal {
  double targetCalories;
  double targetProtein;
  double targetCarbs;
  double targetFats;

  NutritionGoal({
    this.targetCalories = 2000,
    this.targetProtein = 50,
    this.targetCarbs = 250,
    this.targetFats = 65,
  });

  factory NutritionGoal.fromMap(Map<String, dynamic> map) => NutritionGoal(
        targetCalories: (map['target_calories'] as num).toDouble(),
        targetProtein: (map['target_protein'] as num).toDouble(),
        targetCarbs: (map['target_carbs'] as num).toDouble(),
        targetFats: (map['target_fats'] as num).toDouble(),
      );

  Map<String, dynamic> toMap(int userId) => {
        'user_id': userId,
        'target_calories': targetCalories,
        'target_protein': targetProtein,
        'target_carbs': targetCarbs,
        'target_fats': targetFats,
      };
}

class AppUser {
  final int id;
  final String username;
  AppUser({required this.id, required this.username});
}
