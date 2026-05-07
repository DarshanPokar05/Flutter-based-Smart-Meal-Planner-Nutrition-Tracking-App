import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/meal.dart';

// Storage helper using SharedPreferences + JSON
// Works on Android, iOS, Web, Windows, macOS, Linux
class DBHelper {
  // ─── User operations ──────────────────────────────────────────────────────

  static Future<List<Map<String, dynamic>>> _getUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('users') ?? '[]';
    final list = jsonDecode(raw) as List<dynamic>;
    return list.cast<Map<String, dynamic>>();
  }

  static Future<void> _saveUsers(List<Map<String, dynamic>> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('users', jsonEncode(users));
  }

  // Returns user id on success, null if username already taken
  static Future<int?> registerUser(String username, String password) async {
    final users = await _getUsers();

    // Check duplicate username (case-insensitive)
    final exists = users.any(
        (u) => (u['username'] as String).toLowerCase() == username.trim().toLowerCase());
    if (exists) return null;

    final id = DateTime.now().millisecondsSinceEpoch;
    users.add({'id': id, 'username': username.trim(), 'password': password});
    await _saveUsers(users);
    return id;
  }

  // Returns user map on success, null on wrong credentials
  static Future<Map<String, dynamic>?> loginUser(
      String username, String password) async {
    final users = await _getUsers();
    for (final u in users) {
      if ((u['username'] as String).toLowerCase() ==
              username.trim().toLowerCase() &&
          u['password'] == password) {
        return u;
      }
    }
    return null;
  }

  // ─── Meal operations ──────────────────────────────────────────────────────

  static String _mealKey(int userId) => 'meals_$userId';

  static Future<List<Map<String, dynamic>>> _getMealMaps(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_mealKey(userId)) ?? '[]';
    final list = jsonDecode(raw) as List<dynamic>;
    return list.cast<Map<String, dynamic>>();
  }

  static Future<void> _saveMealMaps(
      int userId, List<Map<String, dynamic>> meals) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_mealKey(userId), jsonEncode(meals));
  }

  static Future<void> insertMeal(Meal meal, int userId) async {
    final meals = await _getMealMaps(userId);
    meals.removeWhere((m) => m['id'] == meal.id); // update if exists
    meals.add(meal.toJson());
    await _saveMealMaps(userId, meals);
  }

  static Future<void> deleteMeal(String id, int userId) async {
    final meals = await _getMealMaps(userId);
    meals.removeWhere((m) => m['id'] == id);
    await _saveMealMaps(userId, meals);
  }

  static Future<List<Meal>> getMealsForDate(
      int userId, DateTime date) async {
    final mealMaps = await _getMealMaps(userId);
    return mealMaps
        .map((m) => Meal.fromJson(m))
        .where((m) =>
            m.date.year == date.year &&
            m.date.month == date.month &&
            m.date.day == date.day)
        .toList();
  }

  // ─── Goal operations ──────────────────────────────────────────────────────

  static Future<NutritionGoal?> getGoal(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('goal_$userId');
    if (raw == null) return null;
    return NutritionGoal.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  static Future<void> saveGoal(int userId, NutritionGoal goal) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('goal_$userId', jsonEncode(goal.toJson()));
  }
}
