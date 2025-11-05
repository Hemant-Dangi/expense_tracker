// lib/repositories/transaction_repository.dart
import 'package:hive/hive.dart';
import '../models/transaction.dart';
import '../utils/hive_boxes.dart';

abstract class ITransactionRepository {
  Future<void> add(TransactionModel t);
  Future<void> update(TransactionModel t);
  Future<void> delete(String id);
  List<TransactionModel> getAll();
  List<TransactionModel> getByDateRange(DateTime from, DateTime to);
}

class TransactionRepository implements ITransactionRepository {
  final Box box;
  TransactionRepository(this.box);

  @override

  Future<void> add(TransactionModel t) async {
    await box.put(t.id, t);
  }

  @override
  Future<void> update(TransactionModel t) async {
    if (box.containsKey(t.id)) {
      await box.put(t.id, t);
    } else {
      throw Exception('Transaction not found');
    }
  }

  @override
  Future<void> delete(String id) async {
    await box.delete(id);
  }

  @override
  List<TransactionModel> getAll() {
    return box.values.cast<TransactionModel>().toList()
      ..sort((a,b) => b.date.compareTo(a.date));
  }

  @override
  List<TransactionModel> getByDateRange(DateTime from, DateTime to) {
    return getAll().where((t) => t.date.isAfter(from.subtract(const Duration(seconds:1))) && t.date.isBefore(to.add(const Duration(days:1)))).toList();
  }
}
