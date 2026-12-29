import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import '../models/budget.dart';
import '../models/transaction_model.dart';
import '../ui.dart';

final _categories = [...expenseCategories.keys, 'Lainnya'];
Box<int> get _limits => Hive.box<int>('budgets');

List<Budget> _monthly(DateTime month, Box<TransactionModel> transactions) {
  final limits = <String, int>{};
  for (final category in _categories) {
    final limit = _limits.get(Budget.key(month, category));
    if (limit != null) limits[category] = limit;
  }
  return Budget.monthly(month, limits, transactions.values);
}

class BudgetSummary extends StatelessWidget {
  const BudgetSummary({
    super.key,
    required this.transactions,
    required this.hidden,
    required this.open,
  });
  final Box<TransactionModel> transactions;
  final bool hidden;
  final VoidCallback open;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: _limits.listenable(),
    builder: (context, _, _) {
      final items = _monthly(DateTime.now(), transactions);
      if (items.isEmpty) return const SizedBox.shrink();
      final spent = items.fold<double>(0, (total, b) => total + b.spent);
      final limit = items.fold<int>(0, (total, b) => total + b.limit);
      final alerts = items.where((b) => b.usage >= 0.8).length;
      return Card.outlined(
        margin: const EdgeInsets.only(top: 12),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          onTap: open,
          leading: const Icon(Icons.savings_outlined),
          title: const Text('Anggaran bulan ini'),
          subtitle: Text(
            hidden
                ? money(spent, true)
                : '${money(spent, false)} dari ${money(limit, false)}${alerts > 0 ? '\n$alerts kategori terpakai ≥ 80%' : ''}',
          ),
          trailing: const Icon(Icons.chevron_right),
        ),
      );
    },
  );
}

class Budgets extends StatefulWidget {
  const Budgets({
    super.key,
    required this.transactions,
    required this.hidden,
    required this.toggle,
  });
  final Box<TransactionModel> transactions;
  final bool hidden;
  final VoidCallback toggle;

  @override
  State<Budgets> createState() => _BudgetsState();
}

class _BudgetsState extends State<Budgets> {
  DateTime month = DateUtils.addMonthsToMonthDate(DateTime.now(), 0);

  void move(int offset) =>
      setState(() => month = DateUtils.addMonthsToMonthDate(month, offset));

  Future<void> edit(List<String> options, [Budget? budget]) async {
    final form = GlobalKey<FormState>();
    var category = options.first;
    var amount = '';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: Text(budget == null ? 'Tambah anggaran' : 'Edit anggaran'),
        content: Form(
          key: form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(DateFormat.yMMMM('id_ID').format(month)),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: category,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Kategori'),
                items: [
                  for (final name in options)
                    DropdownMenuItem(value: name, child: Text(name)),
                ],
                onChanged: budget == null ? (value) => category = value! : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: budget?.limit.toString(),
                obscureText: widget.hidden,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Batas anggaran',
                  prefixText: 'Rp ',
                ),
                validator: validateAmount,
                onSaved: (value) => amount = value!.trim().replaceAll('.', ''),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (!form.currentState!.validate()) return;
              form.currentState!.save();
              Navigator.pop(ctx, true);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (confirmed == true) await persist(category, int.parse(amount));
  }

  Future<void> remove(String category) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus anggaran?'),
        content: Text(
          'Anggaran $category untuk ${DateFormat.yMMMM('id_ID').format(month)} akan dihapus. Riwayat transaksi tetap tersimpan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed == true) await persist(category, null);
  }

  Future<void> persist(String category, int? limit) async {
    final key = Budget.key(month, category);
    try {
      if (limit == null) {
        await _limits.delete(key);
      } else {
        await _limits.put(key, limit);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal memperbarui anggaran. Coba lagi.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([
      widget.transactions.listenable(),
      _limits.listenable(),
    ]),
    builder: (context, _) {
      final items = _monthly(month, widget.transactions);
      final available = _categories
          .where((name) => !items.any((b) => b.category == name))
          .toList();
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Anggaran bulanan',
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
          Row(
            children: [
              IconButton(
                tooltip: 'Bulan sebelumnya',
                onPressed: month.year == 1900 && month.month == 1
                    ? null
                    : () => move(-1),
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
                onPressed: () => move(1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (available.isNotEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                onPressed: () => edit(available),
                icon: const Icon(Icons.add),
                label: const Text('Tambah anggaran'),
              ),
            ),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 36),
              child: Text(
                'Belum ada anggaran untuk bulan ini.',
                textAlign: TextAlign.center,
              ),
            ),
          for (final b in items) card(context, b),
        ],
      );
    },
  );

  Widget card(BuildContext context, Budget b) {
    final colors = Theme.of(context).colorScheme;
    final color = b.usage >= 1
        ? colors.error
        : b.usage >= 0.8
        ? (colors.brightness == Brightness.dark
              ? Colors.amber
              : Colors.orange.shade900)
        : colors.primary;
    final remaining = b.limit - b.spent;
    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(16),
      decoration: panel(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(categories[b.category]),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  b.category,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Opsi anggaran ${b.category}',
                onSelected: (action) => action == 'edit'
                    ? edit([b.category], b)
                    : remove(b.category),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Edit anggaran')),
                  PopupMenuItem(value: 'delete', child: Text('Hapus anggaran')),
                ],
              ),
            ],
          ),
          Text(
            '${money(b.spent, widget.hidden)} dari ${money(b.limit, widget.hidden)}',
          ),
          if (!widget.hidden) ...[
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: b.usage.clamp(0, 1),
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
              color: color,
            ),
            const SizedBox(height: 10),
            Text(
              '${(b.spent * 100 / b.limit).floor()}% • ${b.status}',
              style: TextStyle(color: color, fontWeight: FontWeight.w600),
            ),
            Text(
              '${remaining < 0 ? 'Lebih' : 'Sisa'} ${money(remaining.abs(), false)}',
            ),
          ],
        ],
      ),
    );
  }
}
