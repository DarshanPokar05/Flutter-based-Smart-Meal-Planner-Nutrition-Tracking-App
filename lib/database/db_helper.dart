import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../models/meal.dart';

class DBHelper {
  static Database? _db;

  // Singleton — open once and reuse
  static Future<Database> get database async {
    _db ??= await _initDB();
    return _db!;
  }

  static Future<Database> _initDB() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = join(dir.path, 'meal_planner.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: _createTables,
    );
  }

  static Future<void> _createTables(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE users (
        id       INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT    UNIQUE NOT NULL,
        password TEXT    NOT NULL
      )
    ''');

    // Meals table
    await db.execute('''
      CREATE TABLE meals (
        id        TEXT    PRIMARY KEY,
        user_id   INTEGER NOT NULL,
        meal_type TEXT    NOT NULL,
        food_name TEXT    NOT NULL,
        quantity  REAL    NOT NULL,
        calories  REAL    NOT NULL,
        protein   REAL    NOT NULL,
        carbs     REAL    NOT NULL,
        fats      REAL    NOT NULL,
        date      TEXT    NOT NULL
      )
    ''');

    // Goals table (one row per user)
    await db.execute('''
      CREATE TABLE goals (
        id               INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id          INTEGER UNIQUE NOT NULL,
        target_calories  REAL NOT NULL,
        target_protein   REAL NOT NULL,
        target_carbs     REAL NOT NULL,
        target_fats      REAL NOT NULL
      )
    ''');
  }

  // ─── User operations ──────────────────────────────────────────────────────

  static Future<int?> registerUser(String username, String password) async {
    final db = await database;
    try {
      return await db.insert('users', {
        'username': username.trim(),
        'password': password,
      });
    } catch (_) {
      return null; // username already taken
    }
  }

  static Future<Map<String, dynamic>?> loginUser(
      String username, String password) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username.trim(), password],
    );
    return rows.isNotEmpty ? rows.first : null;
  }

  // ─── Meal operations ──────────────────────────────────────────────────────

  static Future<void> insertMeal(Meal meal, int userId) async {
    final db = await database;
    await db.insert(
      'meals',
      meal.toMap(userId),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<void> deleteMeal(String id) async {
    final db = await database;
    await db.delete('meals', where: 'id = ?', whereArgs: [id]);
  }

  // Fetch meals for a specific date (matches YYYY-MM-DD prefix)
  static Future<List<Meal>> getMealsForDate(int userId, DateTime date) async {
    final db = await database;
    final y = date.year;
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    final prefix = '$y-$m-$d';

    final rows = await db.query(
      'meals',
      where: 'user_id = ? AND date LIKE ?',
      whereArgs: [userId, '$prefix%'],
      orderBy: 'date ASC',
    );
    return rows.map((r) => Meal.fromMap(r)).toList();
  }

  // ─── Goal operations ──────────────────────────────────────────────────────

  static Future<NutritionGoal?> getGoal(int userId) async {
    final db = await database;
    final rows = await db.query(
      'goals',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    return rows.isNotEmpty ? NutritionGoal.fromMap(rows.first) : null;
  }

  static Future<void> saveGoal(int userId, NutritionGoal goal) async {
    final db = await database;
    await db.insert(
      'goals',
      goal.toMap(userId),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
