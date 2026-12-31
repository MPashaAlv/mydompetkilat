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
      final colors = Theme.of(context).colorScheme;
      final spent = items.fold<double>(0, (total, b) => total + b.spent);
      final limit = items.fold<int>(0, (total, b) => total + b.limit);
      final alerts = items.where((b) => b.usage >= 0.8).length;
      return Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Material(
          color: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: Theme.of(context).dividerColor),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: open,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: teal.withValues(alpha: .13),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.savings_rounded,
                      color: teal,
                      size: 23,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Anggaran bulan ini',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          hidden
                              ? money(spent, true)
                              : '${money(spent, false)} dari ${money(limit, false)}${alerts > 0 ? '\n$alerts kategori terpakai ≥ 80%' : ''}',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: colors.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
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
    final colors = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: Row(
          children: [
            const AppMascot(size: 38),
            const SizedBox(width: 10),
            Expanded(
              child: Text(budget == null ? 'Tambah anggaran' : 'Edit anggaran'),
            ),
          ],
        ),
        content: Form(
          key: form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_month_outlined,
                      size: 17,
                      color: colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          DateFormat.yMMMM('id_ID').format(month),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: category,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Kategori'),
                items: [
                  for (final name in options)
                    DropdownMenuItem(
                      value: name,
                      child: Row(
                        children: [
                          Icon(categories[name], size: 19, color: teal),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(name, overflow: TextOverflow.ellipsis),
                          ),
                        ],
                      ),
                    ),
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
                  hintText: '500.000',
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
            child: Text(
              'Hapus',
              style: TextStyle(color: Theme.of(ctx).colorScheme.error),
            ),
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
      final colors = Theme.of(context).colorScheme;
      final muted = colors.onSurfaceVariant;
      final totalSpent = items.fold<double>(0, (sum, b) => sum + b.spent);
      final totalLimit = items.fold<int>(0, (sum, b) => sum + b.limit);
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
        children: [
          SectionHeading(
            'Anggaran bulanan',
            subtitle: 'Atur batas pengeluaran tiap kategori',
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
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Bulan sebelumnya',
                  onPressed: () => move(-1),
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Expanded(
                  child: Text(
                    DateFormat.yMMMM('id_ID').format(month),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Bulan berikutnya',
                  onPressed: () => move(1),
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
          ),
          if (items.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              decoration: panel(context),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Total terpakai',
                          style: TextStyle(color: muted, fontSize: 12.5),
                        ),
                      ),
                      const AppMascot(size: 38, showBadge: false),
                    ],
                  ),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      widget.hidden
                          ? money(totalSpent, true)
                          : '${money(totalSpent, false)} dari ${money(totalLimit, false)}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -.5,
                      ),
                    ),
                  ),
                  if (!widget.hidden) ...[
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: totalLimit > 0
                            ? (totalSpent / totalLimit).clamp(0, 1)
                            : 0,
                        minHeight: 8,
                        backgroundColor: colors.surfaceContainerHighest,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          if (available.isNotEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                onPressed: () => edit(available),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Tambah anggaran'),
              ),
            ),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Column(
                children: [
                  const AppMascot(size: 82, showBadge: false),
                  const SizedBox(height: 12),
                  Text(
                    'Belum ada anggaran untuk bulan ini.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: muted, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          for (final b in items) card(context, b),
        ],
      );
    },
  );

  Widget card(BuildContext context, Budget b) {
    final colors = Theme.of(context).colorScheme;
    final muted = colors.onSurfaceVariant;
    final dark = colors.brightness == Brightness.dark;
    final color = b.usage >= 1
        ? colors.error
        : b.usage >= 0.8
        ? (dark ? const Color(0xffffc85c) : const Color(0xffc27a08))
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
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(categories[b.category], color: color, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  b.category,
                  style: const TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Opsi anggaran ${b.category}',
                icon: Icon(Icons.more_vert_rounded, color: muted),
                onSelected: (action) => action == 'edit'
                    ? edit([b.category], b)
                    : remove(b.category),
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 18),
                        SizedBox(width: 10),
                        Text('Edit anggaran'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline, size: 18),
                        SizedBox(width: 10),
                        Text('Hapus anggaran'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${money(b.spent, widget.hidden)} dari ${money(b.limit, widget.hidden)}',
            style: TextStyle(
              color: muted,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (!widget.hidden) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: b.usage.clamp(0, 1),
                minHeight: 9,
                backgroundColor: colors.surfaceContainerHighest,
                color: color,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${(b.spent * 100 / b.limit).floor()}% • ${b.status}',
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                    ),
                  ),
                ),
                Text(
                  '${remaining < 0 ? 'Lebih' : 'Sisa'} ${money(remaining.abs(), false)}',
                  style: TextStyle(
                    color: muted,
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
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
