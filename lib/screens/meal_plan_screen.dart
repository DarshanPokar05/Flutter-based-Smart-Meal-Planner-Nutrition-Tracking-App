import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/meal_provider.dart';
import '../models/meal.dart';
import '../data/food_database.dart';

class MealPlanScreen extends StatefulWidget {
  const MealPlanScreen({super.key});

  @override
  State<MealPlanScreen> createState() => _MealPlanScreenState();
}

class _MealPlanScreenState extends State<MealPlanScreen> {
  final _foodController = TextEditingController();
  final _quantityController = TextEditingController();
  String _selectedMealType = 'Breakfast';
  FoodItem? _selectedFood;
  bool _isCustom = false;

  final _customCalController = TextEditingController();
  final _customProteinController = TextEditingController();
  final _customCarbsController = TextEditingController();
  final _customFatsController = TextEditingController();

  final List<String> mealTypes = ['Breakfast', 'Lunch', 'Dinner', 'Snacks'];

  @override
  void dispose() {
    _foodController.dispose();
    _quantityController.dispose();
    _customCalController.dispose();
    _customProteinController.dispose();
    _customCarbsController.dispose();
    _customFatsController.dispose();
    super.dispose();
  }

  void _addMeal() {
    final foodName = _foodController.text.trim();
    final quantityText = _quantityController.text.trim();

    if (foodName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a food name')),
      );
      return;
    }
    if (quantityText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter quantity')),
      );
      return;
    }

    final quantity = double.tryParse(quantityText);
    if (quantity == null || quantity <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Quantity must be greater than 0')),
      );
      return;
    }

    double calories, protein, carbs, fats;

    if (_isCustom) {
      calories = double.tryParse(_customCalController.text) ?? 0;
      protein = double.tryParse(_customProteinController.text) ?? 0;
      carbs = double.tryParse(_customCarbsController.text) ?? 0;
      fats = double.tryParse(_customFatsController.text) ?? 0;
    } else if (_selectedFood != null) {
      final ratio = quantity / 100;
      calories = _selectedFood!.caloriesPer100g * ratio;
      protein = _selectedFood!.proteinPer100g * ratio;
      carbs = _selectedFood!.carbsPer100g * ratio;
      fats = _selectedFood!.fatsPer100g * ratio;
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a food item or enter custom values')),
      );
      return;
    }

    final meal = Meal(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      mealType: _selectedMealType,
      foodName: foodName,
      quantity: quantity,
      calories: calories,
      protein: protein,
      carbs: carbs,
      fats: fats,
      date: context.read<MealProvider>().selectedDate,
    );

    context.read<MealProvider>().addMeal(meal);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Add Meal', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF4CAF82),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Meal type selector
            const Text('Meal Type', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: mealTypes.map((type) {
                final selected = type == _selectedMealType;
                return ChoiceChip(
                  label: Text(type),
                  selected: selected,
                  selectedColor: const Color(0xFF4CAF82),
                  labelStyle: TextStyle(color: selected ? Colors.white : Colors.black87),
                  onSelected: (_) => setState(() => _selectedMealType = type),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // Custom toggle
            Row(
              children: [
                const Text('Custom food entry', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const Spacer(),
                Switch(
                  value: _isCustom,
                  activeColor: const Color(0xFF4CAF82),
                  onChanged: (val) => setState(() {
                    _isCustom = val;
                    _selectedFood = null;
                    _foodController.clear();
                  }),
                ),
              ],
            ),
            const SizedBox(height: 8),

            if (!_isCustom) ...[
              // Food picker from database
              const Text('Select Food', style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 6),
              DropdownButtonFormField<FoodItem>(
                decoration: _inputDecoration('Choose from database'),
                value: _selectedFood,
                items: foodDatabase.map((food) {
                  return DropdownMenuItem(
                    value: food,
                    child: Text(food.name),
                  );
                }).toList(),
                onChanged: (food) {
                  setState(() {
                    _selectedFood = food;
                    _foodController.text = food?.name ?? '';
                  });
                },
              ),
              const SizedBox(height: 12),
              if (_selectedFood != null)
                Card(
                  color: Colors.green.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _NutrientInfo('Cal', '${_selectedFood!.caloriesPer100g.toInt()}', 'per 100g'),
                        _NutrientInfo('Protein', '${_selectedFood!.proteinPer100g.toInt()}g', ''),
                        _NutrientInfo('Carbs', '${_selectedFood!.carbsPer100g.toInt()}g', ''),
                        _NutrientInfo('Fats', '${_selectedFood!.fatsPer100g.toInt()}g', ''),
                      ],
                    ),
                  ),
                ),
            ] else ...[
              // Custom food entry
              TextFormField(
                controller: _foodController,
                decoration: _inputDecoration('Food name'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: TextFormField(
                    controller: _customCalController,
                    keyboardType: TextInputType.number,
                    decoration: _inputDecoration('Calories (kcal)'),
                  )),
                  const SizedBox(width: 8),
                  Expanded(child: TextFormField(
                    controller: _customProteinController,
                    keyboardType: TextInputType.number,
                    decoration: _inputDecoration('Protein (g)'),
                  )),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: TextFormField(
                    controller: _customCarbsController,
                    keyboardType: TextInputType.number,
                    decoration: _inputDecoration('Carbs (g)'),
                  )),
                  const SizedBox(width: 8),
                  Expanded(child: TextFormField(
                    controller: _customFatsController,
                    keyboardType: TextInputType.number,
                    decoration: _inputDecoration('Fats (g)'),
                  )),
                ],
              ),
            ],

            const SizedBox(height: 16),
            TextFormField(
              controller: _isCustom ? null : _foodController,
              readOnly: !_isCustom,
              decoration: _inputDecoration(_isCustom ? '' : 'Food name (auto-filled)'),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _quantityController,
              keyboardType: TextInputType.number,
              decoration: _inputDecoration('Quantity (grams)'),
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
                onPressed: _addMeal,
                child: const Text('Add to Meal Plan', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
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
    );
  }
}

class _NutrientInfo extends StatelessWidget {
  final String label, value, sub;
  const _NutrientInfo(this.label, this.value, this.sub);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        if (sub.isNotEmpty) Text(sub, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }
}
