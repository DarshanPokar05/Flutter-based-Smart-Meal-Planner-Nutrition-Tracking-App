import 'package:hive/hive.dart';

part 'meal.g.dart';

@HiveType(typeId: 0)
class Meal extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String mealType; // Breakfast, Lunch, Dinner, Snacks

  @HiveField(2)
  String foodName;

  @HiveField(3)
  double quantity; // in grams or pieces

  @HiveField(4)
  double calories;

  @HiveField(5)
  double protein;

  @HiveField(6)
  double carbs;

  @HiveField(7)
  double fats;

  @HiveField(8)
  DateTime date;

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
}

@HiveType(typeId: 1)
class NutritionGoal extends HiveObject {
  @HiveField(0)
  double targetCalories;

  @HiveField(1)
  double targetProtein;

  @HiveField(2)
  double targetCarbs;

  @HiveField(3)
  double targetFats;

  NutritionGoal({
    this.targetCalories = 2000,
    this.targetProtein = 50,
    this.targetCarbs = 250,
    this.targetFats = 65,
  });
}
