import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/food_database.dart';
import '../models/meal.dart';
import '../providers/meal_provider.dart';

class FoodSearchScreen extends StatefulWidget {
  const FoodSearchScreen({super.key});

  @override
  State<FoodSearchScreen> createState() => _FoodSearchScreenState();
}

class _FoodSearchScreenState extends State<FoodSearchScreen> {
  final _searchController = TextEditingController();
  List<FoodItem> _results = List.from(foodDatabase);
  String _filterMealType = 'All';

  final List<String> mealTypes = ['All', 'Breakfast', 'Lunch', 'Dinner', 'Snacks'];

  void _search(String query) {
    setState(() {
      _results = foodDatabase
          .where((f) => f.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  // Show bottom sheet to pick quantity + meal type and add to plan
  void _showAddMealSheet(FoodItem food) {
    final quantityController = TextEditingController(text: '100');
    String selectedMealType = 'Breakfast';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Drag handle
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),

                  // Food header
                  Text(food.name,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text(
                    '${food.caloriesPer100g.toInt()} kcal · P:${food.proteinPer100g.toInt()}g  C:${food.carbsPer100g.toInt()}g  F:${food.fatsPer100g.toInt()}g  (per 100g)',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  const SizedBox(height: 16),

                  // Meal type picker
                  const Text('Meal Type', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: ['Breakfast', 'Lunch', 'Dinner', 'Snacks'].map((type) {
                      final selected = type == selectedMealType;
                      return ChoiceChip(
                        label: Text(type),
                        selected: selected,
                        selectedColor: const Color(0xFF4CAF82),
                        labelStyle: TextStyle(
                            color: selected ? Colors.white : Colors.black87),
                        onSelected: (_) =>
                            setSheetState(() => selectedMealType = type),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),

                  // Quantity field
                  TextField(
                    controller: quantityController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Quantity (grams)',
                      suffixText: 'g',
                      filled: true,
                      fillColor: Colors.grey.shade50,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Add button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4CAF82),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () {
                        final qty = double.tryParse(quantityController.text);
                        if (qty == null || qty <= 0) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Enter a valid quantity > 0')),
                          );
                          return;
                        }
                        final ratio = qty / 100;
                        final meal = Meal(
                          id: DateTime.now().millisecondsSinceEpoch.toString(),
                          mealType: selectedMealType,
                          foodName: food.name,
                          quantity: qty,
                          calories: food.caloriesPer100g * ratio,
                          protein: food.proteinPer100g * ratio,
                          carbs: food.carbsPer100g * ratio,
                          fats: food.fatsPer100g * ratio,
                          date: context.read<MealProvider>().selectedDate,
                        );
                        context.read<MealProvider>().addMeal(meal);
                        Navigator.pop(sheetContext); // close only the sheet
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${food.name} added to $selectedMealType ✓'),
                            backgroundColor: const Color(0xFF4CAF82),
                          ),
                        );
                      },
                      child: const Text('Add to Meal Plan',
                          style: TextStyle(fontSize: 16)),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Search Food', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF4CAF82),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          Container(
            color: const Color(0xFF4CAF82),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: TextField(
              controller: _searchController,
              onChanged: _search,
              decoration: InputDecoration(
                hintText: 'Search food items...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // Filter chips
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                const Text('Filter by meal: ',
                    style: TextStyle(color: Colors.grey)),
                const SizedBox(width: 8),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: mealTypes.map((type) {
                        final selected = type == _filterMealType;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: FilterChip(
                            label: Text(type,
                                style: const TextStyle(fontSize: 12)),
                            selected: selected,
                            selectedColor: const Color(0xFF4CAF82),
                            labelStyle: TextStyle(
                                color: selected ? Colors.white : Colors.black87),
                            onSelected: (_) =>
                                setState(() => _filterMealType = type),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Results list
          Expanded(
            child: _results.isEmpty
                ? const Center(
                    child: Text('No food items found',
                        style: TextStyle(color: Colors.grey)))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _results.length,
                    itemBuilder: (context, index) {
                      final food = _results[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor:
                                const Color(0xFF4CAF82).withValues(alpha: 0.1),
                            child: const Icon(Icons.restaurant,
                                color: Color(0xFF4CAF82)),
                          ),
                          title: Text(food.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text(
                            'P: ${food.proteinPer100g.toInt()}g  C: ${food.carbsPer100g.toInt()}g  F: ${food.fatsPer100g.toInt()}g',
                            style: const TextStyle(fontSize: 12),
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('${food.caloriesPer100g.toInt()}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16)),
                              const Text('kcal/100g',
                                  style: TextStyle(
                                      fontSize: 10, color: Colors.grey)),
                            ],
                          ),
                          // Tap → show add-meal bottom sheet (NOT Navigator.pop)
                          onTap: () => _showAddMealSheet(food),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
