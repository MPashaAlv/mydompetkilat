import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/transaction_model.dart';
import '../ui.dart';

class MonthlyFlow {
  MonthlyFlow(this.month);
  final DateTime month;
  double income = 0, expense = 0;
  int count = 0;
}

List<MonthlyFlow> monthlyFlows(
  Iterable<TransactionModel> transactions,
  DateTime end,
) {
  final series = List.generate(
    6,
    (i) => MonthlyFlow(DateTime(end.year, end.month - 5 + i)),
  );
  for (final tx in transactions) {
    final offset = 12 * (end.year - tx.date.year) + end.month - tx.date.month;
    if (offset < 0 || offset >= series.length) continue;
    final flow = series[series.length - 1 - offset];
    flow.count++;
    if (tx.isExpense) {
      flow.expense += tx.amount;
    } else {
      flow.income += tx.amount;
    }
  }
  return series;
}

class CashChart extends StatelessWidget {
  const CashChart({super.key, required this.series});
  final List<MonthlyFlow> series;

  @override
  Widget build(BuildContext context) {
    final peak = series.fold<double>(
      0,
      (value, m) => max(value, max(m.income, m.expense)),
    );
    final colors = Theme.of(context).colorScheme;
    return Container(
      decoration: panel(context),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tren 6 bulan',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (peak == 0)
            const Text('Belum ada transaksi dalam periode ini.')
          else ...[
            Wrap(
              spacing: 16,
              children: [
                for (final out in [false, true])
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.circle,
                        size: 10,
                        color: out ? colors.error : colors.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        out ? 'Pengeluaran' : 'Pemasukan',
                        style: const TextStyle(fontSize: 13),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                for (final m in series)
                  Expanded(
                    child: Tooltip(
                      triggerMode: TooltipTriggerMode.tap,
                      message:
                          '${DateFormat.yMMMM('id_ID').format(m.month)}\nPemasukan: ${rupiah.format(m.income)}\nPengeluaran: ${rupiah.format(m.expense)}',
                      child: Column(
                        children: [
                          SizedBox(
                            height: 140,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                for (final out in [false, true])
                                  Flexible(
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 250,
                                      ),
                                      curve: Curves.easeOut,
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 2,
                                      ),
                                      width: 22,
                                      height:
                                          140 *
                                          ((out ? m.expense : m.income) / peak),
                                      decoration: BoxDecoration(
                                        color: out
                                            ? colors.error
                                            : colors.primary,
                                        borderRadius:
                                            const BorderRadius.vertical(
                                              top: Radius.circular(5),
                                            ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const Divider(height: 1),
                          const SizedBox(height: 8),
                          FittedBox(
                            child: Text(
                              DateFormat.MMM('id_ID').format(m.month),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
