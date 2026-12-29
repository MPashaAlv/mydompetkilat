import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import '../models/transaction_model.dart';
import '../ui.dart';
import 'budgets.dart';
import 'statistics.dart';
import 'summary.dart';
import 'transaction_form.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final box = Hive.box<TransactionModel>('transactions_box');
  bool hidden = false;
  int page = 0;

  void navigate(int index) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => page = index);
  }

  bool? filter;
  DateTime? month;
  String? category;
  final search = TextEditingController();

  void resetFilters() {
    search.clear();
    setState(() {
      filter = null;
      month = null;
      category = null;
    });
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  Future<void> add([TransactionModel? original]) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 520),
      builder: (_) => TransactionForm(box: box, original: original),
    );
    if (saved == true && mounted && original == null) {
      resetFilters();
    }
  }

  Future<void> remove(TransactionModel tx) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus transaksi?'),
        content: Text(
          '“${tx.title}” akan dihapus dari riwayat dan saldo akan dihitung ulang.',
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
    if (confirmed != true) return;
    try {
      await tx.delete();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Transaksi gagal dihapus. Coba lagi.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 720;
    final colors = Theme.of(context).colorScheme;
    final muted = colors.onSurfaceVariant;
    final dark = colors.brightness == Brightness.dark;
    final button = FilledButton.icon(
      onPressed: add,
      icon: const Icon(Icons.add),
      label: const Text('Catat transaksi'),
    );
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 76,
        scrolledUnderElevation: 0,
        titleSpacing: 0,
        title: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 1100),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: green,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.bolt_rounded,
                    color: Color(0xffdbff85),
                    size: 28,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: FittedBox(
                    alignment: Alignment.centerLeft,
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'DompetKilat',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -.7,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: dark ? 'Mode terang' : 'Mode gelap',
                  icon: Icon(
                    dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                  ),
                  onPressed: () =>
                      Hive.box<bool>('appearance').put('dark', !dark),
                ),
                if (wide) ...[
                  for (final item in [
                    'Beranda',
                    'Statistik',
                    'Anggaran',
                  ].indexed)
                    TextButton(
                      onPressed: () => navigate(item.$1),
                      style: TextButton.styleFrom(
                        backgroundColor: page == item.$1
                            ? Theme.of(context).colorScheme.primaryContainer
                            : null,
                      ),
                      child: Text(item.$2),
                    ),
                  const SizedBox(width: 24),
                  button,
                ] else
                  IconButton.filled(
                    onPressed: add,
                    tooltip: 'Catat transaksi',
                    icon: const Icon(Icons.add),
                  ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: page,
              onDestinationSelected: navigate,
              height: 68,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: 'Beranda',
                ),
                NavigationDestination(
                  icon: Icon(Icons.bar_chart_rounded),
                  label: 'Statistik',
                ),
                NavigationDestination(
                  icon: Icon(Icons.savings_outlined),
                  selectedIcon: Icon(Icons.savings),
                  label: 'Anggaran',
                ),
              ],
            ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: page == 2
                  ? Budgets(
                      transactions: box,
                      hidden: hidden,
                      toggle: () => setState(() => hidden = !hidden),
                    )
                  : page == 1
                  ? Statistics(
                      box: box,
                      hidden: hidden,
                      toggle: () => setState(() => hidden = !hidden),
                    )
                  : ValueListenableBuilder(
                      valueListenable: box.listenable(),
                      builder: (context, box, _) {
                        double income = 0, expense = 0, net = 0;
                        final query = search.text.trim().toLowerCase();
                        final filtered =
                            filter != null ||
                            month != null ||
                            category != null ||
                            query.isNotEmpty;
                        final matches = <TransactionModel>[];
                        final months = <DateTime>{};
                        for (final tx in box.values) {
                          months.add(DateTime(tx.date.year, tx.date.month));
                          if (tx.isExpense) {
                            expense += tx.amount;
                          } else {
                            income += tx.amount;
                          }
                          if ((filter == null || filter == tx.isExpense) &&
                              (category == null || tx.category == category) &&
                              (month == null ||
                                  DateUtils.isSameMonth(tx.date, month)) &&
                              (query.isEmpty ||
                                  tx.title.toLowerCase().contains(query) ||
                                  tx.category.toLowerCase().contains(query))) {
                            matches.add(tx);
                            net += tx.isExpense ? -tx.amount : tx.amount;
                          }
                        }
                        matches.sort((a, b) {
                          final byDate = a.date.compareTo(b.date);
                          return byDate == 0 ? a.id.compareTo(b.id) : byDate;
                        });
                        final field = TextField(
                          controller: search,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.search),
                            hintText: 'Cari judul atau kategori',
                            filled: true,
                            fillColor: colors.surface,
                            isDense: true,
                            suffixIcon: search.text.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: 'Hapus pencarian',
                                    icon: const Icon(Icons.close),
                                    onPressed: () => setState(search.clear),
                                  ),
                          ),
                        );
                        const title = Text(
                          'Riwayat transaksi',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -.5,
                          ),
                        );
                        return CustomScrollView(
                          key: const PageStorageKey('beranda'),
                          slivers: [
                            SliverPadding(
                              padding: EdgeInsets.symmetric(
                                horizontal: wide ? 20 : 16,
                              ),
                              sliver: SliverList.builder(
                                itemCount: matches.isEmpty
                                    ? 2
                                    : matches.length + 1,
                                itemBuilder: (ctx, index) {
                                  if (index == 0) {
                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(height: wide ? 32 : 18),
                                        Summary(
                                          income: income,
                                          expense: expense,
                                          hidden: hidden,
                                          toggle: () =>
                                              setState(() => hidden = !hidden),
                                        ),
                                        BudgetSummary(
                                          transactions: box,
                                          hidden: hidden,
                                          open: () => navigate(2),
                                        ),
                                        const SizedBox(height: 28),
                                        if (wide)
                                          Row(
                                            children: [
                                              const Expanded(child: title),
                                              SizedBox(
                                                width: 300,
                                                child: field,
                                              ),
                                            ],
                                          )
                                        else ...[
                                          title,
                                          const SizedBox(height: 14),
                                          field,
                                        ],
                                        const SizedBox(height: 10),
                                        Wrap(
                                          spacing: 8,
                                          children: [
                                            for (final entry
                                                in const <bool?, String>{
                                                  null: 'Semua',
                                                  false: 'Pemasukan',
                                                  true: 'Pengeluaran',
                                                }.entries)
                                              ChoiceChip(
                                                showCheckmark: false,
                                                selected: filter == entry.key,
                                                label: Text(entry.value),
                                                selectedColor: green,
                                                labelStyle: TextStyle(
                                                  color: filter == entry.key
                                                      ? Colors.white
                                                      : colors.onSurface,
                                                ),
                                                side: BorderSide(
                                                  color: Theme.of(context)
                                                      .dividerColor,
                                                ),
                                                shape: const StadiumBorder(),
                                                onSelected: (_) => setState(
                                                  () => filter = entry.key,
                                                ),
                                              ),
                                          ],
                                        ),
                                        Wrap(
                                          spacing: 8,
                                          runSpacing: 4,
                                          children: [
                                            PopupMenuButton<DateTime>(
                                              tooltip: 'Filter bulan',
                                              onSelected: (value) =>
                                                  setState(() => month = value),
                                              itemBuilder: (_) => [
                                                for (final m
                                                    in (months.toList()..sort(
                                                      (a, b) => b.compareTo(a),
                                                    )))
                                                  PopupMenuItem(
                                                    value: m,
                                                    child: Text(
                                                      DateFormat.yMMMM('id_ID')
                                                          .format(m),
                                                    ),
                                                  ),
                                              ],
                                              enabled: months.isNotEmpty,
                                              child: Chip(
                                                avatar: const Icon(
                                                  Icons.calendar_month_outlined,
                                                  size: 18,
                                                ),
                                                label: Text(
                                                  month == null
                                                      ? 'Semua bulan'
                                                      : DateFormat.yMMMM(
                                                          'id_ID',
                                                        ).format(month!),
                                                ),
                                                onDeleted: month == null
                                                    ? null
                                                    : () => setState(
                                                        () => month = null,
                                                      ),
                                              ),
                                            ),
                                            PopupMenuButton<String>(
                                              tooltip: 'Filter kategori',
                                              onSelected: (value) => setState(
                                                () => category = value,
                                              ),
                                              itemBuilder: (_) => [
                                                for (final label
                                                    in categories.keys)
                                                  PopupMenuItem(
                                                    value: label,
                                                    child: Text(label),
                                                  ),
                                              ],
                                              child: Chip(
                                                avatar: const Icon(
                                                  Icons.category_outlined,
                                                  size: 18,
                                                ),
                                                label: Text(
                                                  category ?? 'Semua kategori',
                                                ),
                                                onDeleted: category == null
                                                    ? null
                                                    : () => setState(
                                                        () => category = null,
                                                      ),
                                              ),
                                            ),
                                            if (filtered)
                                              TextButton(
                                                onPressed: resetFilters,
                                                child: const Text(
                                                  'Reset filter',
                                                ),
                                              ),
                                          ],
                                        ),
                                        if (filtered && matches.isNotEmpty)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              top: 8,
                                            ),
                                            child: Text(
                                              '${matches.length} transaksi • Selisih: ${money(net, hidden)}',
                                              style: TextStyle(
                                                color: muted,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        const SizedBox(height: 12),
                                      ],
                                    );
                                  }
                                  if (matches.isEmpty) {
                                    return Container(
                                      decoration: panel(context),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 20,
                                        vertical: 34,
                                      ),
                                      child: Column(
                                        children: [
                                          CircleAvatar(
                                            backgroundColor: const Color(
                                              0xffe2f6ee,
                                            ),
                                            radius: 30,
                                            child: Icon(
                                              box.isEmpty
                                                  ? Icons
                                                        .account_balance_wallet_outlined
                                                  : Icons.search_off,
                                              color: green,
                                              size: 30,
                                            ),
                                          ),
                                          const SizedBox(height: 14),
                                          Text(
                                            box.isEmpty
                                                ? 'Belum ada transaksi'
                                                : 'Transaksi tidak ditemukan',
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            box.isEmpty
                                                ? 'Pilih “Catat transaksi” untuk mulai mencatat keuanganmu.'
                                                : 'Coba kata kunci atau filter lain.',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(color: muted),
                                          ),
                                        ],
                                      ),
                                    );
                                  }
                                  final tx = matches[matches.length - index];
                                  final details = Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        tx.title,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 16,
                                        ),
                                      ),
                                      Text(
                                        '${tx.category} • ${DateFormat.yMMMd('id_ID').format(tx.date)}',
                                        style: TextStyle(
                                          color: muted,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  );
                                  final amount = FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      '${tx.isExpense ? '−' : '+'} ${money(tx.amount, hidden)}',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: tx.isExpense
                                            ? colors.error
                                            : colors.primary,
                                      ),
                                    ),
                                  );
                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    decoration: panel(context),
                                    padding: const EdgeInsets.fromLTRB(
                                      16,
                                      14,
                                      4,
                                      14,
                                    ),
                                    child: Row(
                                      children: [
                                        FlowIcon(
                                          tx.isExpense,
                                          category: tx.category,
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: wide
                                              ? Row(
                                                  children: [
                                                    Expanded(child: details),
                                                    Flexible(
                                                      child: Align(
                                                        alignment: Alignment
                                                            .centerRight,
                                                        child: amount,
                                                      ),
                                                    ),
                                                  ],
                                                )
                                              : Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    details,
                                                    const SizedBox(height: 4),
                                                    amount,
                                                  ],
                                                ),
                                        ),
                                        PopupMenuButton<String>(
                                          tooltip: 'Opsi ${tx.title}',
                                          onSelected: (action) =>
                                              action == 'edit'
                                              ? add(tx)
                                              : remove(tx),
                                          itemBuilder: (_) => const [
                                            PopupMenuItem(
                                              value: 'edit',
                                              child: Text('Edit transaksi'),
                                            ),
                                            PopupMenuItem(
                                              value: 'delete',
                                              child: Text('Hapus transaksi'),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SliverToBoxAdapter(
                              child: SizedBox(height: 32),
                            ),
                          ],
                        );
                      },
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
