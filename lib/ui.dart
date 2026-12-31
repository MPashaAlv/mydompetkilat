import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

const green = Color(0xff0f9b9e);
const teal = Color(0xff12b3c4);
const tealDark = Color(0xff0a6f7a);
const ink = Color(0xff14343b);
const line = Color(0xffdcecef);
const mint = Color(0xffeaf8fa);
const mintSoft = Color(0xfff4fbfc);
const coral = Color(0xffe56c60);
const gold = Color(0xfff4b63f);
const mascotAsset = 'assets/images/mascot.png';

final rupiah = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
);
String money(num amount, bool hidden) =>
    hidden ? 'Rp ••••••' : rupiah.format(amount);

String? validateAmount(String? input) {
  final text = input?.trim() ?? '';
  if (!RegExp(r'^(?:\d+|\d{1,3}(?:\.\d{3})+)$').hasMatch(text)) {
    return 'Gunakan angka, misalnya 25.000';
  }
  final value = text.replaceAll('.', '');
  if (value.length > 15) return 'Maksimal 15 digit';
  return int.parse(value) > 0 ? null : 'Nominal harus lebih dari nol';
}

BoxDecoration panel(BuildContext context) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return BoxDecoration(
    color: Theme.of(context).colorScheme.surface,
    borderRadius: BorderRadius.circular(22),
    border: Border.all(color: Theme.of(context).dividerColor),
    boxShadow: dark
        ? null
        : const [
            BoxShadow(
              color: Color(0x0d11707b),
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
  );
}

final lightTheme = buildTheme(false);
final darkTheme = buildTheme(true);

ThemeData buildTheme(bool dark) {
  final border = dark ? const Color(0xff264a51) : line;
  final surface = dark ? const Color(0xff102b31) : Colors.white;
  final background = dark ? const Color(0xff071b20) : const Color(0xfff2fbfc);
  final foreground = dark ? const Color(0xffecfbfc) : ink;
  final muted = dark ? const Color(0xff9fc2c6) : const Color(0xff6a858a);
  final scheme =
      ColorScheme.fromSeed(
        seedColor: teal,
        brightness: dark ? Brightness.dark : Brightness.light,
      ).copyWith(
        primary: dark ? const Color(0xff6ee2ed) : teal,
        onPrimary: dark ? const Color(0xff04272d) : Colors.white,
        secondary: dark ? const Color(0xffffc85c) : gold,
        surface: surface,
        onSurface: foreground,
        onSurfaceVariant: muted,
        error: dark ? const Color(0xffffa69b) : coral,
        surfaceContainerHighest: dark
            ? const Color(0xff16383f)
            : const Color(0xffe5f5f8),
        surfaceContainer: dark
            ? const Color(0xff0d242a)
            : const Color(0xfff2fafb),
      );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: background,
    dividerColor: border,
    appBarTheme: AppBarTheme(
      backgroundColor: background,
      foregroundColor: foreground,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
    ),
    textTheme: ThemeData(brightness: dark ? Brightness.dark : Brightness.light)
        .textTheme
        .apply(bodyColor: foreground, displayColor: foreground),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        side: BorderSide(color: border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? const Color(0xff0c2228) : Colors.white,
      labelStyle: TextStyle(color: muted),
      hintStyle: TextStyle(color: muted),
      prefixIconColor: muted,
      suffixIconColor: muted,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: teal, width: 1.6),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 68,
      elevation: 0,
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: dark ? const Color(0xff1d5963) : const Color(0xffcff3f8),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 11,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
          color: states.contains(WidgetState.selected) ? scheme.primary : muted,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected) ? scheme.primary : muted,
        ),
      ),
    ),
    chipTheme: ChipThemeData(
      side: BorderSide(color: border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      labelStyle: TextStyle(color: foreground, fontWeight: FontWeight.w600),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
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
  const FlowIcon(this.expense, {super.key, this.category, this.size = 22});
  final String? category;
  final bool expense;
  final double size;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final accent = expense ? coral : green;
    return Container(
      width: size * 2.2,
      height: size * 2.2,
      decoration: BoxDecoration(
        color: dark
            ? accent.withValues(alpha: .2)
            : accent.withValues(alpha: .12),
        shape: BoxShape.circle,
      ),
      child: Icon(
        categories[category] ??
            (expense ? Icons.north_east_rounded : Icons.south_west_rounded),
        color: dark
            ? (expense ? const Color(0xffffa69b) : const Color(0xff7fe8d8))
            : accent,
        size: size,
      ),
    );
  }
}

class AppMascot extends StatelessWidget {
  const AppMascot({super.key, this.size = 48, this.showBadge = true});
  final double size;
  final bool showBadge;

  @override
  Widget build(BuildContext context) {
    final image = ClipOval(
      child: Image.asset(
        mascotAsset,
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stack) =>
            Icon(Icons.pets_rounded, size: size * .58, color: teal),
      ),
    );
    if (!showBadge) return SizedBox(width: size, height: size, child: image);
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(color: const Color(0xffcdeef4), width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1a0e7c88),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: image,
    );
  }
}

class SectionHeading extends StatelessWidget {
  const SectionHeading(this.title, {super.key, this.subtitle, this.trailing});
  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                letterSpacing: -.5,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 3),
              Text(
                subtitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
      ?trailing,
    ],
  );
}
