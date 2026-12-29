import 'transaction_model.dart';

class Budget {
  const Budget(this.category, this.limit, this.spent);

  final String category;
  final int limit;
  final double spent;

  double get usage => spent / limit;
  String get status => switch (usage) {
    > 1 => 'Melebihi anggaran',
    == 1 => 'Batas tercapai',
    >= 0.8 => 'Hampir mencapai batas',
    _ => 'Dalam batas',
  };

  static String key(DateTime month, String category) =>
      '${month.year}-${month.month}:$category';

  static List<Budget> monthly(
    DateTime month,
    Map<String, int> limits,
    Iterable<TransactionModel> transactions,
  ) {
    if (limits.isEmpty) return [];
    final spent = <String, double>{};
    for (final tx in transactions) {
      if (tx.isExpense &&
          tx.date.year == month.year &&
          tx.date.month == month.month &&
          limits.containsKey(tx.category)) {
        spent[tx.category] = (spent[tx.category] ?? 0) + tx.amount;
      }
    }
    return [
      for (final entry in limits.entries)
        Budget(entry.key, entry.value, spent[entry.key] ?? 0),
    ];
  }
}
