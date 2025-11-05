// lib/models/transaction.dart
import 'package:hive/hive.dart';

//part 'transaction.g.dart'; // optional if codegen; not required for manual adapter below

@HiveType(typeId: 0)
class TransactionModel extends HiveObject {  @HiveField(0)
String id; // uuid or timestamp-based id

@HiveField(1)
String description;

@HiveField(2)
double amount;

@HiveField(3)
DateTime date;

@HiveField(4)
String categoryId; // refer to category model or a string

@HiveField(5)
bool isIncome;

TransactionModel({
  required this.id,
  required this.description,
  required this.amount,
  required this.date,
  required this.categoryId,
  required this.isIncome,
});

TransactionModel copyWith({
  String? id,
  String? description,
  double? amount,
  DateTime? date,
  String? categoryId,
  bool? isIncome,
}) {
  return TransactionModel(
    id: id ?? this.id,
    description: description ?? this.description,
    amount: amount ?? this.amount,
    date: date ?? this.date,
    categoryId: categoryId ?? this.categoryId,
    isIncome: isIncome ?? this.isIncome,
  );
}
}

// Manual adapter (no build_runner needed)
class TransactionModelAdapter extends TypeAdapter<TransactionModel> {
  @override
  final int typeId = 0;

  @override
  TransactionModel read(BinaryReader reader) {
    // This is the corrected, standard implementation for the read method.
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TransactionModel(
      id: fields[0] as String,
      description: fields[1] as String,
      amount: fields[2] as double,
      date: fields[3] as DateTime,
      categoryId: fields[4] as String,
      isIncome: fields[5] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, TransactionModel obj) {
    writer.writeByte(6);
    writer.writeByte(0); writer.write(obj.id);
    writer.writeByte(1); writer.write(obj.description);
    writer.writeByte(2); writer.write(obj.amount);
    writer.writeByte(3); writer.write(obj.date);
    writer.writeByte(4); writer.write(obj.categoryId);
    writer.writeByte(5); writer.write(obj.isIncome);
  }
}
