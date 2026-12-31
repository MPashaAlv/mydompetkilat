import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import '../models/transaction_model.dart';
import '../ui.dart';
import 'budgets.dart';
import 'profile.dart';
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

  Future<void> add([TransactionModel? original, bool? initialExpense]) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      constraints: const BoxConstraints(maxWidth: 540),
      builder: (_) => TransactionForm(
        box: box,
        original: original,
        initialExpense: initialExpense,
      ),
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

  Future<void> setDark(bool dark) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await Hive.box<bool>('appearance').put('dark', dark);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 880;
    final colors = Theme.of(context).colorScheme;
    final muted = colors.onSurfaceVariant;
    final dark = colors.brightness == Brightness.dark;
    final button = FilledButton.icon(
      onPressed: add,
      icon: const Icon(Icons.add_rounded),
      label: const Text('Catat transaksi'),
    );
    const tabs = ['Beranda', 'Statistik', 'Anggaran', 'Profil'];
    const tabIcons = [
      (Icons.home_outlined, Icons.home_rounded),
      (Icons.insert_chart_outlined_rounded, Icons.insert_chart_rounded),
      (Icons.savings_outlined, Icons.savings_rounded),
      (Icons.person_outline_rounded, Icons.person_rounded),
    ];
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 76,
        scrolledUnderElevation: 0,
        titleSpacing: 0,
        title: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 1100),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const AppMascot(size: 44),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: RichText(
                          text: TextSpan(
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 19,
                              letterSpacing: -.7,
                              color: dark ? const Color(0xffecfbfc) : ink,
                            ),
                            children: [
                              TextSpan(
                                text: 'my',
                                style: TextStyle(color: colors.primary),
                              ),
                              const TextSpan(text: 'dompetkilat'),
                            ],
                          ),
                        ),
                      ),
                      Text(
                        'Smart Financial Companion',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: muted,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: dark ? 'Mode terang' : 'Mode gelap',
                  onPressed: () => setDark(!dark),
                  icon: Icon(
                    dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                  ),
                ),
                if (wide) ...[
                  const SizedBox(width: 4),
                  for (final item in tabs.indexed)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: TextButton(
                        onPressed: () => navigate(item.$1),
                        style: TextButton.styleFrom(
                          foregroundColor: page == item.$1
                              ? colors.primary
                              : muted,
                          backgroundColor: page == item.$1
                              ? colors.primary.withValues(alpha: .1)
                              : null,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          item.$2,
                          style: TextStyle(
                            fontWeight: page == item.$1
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(width: 12),
                  button,
                ] else
                  IconButton.filled(
                    onPressed: add,
                    tooltip: 'Catat transaksi',
                    icon: const Icon(Icons.add_rounded),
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
              destinations: [
                for (final item in tabs.indexed)
                  NavigationDestination(
                    icon: Icon(tabIcons[item.$1].$1),
                    selectedIcon: Icon(tabIcons[item.$1].$2),
                    label: item.$2,
                  ),
              ],
            ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: page == 3
                  ? ProfilePage(
                      transactions: box,
                      hidden: hidden,
                      toggleHidden: () => setState(() => hidden = !hidden),
                      dark: dark,
                      setDark: setDark,
                    )
                  : page == 2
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
                      key: const ValueKey('home'),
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
                            prefixIcon: const Icon(Icons.search_rounded),
                            hintText: 'Cari judul atau kategori',
                            filled: true,
                            fillColor: colors.surface,
                            isDense: true,
                            suffixIcon: search.text.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: 'Hapus pencarian',
                                    icon: const Icon(Icons.close_rounded),
                                    onPressed: () => setState(search.clear),
                                  ),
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
                                        SizedBox(height: wide ? 18 : 10),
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
                                        const SizedBox(height: 18),
                                        _QuickActions(
                                          onIncome: () => add(null, false),
                                          onExpense: () => add(null, true),
                                          onBudget: () => navigate(2),
                                        ),
                                        const SizedBox(height: 22),
                                        if (wide)
                                          SectionHeading(
                                            'Riwayat transaksi',
                                            subtitle: 'Pantau dan kelola semua catatan keuanganmu',
                                            trailing: SizedBox(
                                              width: 320,
                                              child: field,
                                            ),
                                          )
                                        else ...[
                                          const SectionHeading(
                                            'Riwayat transaksi',
                                            subtitle: 'Pantau dan kelola semua catatan keuanganmu',
                                          ),
                                          const SizedBox(height: 12),
                                          field,
                                        ],
                                        const SizedBox(height: 12),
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
                                                selectedColor: colors.primary,
                                                backgroundColor: colors.surface,
                                                labelStyle: TextStyle(
                                                  color: filter == entry.key
                                                      ? colors.onPrimary
                                                      : colors.onSurface,
                                                  fontWeight: FontWeight.w600,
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
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(16),
                                              ),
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
                                                shape: const StadiumBorder(),
                                                backgroundColor: colors.surface,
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
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(16),
                                              ),
                                              onSelected: (value) => setState(
                                                () => category = value,
                                              ),
                                              itemBuilder: (_) => [
                                                for (final label
                                                    in categories.keys)
                                                  PopupMenuItem(
                                                    value: label,
                                                    child: Row(
                                                      children: [
                                                        Icon(
                                                          categories[label],
                                                          size: 18,
                                                        ),
                                                        const SizedBox(
                                                          width: 10,
                                                        ),
                                                        Text(label),
                                                      ],
                                                    ),
                                                  ),
                                              ],
                                              child: Chip(
                                                shape: const StadiumBorder(),
                                                backgroundColor: colors.surface,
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
                                              TextButton.icon(
                                                onPressed: resetFilters,
                                                icon: const Icon(
                                                  Icons.restart_alt_rounded,
                                                  size: 18,
                                                ),
                                                label: const Text(
                                                  'Reset filter',
                                                ),
                                              ),
                                          ],
                                        ),
                                        if (filtered && matches.isNotEmpty)
                                          Container(
                                            margin: const EdgeInsets.only(
                                              top: 8,
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 8,
                                            ),
                                            decoration: BoxDecoration(
                                              color: colors.primary.withValues(
                                                alpha: .1,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              '${matches.length} transaksi • Selisih: ${money(net, hidden)}',
                                              style: TextStyle(
                                                color: colors.primary,
                                                fontWeight: FontWeight.w700,
                                                fontSize: 12.5,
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
                                        vertical: 32,
                                      ),
                                      child: Column(
                                        children: [
                                          AppMascot(size: 78, showBadge: false),
                                          const SizedBox(height: 12),
                                          Text(
                                            box.isEmpty
                                                ? 'Belum ada transaksi'
                                                : 'Transaksi tidak ditemukan',
                                            textAlign: TextAlign.center,
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w800,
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
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15.5,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${tx.category} • ${DateFormat.yMMMd('id_ID').format(tx.date)}',
                                        style: TextStyle(
                                          color: muted,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                    ],
                                  );
                                  final amount = FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      '${tx.isExpense ? '−' : '+'} ${money(tx.amount, hidden)}',
                                      style: TextStyle(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w800,
                                        color: tx.isExpense
                                            ? colors.error
                                            : colors.primary,
                                      ),
                                    ),
                                  );
                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 10),
                                    decoration: panel(context),
                                    padding: const EdgeInsets.fromLTRB(
                                      14,
                                      13,
                                      2,
                                      13,
                                    ),
                                    child: Row(
                                      children: [
                                        FlowIcon(
                                          tx.isExpense,
                                          category: tx.category,
                                          size: 20,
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
                                          icon: Icon(
                                            Icons.more_vert_rounded,
                                            color: muted,
                                          ),
                                          onSelected: (action) =>
                                              action == 'edit'
                                              ? add(tx)
                                              : remove(tx),
                                          itemBuilder: (_) => const [
                                            PopupMenuItem(
                                              value: 'edit',
                                              child: Row(
                                                children: [
                                                  Icon(
                                                    Icons.edit_outlined,
                                                    size: 18,
                                                  ),
                                                  SizedBox(width: 10),
                                                  Text('Edit transaksi'),
                                                ],
                                              ),
                                            ),
                                            PopupMenuItem(
                                              value: 'delete',
                                              child: Row(
                                                children: [
                                                  Icon(
                                                    Icons.delete_outline,
                                                    size: 18,
                                                  ),
                                                  SizedBox(width: 10),
                                                  Text('Hapus transaksi'),
                                                ],
                                              ),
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

class _QuickActions extends StatelessWidget {
  const _QuickActions({
    required this.onIncome,
    required this.onExpense,
    required this.onBudget,
  });
  final VoidCallback onIncome, onExpense, onBudget;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final actions = [
      (Icons.south_west_rounded, 'Tambah masuk', onIncome, green),
      (Icons.north_east_rounded, 'Tambah keluar', onExpense, coral),
      (Icons.savings_outlined, 'Lihat anggaran', onBudget, teal),
    ];
    return Row(
      children: [
        for (final action in actions)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Material(
                color: colors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(color: Theme.of(context).dividerColor),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: action.$3,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 4,
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: action.$4.withValues(alpha: .13),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(action.$1, color: action.$4, size: 21),
                        ),
                        const SizedBox(height: 7),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            action.$2,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
