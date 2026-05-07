import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/meal.dart';

class MealProvider extends ChangeNotifier {
  late Box<Meal> _mealBox;
  late Box<NutritionGoal> _goalBox;
  DateTime _selectedDate = DateTime.now();

  DateTime get selectedDate => _selectedDate;

  void init(Box<Meal> mealBox, Box<NutritionGoal> goalBox) {
    _mealBox = mealBox;
    _goalBox = goalBox;
  }

  // Get meals for a specific date
  List<Meal> getMealsForDate(DateTime date) {
    return _mealBox.values.where((meal) {
      return meal.date.year == date.year &&
          meal.date.month == date.month &&
          meal.date.day == date.day;
    }).toList();
  }

  List<Meal> get todayMeals => getMealsForDate(_selectedDate);

  void setSelectedDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  // Add a meal
  Future<void> addMeal(Meal meal) async {
    await _mealBox.put(meal.id, meal);
    await _mealBox.flush(); // ensure written to disk
    notifyListeners();
  }

  // Delete a meal
  Future<void> deleteMeal(String id) async {
    await _mealBox.delete(id);
    await _mealBox.flush(); // ensure written to disk
    notifyListeners();
  }

  // Get nutrition totals for selected date
  Map<String, double> getTotalsForDate(DateTime date) {
    final meals = getMealsForDate(date);
    double calories = 0, protein = 0, carbs = 0, fats = 0;
    for (final meal in meals) {
      calories += meal.calories;
      protein += meal.protein;
      carbs += meal.carbs;
      fats += meal.fats;
    }
    return {
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fats': fats,
    };
  }

  Map<String, double> get todayTotals => getTotalsForDate(_selectedDate);

  // Weekly data for analytics
  List<Map<String, dynamic>> getWeeklyData() {
    final List<Map<String, dynamic>> data = [];
    final today = DateTime.now();
    for (int i = 6; i >= 0; i--) {
      final day = today.subtract(Duration(days: i));
      final totals = getTotalsForDate(day);
      data.add({'date': day, 'calories': totals['calories']!});
    }
    return data;
  }

  // Returns 'under', 'on_track', or 'over'
  String get calorieStatus {
    final consumed = todayTotals['calories']!;
    final target = goal.targetCalories;
    if (consumed < target * 0.8) return 'under';
    if (consumed > target) return 'over';
    return 'on_track';
  }

  // Group today's meals by meal type
  Map<String, List<Meal>> get todayMealsByType {
    final grouped = <String, List<Meal>>{};
    for (final meal in todayMeals) {
      grouped.putIfAbsent(meal.mealType, () => []).add(meal);
    }
    return grouped;
  }

  // Goal management
  NutritionGoal get goal {
    if (_goalBox.isEmpty) {
      return NutritionGoal();
    }
    return _goalBox.getAt(0)!;
  }

  Future<void> saveGoal(NutritionGoal goal) async {
    if (_goalBox.isEmpty) {
      await _goalBox.add(goal);
    } else {
      await _goalBox.putAt(0, goal);
    }
    await _goalBox.flush(); // ensure written to disk
    notifyListeners();
  }

  // Search meals in database by name
  List<Meal> searchMeals(String query) {
    if (query.isEmpty) return [];
    return _mealBox.values
        .where((m) => m.foodName.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  // Filter meals by meal type
  List<Meal> getMealsByType(String type) {
    return _mealBox.values.where((m) => m.mealType == type).toList();
  }
}
