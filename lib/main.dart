import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'models/meal.dart';
import 'providers/meal_provider.dart';
import 'screens/home_screen.dart';
import 'screens/analytics_screen.dart';
import 'screens/goals_screen.dart';
import 'screens/food_search_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Offline-first: Initialize Hive local storage before app starts
  // All meal data is stored locally and persists across app restarts
  await Hive.initFlutter();

  // Guard registration so hot-restart doesn't throw duplicate adapter error
  if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(MealAdapter());
  if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(NutritionGoalAdapter());

  final mealBox = await Hive.openBox<Meal>('meals');
  final goalBox = await Hive.openBox<NutritionGoal>('goals');

  runApp(
    ChangeNotifierProvider(
      create: (_) {
        final provider = MealProvider();
        provider.init(mealBox, goalBox);
        return provider;
      },
      child: const MealPlannerApp(),
    ),
  );
}

class MealPlannerApp extends StatelessWidget {
  const MealPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Meal Planner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF4CAF82),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const MainNavigation(),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const FoodSearchScreen(),
    const AnalyticsScreen(),
    const GoalsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        selectedItemColor: const Color(0xFF4CAF82),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Today'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Analytics'),
          BottomNavigationBarItem(icon: Icon(Icons.flag), label: 'Goals'),
        ],
      ),
    );
  }
}
