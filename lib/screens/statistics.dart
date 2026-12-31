import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import '../models/transaction_model.dart';
import '../ui.dart';
import 'cash_chart.dart';

class Statistics extends StatefulWidget {
  const Statistics({
    super.key,
    required this.box,
    required this.hidden,
    required this.toggle,
  });
  final Box<TransactionModel> box;
  final bool hidden;
  final VoidCallback toggle;

  @override
  State<Statistics> createState() => _StatisticsState();
}

class _StatisticsState extends State<Statistics> {
  DateTime month = DateUtils.dateOnly(DateTime.now()).copyWith(day: 1);

  void move(int offset) =>
      setState(() => month = DateUtils.addMonthsToMonthDate(month, offset));

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: widget.box.listenable(),
    builder: (context, box, _) {
      final series = monthlyFlows(box.values, month);
      final MonthlyFlow(:income, :expense, :count) = series.last;
      final colors = Theme.of(context).colorScheme;
      final dark = colors.brightness == Brightness.dark;
      final muted = colors.onSurfaceVariant;
      final breakdown = <String, double>{};
      for (final tx in box.values) {
        if (tx.isExpense && DateUtils.isSameMonth(tx.date, month)) {
          breakdown[tx.category] = (breakdown[tx.category] ?? 0) + tx.amount;
        }
      }
      final categories = breakdown.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      final totalExpense = breakdown.values.fold<double>(
        0,
        (sum, value) => sum + value,
      );
      return ListView(
        padding: EdgeInsets.fromLTRB(16, 14, 16, 32),
        children: [
          SectionHeading(
            'Arus kas',
            subtitle: 'Dashboard keuangan bulananmu',
            trailing: IconButton(
              onPressed: widget.toggle,
              tooltip: widget.hidden
                  ? 'Tampilkan nominal'
                  : 'Sembunyikan nominal',
              icon: Icon(
                widget.hidden
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            decoration: panel(context),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: IconButton(
                        tooltip: 'Bulan sebelumnya',
                        onPressed: () => move(-1),
                        icon: const Icon(Icons.chevron_left_rounded),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        DateFormat.yMMMM('id_ID').format(month),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: IconButton(
                        tooltip: 'Bulan berikutnya',
                        onPressed: DateUtils.isSameMonth(month, DateTime.now())
                            ? null
                            : () => move(1),
                        icon: const Icon(Icons.chevron_right_rounded),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  'Selisih • $count transaksi',
                  style: TextStyle(color: muted, fontSize: 13),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  child: Text(
                    money(income - expense, widget.hidden),
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                      color: income - expense < 0
                          ? colors.error
                          : colors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    for (final out in [false, true])
                      Expanded(
                        child: Container(
                          margin: EdgeInsets.only(
                            right: out ? 0 : 6,
                            left: out ? 6 : 0,
                          ),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: (out ? coral : green).withValues(
                              alpha: dark ? .16 : .09,
                            ),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    out
                                        ? Icons.north_east_rounded
                                        : Icons.south_west_rounded,
                                    size: 16,
                                    color: out ? colors.error : colors.primary,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      out ? 'Pengeluaran' : 'Pemasukan',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: muted,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 7),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  money(out ? expense : income, widget.hidden),
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 16,
                                    color: out ? colors.error : colors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                if (count == 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(
                      'Belum ada transaksi bulan ini.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: muted),
                    ),
                  ),
              ],
            ),
          ),
          if (!widget.hidden) ...[
            const SizedBox(height: 16),
            CashChart(series: series),
            const SizedBox(height: 16),
            Container(
              decoration: panel(context),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeading(
                    'Rincian pengeluaran',
                    subtitle: 'Kategori terbesar bulan ini',
                  ),
                  const SizedBox(height: 14),
                  if (categories.isEmpty)
                    Text(
                      'Belum ada pengeluaran pada bulan ini.',
                      style: TextStyle(color: muted),
                    )
                  else
                    for (final item in categories.take(5))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Row(
                          children: [
                            FlowIcon(true, category: item.key, size: 18),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          item.key,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13.5,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        '${(item.value * 100 / totalExpense).round()}%',
                                        style: TextStyle(
                                          color: muted,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(99),
                                    child: LinearProgressIndicator(
                                      value: item.value / totalExpense,
                                      minHeight: 7,
                                      backgroundColor:
                                          colors.surfaceContainerHighest,
                                      color: colors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                ],
              ),
            ),
          ],
        ],
      );
    },
  );
}
