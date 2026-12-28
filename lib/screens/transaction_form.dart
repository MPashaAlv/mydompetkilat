import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import '../models/transaction_model.dart';
import '../ui.dart';

class TransactionForm extends StatefulWidget {
  const TransactionForm({super.key, required this.box, this.original});
  final TransactionModel? original;
  final Box<TransactionModel> box;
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
    if (tx == null) return;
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
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(
      20,
      16,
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
                Expanded(
                  child: Text(
                    widget.original == null
                        ? 'Catat transaksi'
                        : 'Edit transaksi',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 21,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  tooltip: 'Tutup',
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: true, label: Text('Pengeluaran')),
                ButtonSegment(value: false, label: Text('Pemasukan')),
              ],
              selected: {expense},
              onSelectionChanged: (v) => setState(() {
                expense = v.first;
                category = 'Lainnya';
              }),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: amount,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              inputFormatters: [LengthLimitingTextInputFormatter(19)],
              decoration: const InputDecoration(
                labelText: 'Nominal',
                prefixText: 'Rp ',
                hintText: '25.000',
              ),
              validator: (s) {
                final text = s?.trim() ?? '';
                if (!RegExp(r'^(?:\d+|\d{1,3}(?:\.\d{3})+)$').hasMatch(text)) {
                  return 'Gunakan angka, misalnya 25.000';
                }
                final value = text.replaceAll('.', '');
                if (value.length > 15) return 'Maksimal 15 digit';
                return int.parse(value) > 0
                    ? null
                    : 'Nominal harus lebih dari nol';
              },
            ),
            const SizedBox(height: 18),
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
                        Icon(categories[label], size: 20),
                        const SizedBox(width: 10),
                        Text(label),
                      ],
                    ),
                  ),
              ],
              onChanged: (value) => setState(() => category = value!),
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: title,
              decoration: InputDecoration(
                labelText: 'Catatan',
                hintText: expense ? 'Contoh: Makan siang' : 'Contoh: Gaji',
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
            if (failed) const Text('Gagal menyimpan. Silakan coba lagi.'),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: saving ? null : save,
              child: Text(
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
