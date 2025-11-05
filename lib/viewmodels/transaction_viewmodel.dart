// lib/viewmodels/transaction_viewmodel.dart
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/transaction.dart';
import '../repositories/transaction_repository.dart';

class TransactionViewModel extends ChangeNotifier {
  final ITransactionRepository repository;
  List<TransactionModel> _transactions = [];

  TransactionViewModel({required this.repository}) {
    _load();
  }

  List<TransactionModel> get transactions => List.unmodifiable(_transactions);

  Future<void> _load() async {
    _transactions = repository.getAll();
    notifyListeners();
  }

  Future<void> addTransaction({
    required String description,
    required double amount,
    required DateTime date,
    required String categoryId,
    required bool isIncome,
  }) async {
    final id = const Uuid().v4();
    final t = TransactionModel(
      id: id,
      description: description,
      amount: amount,
      date: date,
      categoryId: categoryId,
      isIncome: isIncome,
    );
    await repository.add(t);
    _transactions.insert(0, t);
    notifyListeners();
  }

  Future<void> updateTransaction(TransactionModel t) async {
    await repository.update(t);
    print("hello ,${t.id}");
    final idx = _transactions.indexWhere((e) => e.id == t.id);
    if (idx != -1) {
      _transactions[idx] = t;
      notifyListeners();
    } else {
      await _load();
    }
  }

  Future<void> deleteTransaction(String id) async {
    await repository.delete(id);
    _transactions.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  // Filter & search helpers
  List<TransactionModel> filterByCategory(String categoryId) =>
      _transactions.where((t) => t.categoryId == categoryId).toList();

  List<TransactionModel> search(String query) =>
      _transactions.where((t) => t.description.toLowerCase().contains(query.toLowerCase())).toList();

  List<TransactionModel> transactionsBetween(DateTime from, DateTime to) =>
      repository.getByDateRange(from, to);
}
