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

String? validateAmount(String? input) {
  final text = input?.trim() ?? '';
  if (!RegExp(r'^(?:\d+|\d{1,3}(?:\.\d{3})+)$').hasMatch(text)) {
    return 'Gunakan angka, misalnya 25.000';
  }
  final value = text.replaceAll('.', '');
  if (value.length > 15) return 'Maksimal 15 digit';
  return int.parse(value) > 0 ? null : 'Nominal harus lebih dari nol';
}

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

const expenseCategories = {
  'Makanan': Icons.restaurant_rounded,
  'Transportasi': Icons.directions_car_outlined,
  'Belanja': Icons.shopping_bag_outlined,
  'Tagihan': Icons.receipt_long_outlined,
  'Kesehatan': Icons.medical_services_outlined,
};
const incomeCategories = {
  'Gaji': Icons.work_outline,
  'Usaha': Icons.storefront_outlined,
  'Bonus': Icons.card_giftcard,
  'Investasi': Icons.trending_up,
};
const categories = {
  ...expenseCategories,
  ...incomeCategories,
  'Lainnya': Icons.category_outlined,
};

class FlowIcon extends StatelessWidget {
  const FlowIcon(this.expense, {super.key, this.category});
  final String? category;
  final bool expense;
  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: 22,
    backgroundColor: expense
        ? const Color(0xffffede8)
        : const Color(0xffdcf7ec),
    child: Icon(
      categories[category] ??
          (expense ? Icons.north_east_rounded : Icons.south_west_rounded),
      color: expense ? coral : green,
    ),
  );
}
