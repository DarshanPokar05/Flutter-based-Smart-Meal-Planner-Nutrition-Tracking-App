// Clean model classes — works on ALL platforms (web, Android, iOS, desktop)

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

  Map<String, dynamic> toJson() => {
        'id': id,
        'mealType': mealType,
        'foodName': foodName,
        'quantity': quantity,
        'calories': calories,
        'protein': protein,
        'carbs': carbs,
        'fats': fats,
        'date': date.toIso8601String(),
      };

  factory Meal.fromJson(Map<String, dynamic> json) => Meal(
        id: json['id'] as String,
        mealType: json['mealType'] as String,
        foodName: json['foodName'] as String,
        quantity: (json['quantity'] as num).toDouble(),
        calories: (json['calories'] as num).toDouble(),
        protein: (json['protein'] as num).toDouble(),
        carbs: (json['carbs'] as num).toDouble(),
        fats: (json['fats'] as num).toDouble(),
        date: DateTime.parse(json['date'] as String),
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

  Map<String, dynamic> toJson() => {
        'targetCalories': targetCalories,
        'targetProtein': targetProtein,
        'targetCarbs': targetCarbs,
        'targetFats': targetFats,
      };

  factory NutritionGoal.fromJson(Map<String, dynamic> json) => NutritionGoal(
        targetCalories: (json['targetCalories'] as num).toDouble(),
        targetProtein: (json['targetProtein'] as num).toDouble(),
        targetCarbs: (json['targetCarbs'] as num).toDouble(),
        targetFats: (json['targetFats'] as num).toDouble(),
      );
}

class AppUser {
  final int id;
  final String username;
  AppUser({required this.id, required this.username});
}
