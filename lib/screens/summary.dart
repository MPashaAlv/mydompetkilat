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

  Widget flow(bool out, bool compact) {
    final labels = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          out ? 'Pengeluaran' : 'Pemasukan',
          style: const TextStyle(color: muted, fontSize: 13),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            money(out ? expense : income, hidden),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: compact ? 18 : 22,
            ),
          ),
        ),
      ],
    );
    return Expanded(
      child: compact
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [FlowIcon(out), const SizedBox(height: 10), labels],
            )
          : Row(
              children: [
                FlowIcon(out),
                const SizedBox(width: 14),
                Expanded(child: labels),
              ],
            ),
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final compact = c.maxWidth < 800;
      final balance = Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            colors: [Color(0xff004b40), Color(0xff09846c)],
          ),
        ),
        child: CustomPaint(
          painter: const _Hills(),
          child: Padding(
            padding: EdgeInsets.fromLTRB(compact ? 20 : 30, 20, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    const Text(
                      'Total saldo',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                    IconButton(
                      onPressed: toggle,
                      tooltip: hidden
                          ? 'Tampilkan nominal'
                          : 'Sembunyikan nominal',
                      icon: Icon(
                        hidden
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 20,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    money(income - expense, hidden),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: compact ? 34 : 44,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -1,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Semua transaksi',
                  style: TextStyle(color: Color(0xffd5f8ed)),
                ),
              ],
            ),
          ),
        ),
      );
      final totals = Container(
        decoration: panel,
        padding: EdgeInsets.all(compact ? 16 : 24),
        child: compact
            ? Row(
                children: [
                  flow(false, true),
                  const SizedBox(width: 12),
                  flow(true, true),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final out in [false, true]) ...[
                    if (out) const Divider(height: 32, color: line),
                    Row(children: [flow(out, false)]),
                  ],
                ],
              ),
      );
      if (compact) {
        return Column(children: [balance, const SizedBox(height: 12), totals]);
      }
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: 3, child: balance),
            const SizedBox(width: 20),
            Expanded(flex: 2, child: totals),
          ],
        ),
      );
    },
  );
}

class _Hills extends CustomPainter {
  const _Hills();
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final p = Paint();
    canvas.drawCircle(
      Offset(w * .83, h * .37),
      h * .14,
      p..color = const Color(0xffffdf91),
    );
    for (final (i, color) in [
      0xff39ab8b,
      0xff1c9076,
      0xff0c715e,
      0xff005347,
    ].indexed) {
      final y = h * (.28 + .17 * i);
      final path = Path()
        ..moveTo(w, y)
        ..quadraticBezierTo(w * (.88 - .04 * i), y - 10, w * .73, y + h * .23)
        ..quadraticBezierTo(w * .55, y + h * .5, w * .24, h + 12)
        ..lineTo(w, h + 12)
        ..close();
      canvas.drawPath(path, p..color = Color(color));
    }
    for (final (x, y) in [(.89, .72), (.93, .68), (.96, .73), (.72, .9)]) {
      canvas.drawPath(
        Path()
          ..moveTo(w * x, h * y - 28)
          ..lineTo(w * x - 9, h * y + 15)
          ..lineTo(w * x + 9, h * y + 15)
          ..close(),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_Hills oldDelegate) => false;
}
