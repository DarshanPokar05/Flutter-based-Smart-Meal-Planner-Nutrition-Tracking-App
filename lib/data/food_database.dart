// Simple food database with common items
// Each item: name, calories per 100g, protein, carbs, fats

class FoodItem {
  final String name;
  final double caloriesPer100g;
  final double proteinPer100g;
  final double carbsPer100g;
  final double fatsPer100g;

  const FoodItem({
    required this.name,
    required this.caloriesPer100g,
    required this.proteinPer100g,
    required this.carbsPer100g,
    required this.fatsPer100g,
  });
}

final List<FoodItem> foodDatabase = [
  FoodItem(name: 'Rice (cooked)', caloriesPer100g: 130, proteinPer100g: 2.7, carbsPer100g: 28, fatsPer100g: 0.3),
  FoodItem(name: 'Roti / Chapati', caloriesPer100g: 297, proteinPer100g: 9.0, carbsPer100g: 52, fatsPer100g: 6.0),
  FoodItem(name: 'Chicken Breast', caloriesPer100g: 165, proteinPer100g: 31, carbsPer100g: 0.0, fatsPer100g: 3.6),
  FoodItem(name: 'Egg (boiled)', caloriesPer100g: 155, proteinPer100g: 13, carbsPer100g: 1.1, fatsPer100g: 11),
  FoodItem(name: 'Milk (whole)', caloriesPer100g: 61, proteinPer100g: 3.2, carbsPer100g: 4.8, fatsPer100g: 3.3),
  FoodItem(name: 'Banana', caloriesPer100g: 89, proteinPer100g: 1.1, carbsPer100g: 23, fatsPer100g: 0.3),
  FoodItem(name: 'Apple', caloriesPer100g: 52, proteinPer100g: 0.3, carbsPer100g: 14, fatsPer100g: 0.2),
  FoodItem(name: 'Dal (cooked)', caloriesPer100g: 116, proteinPer100g: 9.0, carbsPer100g: 20, fatsPer100g: 0.4),
  FoodItem(name: 'Paneer', caloriesPer100g: 265, proteinPer100g: 18, carbsPer100g: 3.6, fatsPer100g: 20),
  FoodItem(name: 'Bread (white)', caloriesPer100g: 265, proteinPer100g: 9.0, carbsPer100g: 49, fatsPer100g: 3.2),
  FoodItem(name: 'Oats', caloriesPer100g: 389, proteinPer100g: 17, carbsPer100g: 66, fatsPer100g: 7.0),
  FoodItem(name: 'Potato (boiled)', caloriesPer100g: 77, proteinPer100g: 2.0, carbsPer100g: 17, fatsPer100g: 0.1),
  FoodItem(name: 'Curd / Yogurt', caloriesPer100g: 61, proteinPer100g: 3.5, carbsPer100g: 4.7, fatsPer100g: 3.3),
  FoodItem(name: 'Peanut Butter', caloriesPer100g: 588, proteinPer100g: 25, carbsPer100g: 20, fatsPer100g: 50),
  FoodItem(name: 'Orange', caloriesPer100g: 47, proteinPer100g: 0.9, carbsPer100g: 12, fatsPer100g: 0.1),
  FoodItem(name: 'Almonds', caloriesPer100g: 579, proteinPer100g: 21, carbsPer100g: 22, fatsPer100g: 50),
  FoodItem(name: 'Fish (salmon)', caloriesPer100g: 208, proteinPer100g: 20, carbsPer100g: 0.0, fatsPer100g: 13),
  FoodItem(name: 'Spinach', caloriesPer100g: 23, proteinPer100g: 2.9, carbsPer100g: 3.6, fatsPer100g: 0.4),
  FoodItem(name: 'Tomato', caloriesPer100g: 18, proteinPer100g: 0.9, carbsPer100g: 3.9, fatsPer100g: 0.2),
  FoodItem(name: 'Samosa', caloriesPer100g: 262, proteinPer100g: 4.5, carbsPer100g: 28, fatsPer100g: 15),
  FoodItem(name: 'Idli', caloriesPer100g: 76, proteinPer100g: 2.5, carbsPer100g: 15, fatsPer100g: 0.5),
  FoodItem(name: 'Dosa', caloriesPer100g: 165, proteinPer100g: 3.9, carbsPer100g: 24, fatsPer100g: 6.4),
  FoodItem(name: 'Poha', caloriesPer100g: 130, proteinPer100g: 2.5, carbsPer100g: 28, fatsPer100g: 0.6),
  FoodItem(name: 'Upma', caloriesPer100g: 126, proteinPer100g: 3.5, carbsPer100g: 18, fatsPer100g: 4.5),
  FoodItem(name: 'Maggi Noodles', caloriesPer100g: 435, proteinPer100g: 10, carbsPer100g: 56, fatsPer100g: 18),
  FoodItem(name: 'Coffee (black)', caloriesPer100g: 2, proteinPer100g: 0.3, carbsPer100g: 0.0, fatsPer100g: 0.0),
  FoodItem(name: 'Tea (with milk)', caloriesPer100g: 30, proteinPer100g: 1.0, carbsPer100g: 3.5, fatsPer100g: 1.0),
];
