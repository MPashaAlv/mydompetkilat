import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import '../models/transaction_model.dart';
import '../ui.dart';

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
      double income = 0, expense = 0;
      int count = 0;
      for (final tx in box.values) {
        if (!DateUtils.isSameMonth(tx.date, month)) continue;
        count++;
        if (tx.isExpense) {
          expense += tx.amount;
        } else {
          income += tx.amount;
        }
      }
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Arus kas',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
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
            ],
          ),
          const SizedBox(height: 12),
          Container(
            decoration: panel,
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Bulan sebelumnya',
                      onPressed: () => move(-1),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: Text(
                        DateFormat.yMMMM('id_ID').format(month),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Bulan berikutnya',
                      onPressed: DateUtils.isSameMonth(month, DateTime.now())
                          ? null
                          : () => move(1),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text('Selisih • $count transaksi'),
                FittedBox(
                  child: Text(
                    money(income - expense, widget.hidden),
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Divider(height: 36),
                for (final out in [false, true])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        FlowIcon(out),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(out ? 'Pengeluaran' : 'Pemasukan'),
                        ),
                        Flexible(
                          child: FittedBox(
                            child: Text(
                              money(out ? expense : income, widget.hidden),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (count == 0)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'Belum ada transaksi bulan ini.',
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ),
          ),
        ],
      );
    },
  );
}
