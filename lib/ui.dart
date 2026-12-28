import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

const green = Color(0xff006c55);
const ink = Color(0xff142f2a);
const muted = Color(0xff526c65);
const line = Color(0xffdfe9e5);
const coral = Color(0xffba4434);
final rupiah = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
);
String money(num amount, bool hidden) =>
    hidden ? 'Rp ••••••' : rupiah.format(amount);
final panel = BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(20),
  border: Border.all(color: line),
);
final appTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: green,
    primary: green,
    surface: Colors.white,
    onSurface: ink,
  ),
  scaffoldBackgroundColor: const Color(0xfff4f7f6),
  dividerColor: line,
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
      borderSide: const BorderSide(color: line),
    ),
  ),
);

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
