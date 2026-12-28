import 'package:hive/hive.dart';

// Menentukan nama file otomatis yang akan di-generate nanti
part 'transaction_model.g.dart';

// Memberi tahu Hive bahwa ini adalah TypeId ke-0 (ID unik untuk model ini)
@HiveType(typeId: 0)
class TransactionModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final double amount;

  @HiveField(3)
  final DateTime date;

  @HiveField(4)
  final bool isExpense;

  @HiveField(5, defaultValue: 'Lainnya')
  final String category;

  TransactionModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.isExpense,
    this.category = 'Lainnya',
  });
}
