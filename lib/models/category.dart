// lib/models/category.dart
class Category {
  final String id;
  final String name;
  final double budgetLimit; // monthly category budget; 0 for none
  Category({required this.id, required this.name, this.budgetLimit = 0});
}

// ✅ Default categories used in the app
  Map<String, Category> demoCategories = {
  "food": Category(id: "food", name: "Food"),
  "travel": Category(id: "travel", name: "Travel"),
  "shopping": Category(id: "shopping", name: "Shopping"),
  "rent": Category(id: "rent", name: "Rent"),
  "ent": Category(id: "ent", name: "Entertainment"),
  "salary": Category(id: "salary", name: "Salary", budgetLimit: 0), // income category
};
