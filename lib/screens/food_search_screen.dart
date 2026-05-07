import 'package:flutter/material.dart';
import '../data/food_database.dart';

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
                const Text('Filter by meal: ', style: TextStyle(color: Colors.grey)),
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
                            label: Text(type, style: const TextStyle(fontSize: 12)),
                            selected: selected,
                            selectedColor: const Color(0xFF4CAF82),
                            labelStyle: TextStyle(color: selected ? Colors.white : Colors.black87),
                            onSelected: (_) => setState(() => _filterMealType = type),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Results
          Expanded(
            child: _results.isEmpty
                ? const Center(child: Text('No food items found', style: TextStyle(color: Colors.grey)))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _results.length,
                    itemBuilder: (context, index) {
                      final food = _results[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: const Color(0xFF4CAF82).withValues(alpha: 0.1),
                            child: const Icon(Icons.restaurant, color: Color(0xFF4CAF82)),
                          ),
                          title: Text(food.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text(
                            'P: ${food.proteinPer100g.toInt()}g  C: ${food.carbsPer100g.toInt()}g  F: ${food.fatsPer100g.toInt()}g',
                            style: const TextStyle(fontSize: 12),
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('${food.caloriesPer100g.toInt()}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              const Text('kcal/100g', style: TextStyle(fontSize: 10, color: Colors.grey)),
                            ],
                          ),
                          onTap: () {
                            // Return selected food to previous screen
                            Navigator.pop(context, food);
                          },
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
