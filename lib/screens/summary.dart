import 'package:flutter/material.dart';

import '../ui.dart';

class Summary extends StatelessWidget {
  const Summary({
    super.key,
    required this.income,
    required this.expense,
    required this.hidden,
    required this.toggle,
  });
  final double income, expense;
  final bool hidden;
  final VoidCallback toggle;

  Widget flow(BuildContext context, bool out, bool compact) {
    final colors = Theme.of(context).colorScheme;
    final muted = colors.onSurfaceVariant;
    final accent = out ? coral : green;
    final labels = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          out ? 'Pengeluaran' : 'Pemasukan',
          style: TextStyle(fontSize: 12.5, color: muted),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            money(out ? expense : income, hidden),
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: compact ? 17 : 21,
              color: accent,
              letterSpacing: -.4,
            ),
          ),
        ),
      ],
    );
    if (compact) {
      return Container(
        decoration: panel(context),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FlowIcon(out, size: 19),
            const SizedBox(height: 10),
            labels,
          ],
        ),
      );
    }
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            FlowIcon(out),
            const SizedBox(width: 14),
            Expanded(child: labels),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final compact = c.maxWidth < 800;
      final dark = Theme.of(context).brightness == Brightness.dark;
      final titleColor = dark ? const Color(0xffe8fbfd) : ink;
      final subColor = dark ? const Color(0xff9ccbd1) : const Color(0xff4f7a82);
      final balance = Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: dark
                ? const [Color(0xff17444d), Color(0xff0c272e)]
                : const [Color(0xffd4f5fa), Color(0xfff3fdff)],
          ),
          border: Border.all(
            color: dark ? const Color(0xff275b65) : const Color(0xffc4edf4),
          ),
          boxShadow: dark
              ? null
              : const [
                  BoxShadow(
                    color: Color(0x14118a99),
                    blurRadius: 22,
                    offset: Offset(0, 10),
                  ),
                ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: compact ? -26 : -8,
              bottom: compact ? -32 : -22,
              child: Container(
                width: compact ? 135 : 230,
                height: compact ? 135 : 230,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: (dark ? teal : Colors.white).withValues(
                    alpha: dark ? .12 : .55,
                  ),
                ),
              ),
            ),
            Positioned(
              left: compact ? -38 : 120,
              top: compact ? -42 : -70,
              child: Container(
                width: compact ? 100 : 170,
                height: compact ? 100 : 170,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: teal.withValues(alpha: dark ? .09 : .08),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                compact ? 18 : 28,
                compact ? 16 : 24,
                compact ? 10 : 20,
                compact ? 18 : 26,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                'Total saldo',
                                style: TextStyle(
                                  color: subColor,
                                  fontSize: compact ? 13 : 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              constraints: const BoxConstraints(
                                minWidth: 34,
                                minHeight: 34,
                              ),
                              onPressed: toggle,
                              tooltip: hidden
                                  ? 'Tampilkan nominal'
                                  : 'Sembunyikan nominal',
                              icon: Icon(
                                hidden
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                size: 19,
                                color: subColor,
                              ),
                            ),
                          ],
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            money(income - expense, hidden),
                            style: TextStyle(
                              color: titleColor,
                              fontSize: compact ? 30 : 42,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1.2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color:
                                (dark ? const Color(0xff10343b) : Colors.white)
                                    .withValues(alpha: .8),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            'Semua transaksi',
                            style: TextStyle(
                              color: subColor,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: compact ? 4 : 14),
                  AppMascot(size: compact ? 92 : 140, showBadge: false),
                ],
              ),
            ),
          ],
        ),
      );
      if (compact) {
        return Column(
          children: [
            balance,
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: flow(context, false, true)),
                const SizedBox(width: 12),
                Expanded(child: flow(context, true, true)),
              ],
            ),
          ],
        );
      }
      final totals = Container(
        decoration: panel(context),
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final out in [false, true]) ...[
              if (out) const Divider(height: 26),
              Row(children: [flow(context, out, false)]),
            ],
          ],
        ),
      );
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: 3, child: balance),
            const SizedBox(width: 18),
            Expanded(flex: 2, child: totals),
          ],
        ),
      );
    },
  );
}
