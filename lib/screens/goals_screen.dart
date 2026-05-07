import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/meal_provider.dart';
import '../models/meal.dart';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  final _calController = TextEditingController();
  final _proteinController = TextEditingController();
  final _carbsController = TextEditingController();
  final _fatsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final goal = context.read<MealProvider>().goal;
    _calController.text = goal.targetCalories.toInt().toString();
    _proteinController.text = goal.targetProtein.toInt().toString();
    _carbsController.text = goal.targetCarbs.toInt().toString();
    _fatsController.text = goal.targetFats.toInt().toString();
  }

  @override
  void dispose() {
    _calController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatsController.dispose();
    super.dispose();
  }

  void _saveGoal() {
    final cal = double.tryParse(_calController.text);
    final protein = double.tryParse(_proteinController.text);
    final carbs = double.tryParse(_carbsController.text);
    final fats = double.tryParse(_fatsController.text);

    if (cal == null || cal <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid calorie goal')),
      );
      return;
    }

    context.read<MealProvider>().saveGoal(NutritionGoal(
      targetCalories: cal,
      targetProtein: protein ?? 50,
      targetCarbs: carbs ?? 250,
      targetFats: fats ?? 65,
    ));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Goals saved!'),
        backgroundColor: Color(0xFF4CAF82),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Nutrition Goals', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF4CAF82),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 1,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.flag, color: Color(0xFF4CAF82)),
                        const SizedBox(width: 8),
                        const Text('Daily Targets', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text('Set your daily nutrition goals to track progress',
                        style: TextStyle(color: Colors.grey, fontSize: 13)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            _GoalField(
              icon: Icons.local_fire_department,
              iconColor: Colors.orange,
              label: 'Daily Calorie Goal',
              hint: 'e.g. 2000',
              suffix: 'kcal',
              controller: _calController,
            ),
            const SizedBox(height: 12),
            _GoalField(
              icon: Icons.fitness_center,
              iconColor: Colors.blue,
              label: 'Protein Goal',
              hint: 'e.g. 50',
              suffix: 'g',
              controller: _proteinController,
            ),
            const SizedBox(height: 12),
            _GoalField(
              icon: Icons.grain,
              iconColor: Colors.orange,
              label: 'Carbohydrates Goal',
              hint: 'e.g. 250',
              suffix: 'g',
              controller: _carbsController,
            ),
            const SizedBox(height: 12),
            _GoalField(
              icon: Icons.opacity,
              iconColor: Colors.purple,
              label: 'Fats Goal',
              hint: 'e.g. 65',
              suffix: 'g',
              controller: _fatsController,
            ),
            const SizedBox(height: 24),

            // Quick preset buttons
            const Text('Quick Presets', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _PresetButton('Weight Loss\n1500 kcal', () {
                  setState(() {
                    _calController.text = '1500';
                    _proteinController.text = '80';
                    _carbsController.text = '150';
                    _fatsController.text = '50';
                  });
                }),
                _PresetButton('Maintenance\n2000 kcal', () {
                  setState(() {
                    _calController.text = '2000';
                    _proteinController.text = '50';
                    _carbsController.text = '250';
                    _fatsController.text = '65';
                  });
                }),
                _PresetButton('Muscle Gain\n2500 kcal', () {
                  setState(() {
                    _calController.text = '2500';
                    _proteinController.text = '120';
                    _carbsController.text = '300';
                    _fatsController.text = '80';
                  });
                }),
              ],
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4CAF82),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _saveGoal,
                child: const Text('Save Goals', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalField extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label, hint, suffix;
  final TextEditingController controller;

  const _GoalField({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.hint,
    required this.suffix,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: iconColor),
        suffixText: suffix,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
      ),
    );
  }
}

class _PresetButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _PresetButton(this.label, this.onTap);

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: Color(0xFF4CAF82)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      ),
      onPressed: onTap,
      child: Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
    );
  }
}
