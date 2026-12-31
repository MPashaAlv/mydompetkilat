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
    final muted = colors.onSurfaceVariant;
    return Container(
      decoration: panel(context),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeading(
            'Tren 6 bulan',
            subtitle: 'Perbandingan pemasukan dan pengeluaran',
          ),
          const SizedBox(height: 12),
          if (peak == 0)
            Text(
              'Belum ada transaksi dalam periode ini.',
              style: TextStyle(color: muted),
            )
          else ...[
            Wrap(
              spacing: 16,
              children: [
                for (final out in [false, true])
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: out ? colors.error : colors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        out ? 'Pengeluaran' : 'Pemasukan',
                        style: TextStyle(fontSize: 12.5, color: muted),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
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
                            height: 130,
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
                                      width: 18,
                                      height:
                                          130 *
                                          ((out ? m.expense : m.income) / peak),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.bottomCenter,
                                          end: Alignment.topCenter,
                                          colors: out
                                              ? [
                                                  colors.error.withValues(
                                                    alpha: .85,
                                                  ),
                                                  colors.error,
                                                ]
                                              : [
                                                  colors.primary.withValues(
                                                    alpha: .65,
                                                  ),
                                                  colors.primary,
                                                ],
                                        ),
                                        borderRadius:
                                            const BorderRadius.vertical(
                                              top: Radius.circular(7),
                                            ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          FittedBox(
                            child: Text(
                              DateFormat.MMM('id_ID').format(m.month),
                              style: TextStyle(fontSize: 11.5, color: muted),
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
