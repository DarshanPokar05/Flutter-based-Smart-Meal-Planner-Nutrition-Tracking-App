import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/meal.dart';

class MealProvider extends ChangeNotifier {
  List<Meal> _meals = [];
  NutritionGoal _goal = NutritionGoal();
  List<Map<String, dynamic>> _weeklyData = [];
  DateTime _selectedDate = DateTime.now();
  int _userId = 0;
  bool _isLoading = false;

  DateTime get selectedDate => _selectedDate;
  List<Meal> get todayMeals => _meals;
  NutritionGoal get goal => _goal;
  List<Map<String, dynamic>> get weeklyData => _weeklyData;
  bool get isLoading => _isLoading;

  // Called after login to load this user's data
  Future<void> init(int userId) async {
    _userId = userId;
    _selectedDate = DateTime.now();
    _meals = [];
    _goal = NutritionGoal();
    await _loadAll();
  }

  Future<void> _loadAll() async {
    _isLoading = true;
    notifyListeners();

    _meals = await DBHelper.getMealsForDate(_userId, _selectedDate);
    final savedGoal = await DBHelper.getGoal(_userId);
    if (savedGoal != null) _goal = savedGoal;
    await _loadWeeklyData();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _loadWeeklyData() async {
    final data = <Map<String, dynamic>>[];
    final today = DateTime.now();
    for (int i = 6; i >= 0; i--) {
      final day = today.subtract(Duration(days: i));
      final meals = await DBHelper.getMealsForDate(_userId, day);
      final cal = meals.fold(0.0, (s, m) => s + m.calories);
      data.add({'date': day, 'calories': cal});
    }
    _weeklyData = data;
  }

  void setSelectedDate(DateTime date) {
    _selectedDate = date;
    _loadMealsForDate();
  }

  Future<void> _loadMealsForDate() async {
    _meals = await DBHelper.getMealsForDate(_userId, _selectedDate);
    notifyListeners();
  }

  Future<void> addMeal(Meal meal) async {
    await DBHelper.insertMeal(meal, _userId);
    await _loadMealsForDate();
    await _loadWeeklyData();
    notifyListeners();
  }

  Future<void> deleteMeal(String id) async {
    await DBHelper.deleteMeal(id, _userId);
    await _loadMealsForDate();
    await _loadWeeklyData();
    notifyListeners();
  }

  Map<String, double> get todayTotals {
    double cal = 0, p = 0, c = 0, f = 0;
    for (final m in _meals) {
      cal += m.calories;
      p += m.protein;
      c += m.carbs;
      f += m.fats;
    }
    return {'calories': cal, 'protein': p, 'carbs': c, 'fats': f};
  }

  Future<void> saveGoal(NutritionGoal goal) async {
    _goal = goal;
    await DBHelper.saveGoal(_userId, goal);
    notifyListeners();
  }

  // Calorie status helper
  String get calorieStatus {
    final consumed = todayTotals['calories']!;
    final target = _goal.targetCalories;
    if (consumed < target * 0.8) return 'under';
    if (consumed > target) return 'over';
    return 'on_track';
  }

  // Reset when user logs out
  void reset() {
    _meals = [];
    _goal = NutritionGoal();
    _weeklyData = [];
    _userId = 0;
    _selectedDate = DateTime.now();
    notifyListeners();
  }
}
