import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import '../models/transaction_model.dart';
import '../ui.dart';

class TransactionForm extends StatefulWidget {
  const TransactionForm({
    super.key,
    required this.box,
    this.original,
    this.initialExpense,
  });
  final TransactionModel? original;
  final Box<TransactionModel> box;
  final bool? initialExpense;
  @override
  State<TransactionForm> createState() => _TransactionFormState();
}

class _TransactionFormState extends State<TransactionForm> {
  final form = GlobalKey<FormState>();
  final title = TextEditingController(), amount = TextEditingController();
  bool expense = true, saving = false, failed = false;
  String category = 'Lainnya';
  DateTime date = DateTime.now();

  Future<void> chooseDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      confirmText: 'Pilih tanggal',
    );
    if (selected != null && mounted) {
      setState(() => date = selected);
    }
  }

  @override
  void initState() {
    super.initState();
    final tx = widget.original;
    if (tx == null) {
      expense = widget.initialExpense ?? true;
      return;
    }
    title.text = tx.title;
    date = tx.date;
    amount.text = tx.amount.toStringAsFixed(0);
    expense = tx.isExpense;
    category = tx.category;
  }

  @override
  void dispose() {
    title.dispose();
    amount.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (saving || !form.currentState!.validate()) return;
    setState(() {
      saving = true;
      failed = false;
    });
    final now = DateTime.now();
    try {
      final original = widget.original;
      final tx = TransactionModel(
        id: original?.id ?? now.toString(),
        title: title.text.trim(),
        amount:
            original != null &&
                amount.text == original.amount.toStringAsFixed(0)
            ? original.amount
            : double.parse(amount.text.replaceAll('.', '')),
        date: date,
        isExpense: expense,
        category: category,
      );
      if (original == null) {
        await widget.box.add(tx);
      } else {
        await widget.box.put(original.key, tx);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() {
          saving = false;
          failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final accent = expense ? coral : green;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        4,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      child: SafeArea(
        top: false,
        child: Form(
          key: form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  AppMascot(size: 44),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.original == null
                              ? 'Catat transaksi'
                              : 'Edit transaksi',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 21,
                            letterSpacing: -.5,
                          ),
                        ),
                        Text(
                          'Lengkapi detail transaksi keuanganmu',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    tooltip: 'Tutup',
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: SegmentedButton<bool>(
                  showSelectedIcon: false,
                  style: ButtonStyle(
                    side: const WidgetStatePropertyAll(BorderSide.none),
                    backgroundColor: WidgetStateProperty.resolveWith(
                      (states) => states.contains(WidgetState.selected)
                          ? (expense ? coral : green)
                          : Colors.transparent,
                    ),
                    foregroundColor: WidgetStateProperty.resolveWith(
                      (states) => states.contains(WidgetState.selected)
                          ? Colors.white
                          : colors.onSurfaceVariant,
                    ),
                    shape: WidgetStatePropertyAll(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  segments: const [
                    ButtonSegment(
                      value: true,
                      icon: Icon(Icons.north_east_rounded, size: 17),
                      label: Text('Pengeluaran'),
                    ),
                    ButtonSegment(
                      value: false,
                      icon: Icon(Icons.south_west_rounded, size: 17),
                      label: Text('Pemasukan'),
                    ),
                  ],
                  selected: {expense},
                  onSelectionChanged: (v) => setState(() {
                    expense = v.first;
                    category = 'Lainnya';
                  }),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Nominal',
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: amount,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                inputFormatters: [LengthLimitingTextInputFormatter(19)],
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: accent,
                ),
                decoration: const InputDecoration(
                  prefixText: 'Rp ',
                  hintText: '25.000',
                ),
                validator: validateAmount,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                key: ValueKey(expense),
                initialValue: category,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Kategori'),
                items: [
                  for (final label in [
                    ...(expense ? expenseCategories : incomeCategories).keys,
                    'Lainnya',
                  ])
                    DropdownMenuItem(
                      value: label,
                      child: Row(
                        children: [
                          Icon(categories[label], size: 20, color: accent),
                          const SizedBox(width: 10),
                          Text(label),
                        ],
                      ),
                    ),
                ],
                onChanged: (value) => setState(() => category = value!),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: title,
                decoration: InputDecoration(
                  labelText: 'Catatan',
                  hintText: expense ? 'Contoh: Makan siang' : 'Contoh: Gaji',
                  prefixIcon: const Icon(Icons.edit_note_rounded),
                ),
                validator: (v) =>
                    v!.trim().isEmpty ? 'Isi catatan transaksi' : null,
                onFieldSubmitted: (_) => save(),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: chooseDate,
                icon: const Icon(Icons.calendar_today_outlined, size: 18),
                label: Text(DateFormat.yMMMMd('id_ID').format(date)),
              ),
              if (failed) ...[
                const SizedBox(height: 8),
                Text(
                  'Gagal menyimpan. Silakan coba lagi.',
                  style: TextStyle(color: colors.error),
                ),
              ],
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed: saving ? null : save,
                icon: Icon(
                  widget.original == null
                      ? Icons.check_circle_outline_rounded
                      : Icons.save_outlined,
                ),
                label: Text(
                  saving
                      ? 'Menyimpan…'
                      : widget.original == null
                      ? 'Simpan transaksi'
                      : 'Simpan perubahan',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
