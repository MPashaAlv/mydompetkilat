import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

const green = Color(0xff006c55);
const ink = Color(0xff142f2a);
const line = Color(0xffdfe9e5);
const coral = Color(0xffba4434);
final rupiah = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
);
String money(num amount, bool hidden) =>
    hidden ? 'Rp ••••••' : rupiah.format(amount);
BoxDecoration panel(BuildContext context) => BoxDecoration(
  color: Theme.of(context).colorScheme.surface,
  borderRadius: BorderRadius.circular(20),
  border: Border.all(color: Theme.of(context).dividerColor),
);
final lightTheme = buildTheme(false);
final darkTheme = buildTheme(true);
ThemeData buildTheme(bool dark) {
  final border = dark ? const Color(0xff354843) : line;
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: green,
      brightness: dark ? Brightness.dark : Brightness.light,
      primary: dark ? const Color(0xff7fe5c5) : green,
      error: dark ? const Color(0xffffa499) : coral,
      surface: dark ? const Color(0xff162923) : Colors.white,
      onSurface: dark ? const Color(0xffedf8f4) : ink,
    ),
    scaffoldBackgroundColor: dark
        ? const Color(0xff0c1916)
        : const Color(0xfff4f7f6),
    dividerColor: border,
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: border),
      ),
    ),
  );
}

class FlowIcon extends StatelessWidget {
  const FlowIcon(this.expense, {super.key});
  final bool expense;
  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: 22,
    backgroundColor: expense
        ? const Color(0xffffede8)
        : const Color(0xffdcf7ec),
    child: Icon(
      expense ? Icons.north_east_rounded : Icons.south_west_rounded,
      color: expense ? coral : green,
    ),
  );
}
