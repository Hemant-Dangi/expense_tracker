// lib/viewmodels/dashboard_viewmodel.dart
import 'package:flutter/foundation.dart';
import '../models/transaction.dart';

class DashboardViewModel extends ChangeNotifier {
  final List<TransactionModel> Function() getTransactions;

  DashboardViewModel({required this.getTransactions});

  double get totalIncome {
    final tx = getTransactions();
    return tx.where((t) => t.isIncome).fold(0.0, (s, t) => s + t.amount);
  }

  double get totalExpense {
    final tx = getTransactions();
    return tx.where((t) => !t.isIncome).fold(0.0, (s, t) => s + t.amount);
  }

  double get balance => totalIncome - totalExpense;

  /// Returns map categoryId -> totalSpent (expenses only).
  Map<String, double> categoryExpenseBreakdown() {
    final Map<String, double> map = {};
    for (final t in getTransactions().where((t) => !t.isIncome)) {
      map[t.categoryId] = (map[t.categoryId] ?? 0) + t.amount;
    }
    return map;
  }

  /// utility for budget alerts: given category budgets, return categories exceeding.
  List<String> categoriesExceeded(Map<String, double> budgets) {
    final breakdown = categoryExpenseBreakdown();
    final List<String> exceeded = [];
    breakdown.forEach((catId, spent) {
      final limit = budgets[catId] ?? 0;
      if (limit > 0 && spent >= limit) exceeded.add(catId);
    });
    return exceeded;
  }
}
