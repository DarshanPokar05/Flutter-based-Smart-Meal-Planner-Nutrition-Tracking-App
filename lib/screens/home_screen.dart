import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/meal_provider.dart';
import '../providers/auth_provider.dart';
import '../models/meal.dart';
import 'meal_plan_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MealProvider>();
    final auth = context.read<AuthProvider>();
    final totals = provider.todayTotals;
    final goal = provider.goal;
    final meals = provider.todayMeals;
    final calProgress =
        (totals['calories']! / goal.targetCalories).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text('Hi, ${auth.currentUser?.username ?? 'User'} 👋',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF4CAF82),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          // Meal count badge
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('${meals.length} meals',
                    style: const TextStyle(
                        fontSize: 12, color: Colors.white)),
              ),
            ),
          ),
          // Date picker
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: provider.selectedDate,
                firstDate: DateTime(2024),
                lastDate: DateTime.now(),
              );
              if (picked != null) provider.setSelectedDate(picked);
            },
          ),
          // Logout
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Logout'),
                  content: const Text('Are you sure you want to logout?'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Cancel')),
                    TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Logout',
                            style: TextStyle(color: Colors.red))),
                  ],
                ),
              );
              if (confirm == true && context.mounted) {
                context.read<MealProvider>().reset();
                await context.read<AuthProvider>().logout();
              }
            },
          ),
        ],
      ),
      body: provider.isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF4CAF82)))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Offline indicator
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.offline_bolt,
                          color: Colors.green.shade700, size: 16),
                      const SizedBox(width: 6),
                      Text('Data saved offline (SQLite)',
                          style: TextStyle(
                              fontSize: 12, color: Colors.green.shade700)),
                    ],
                  ),
                ),

                // Date header
                Center(
                  child: Text(
                    DateFormat('EEEE, d MMM yyyy')
                        .format(provider.selectedDate),
                    style:
                        const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ),
                const SizedBox(height: 12),

                // Calorie summary card
                _SummaryCard(
                  calories: totals['calories']!,
                  target: goal.targetCalories,
                  progress: calProgress,
                ),
                const SizedBox(height: 12),

                // Macro row
                Row(
                  children: [
                    _MacroCard('Protein', totals['protein']!,
                        goal.targetProtein, Colors.blue),
                    const SizedBox(width: 8),
                    _MacroCard('Carbs', totals['carbs']!, goal.targetCarbs,
                        Colors.orange),
                    const SizedBox(width: 8),
                    _MacroCard(
                        'Fats', totals['fats']!, goal.targetFats, Colors.purple),
                  ],
                ),
                const SizedBox(height: 20),

                // Meals by type
                for (final type in ['Breakfast', 'Lunch', 'Dinner', 'Snacks'])
                  _MealTypeSection(
                      type: type,
                      meals: meals
                          .where((m) => m.mealType == type)
                          .toList()),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => const MealPlanScreen())),
        backgroundColor: const Color(0xFF4CAF82),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Meal'),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final double calories, target, progress;
  const _SummaryCard(
      {required this.calories,
      required this.target,
      required this.progress});

  @override
  Widget build(BuildContext context) {
    final remaining = (target - calories).clamp(0.0, target);
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Calories Today',
                          style: TextStyle(color: Colors.grey)),
                      Text('${calories.toInt()} kcal',
                          style: const TextStyle(
                              fontSize: 28, fontWeight: FontWeight.bold)),
                    ]),
                Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text('Remaining',
                          style: TextStyle(color: Colors.grey)),
                      Text('${remaining.toInt()} kcal',
                          style: const TextStyle(
                              fontSize: 20,
                              color: Color(0xFF4CAF82))),
                    ]),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 12,
                backgroundColor: Colors.grey.shade200,
                color: progress >= 1.0
                    ? Colors.red
                    : const Color(0xFF4CAF82),
              ),
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: Text('Goal: ${target.toInt()} kcal',
                  style:
                      const TextStyle(color: Colors.grey, fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }
}

class _MacroCard extends StatelessWidget {
  final String label;
  final double value, target;
  final Color color;
  const _MacroCard(this.label, this.value, this.target, this.color);

  @override
  Widget build(BuildContext context) {
    final progress = (value / target).clamp(0.0, 1.0);
    return Expanded(
      child: Card(
        elevation: 1,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Text(label,
                  style:
                      const TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 4),
              Text('${value.toInt()}g',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: color)),
              const SizedBox(height: 6),
              LinearProgressIndicator(
                  value: progress,
                  color: color,
                  backgroundColor: Colors.grey.shade200),
              const SizedBox(height: 2),
              Text('/ ${target.toInt()}g',
                  style:
                      const TextStyle(fontSize: 10, color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }
}

class _MealTypeSection extends StatelessWidget {
  final String type;
  final List<Meal> meals;
  const _MealTypeSection({required this.type, required this.meals});

  IconData get icon {
    switch (type) {
      case 'Breakfast':
        return Icons.free_breakfast;
      case 'Lunch':
        return Icons.lunch_dining;
      case 'Dinner':
        return Icons.dinner_dining;
      default:
        return Icons.local_cafe;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Icon(icon, color: const Color(0xFF4CAF82), size: 20),
          const SizedBox(width: 6),
          Text(type,
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 16)),
          if (meals.isNotEmpty)
            Text(
                '  ${meals.fold(0.0, (s, m) => s + m.calories).toInt()} kcal',
                style:
                    const TextStyle(color: Colors.grey, fontSize: 13)),
        ]),
        const SizedBox(height: 6),
        if (meals.isEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 26, bottom: 12),
            child: Text('No meals added',
                style: TextStyle(
                    color: Colors.grey.shade400, fontSize: 13)),
          )
        else
          ...meals.map((meal) => _MealTile(meal: meal)),
        const Divider(),
      ],
    );
  }
}

class _MealTile extends StatelessWidget {
  final Meal meal;
  const _MealTile({required this.meal});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      title: Text(meal.foodName),
      subtitle: Text('${meal.quantity.toInt()}g'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('${meal.calories.toInt()} kcal',
              style: const TextStyle(fontWeight: FontWeight.bold)),
          IconButton(
            icon: const Icon(Icons.delete_outline,
                color: Colors.red, size: 20),
            onPressed: () =>
                context.read<MealProvider>().deleteMeal(meal.id),
          ),
        ],
      ),
    );
  }
}
