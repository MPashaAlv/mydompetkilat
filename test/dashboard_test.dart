import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:mydompetkilat/main.dart';
import 'package:mydompetkilat/models/transaction_model.dart';
import 'package:mydompetkilat/screens/cash_chart.dart';

void main() {
  late Box<TransactionModel> box;
  setUpAll(() async {
    Hive.registerAdapter(TransactionModelAdapter());
    await Hive.openBox<bool>('appearance', bytes: Uint8List(0));
    await Hive.openBox<int>('budgets', bytes: Uint8List(0));
    box = await Hive.openBox<TransactionModel>(
      'transactions_box',
      bytes: Uint8List(0),
    );
    await box.add(
      TransactionModel(
        id: '1',
        title: 'Gaji',
        amount: 100000,
        date: DateTime(2026, 1, 5),
        isExpense: false,
      ),
    );
  });
  tearDownAll(() async {
    await Hive.close();
  });

  test(
    'Periode enam bulan lintas tahun mengecualikan transaksi di luar rentang',
    () {
      final series = monthlyFlows([
        ...box.values,
        for (final month in [7, 8, 12, 14])
          TransactionModel(
            id: '$month',
            title: 'Belanja',
            amount: 10,
            date: DateTime(2025, month),
            isExpense: true,
          ),
      ], DateTime(2026, 1));
      expect(series.map((m) => m.expense), [10, 0, 0, 0, 10, 0]);
      expect(series.last.income, 100000);
    },
  );

  testWidgets('Filter gabungan, pencarian kategori dan privasi selisih', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 1400);
    addTearDown(tester.view.reset);
    final key = await box.add(
      TransactionModel(
        id: '2',
        title: 'Kopi',
        category: 'Makanan',
        amount: 15000,
        date: DateTime(2025, 1, 2),
        isExpense: true,
      ),
    );
    addTearDown(() => box.delete(key));
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    Future<void> tap(String label) async {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    await tap('Semua bulan');
    await tap('Januari 2026');
    expect(find.text('Kopi'), findsNothing);
    expect(find.text('1 transaksi • Selisih: Rp 100.000'), findsOneWidget);
    await tap('Januari 2026');
    await tap('Januari 2025');
    expect(find.text('1 transaksi • Selisih: -Rp 15.000'), findsOneWidget);
    await tester.enterText(find.byType(TextField), ' MAKAN ');
    await tester.pumpAndSettle();
    expect(find.text('Kopi'), findsOneWidget);
    expect(find.text('Rp 85.000'), findsOneWidget);
    await tester.tap(find.byTooltip('Sembunyikan nominal'));
    await tester.pumpAndSettle();
    expect(find.text('1 transaksi • Selisih: Rp ••••••'), findsOneWidget);
    expect(find.textContaining('15.000'), findsNothing);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Pemasukan'));
    await tester.pumpAndSettle();
    expect(find.text('Transaksi tidak ditemukan'), findsOneWidget);
    await tap('Reset filter');
    expect(find.text('Gaji'), findsOneWidget);
    expect(find.text('Kopi'), findsOneWidget);
  });

  testWidgets('Saldo, filter dan privasi pada layar kecil dan desktop', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final width in [320.0, 1280.0]) {
      tester.view.physicalSize = Size(width, 960);
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
      expect(find.text('Gaji'), findsOneWidget);
      await tester.tap(find.byTooltip('Mode gelap'));
      await tester.pumpAndSettle();
      expect(Hive.box<bool>('appearance').get('dark'), true);
      expect(
        Theme.of(tester.element(find.text('Gaji'))).brightness,
        Brightness.dark,
      );
      await tester.tap(find.byTooltip('Mode terang'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Sembunyikan nominal'));
      await tester.pumpAndSettle();
      expect(find.textContaining('100.000'), findsNothing);
      await tester.tap(find.text('Statistik'));
      await tester.pumpAndSettle();
      expect(find.text('Arus kas'), findsOneWidget);
      expect(find.byType(CashChart), findsNothing);
      expect(find.text('Rp ••••••'), findsNWidgets(3));
      await tester.tap(find.byTooltip('Bulan sebelumnya'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Bulan berikutnya'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Beranda'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Tampilkan nominal'));
      await tester.tap(find.widgetWithText(ChoiceChip, 'Pengeluaran'));
      await tester.pumpAndSettle();
      expect(find.text('Gaji'), findsNothing);
      expect(find.text('Rp 100.000'), findsNWidgets(2));
      await tester.tap(find.text('Semua'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Catat transaksi'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '25.000');
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Makanan').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, 'Makan');
    await tester.tap(find.text('Simpan transaksi'));
    await tester.pumpAndSettle();
    expect(find.text('Rp 75.000'), findsOneWidget);
    expect(box.values.last.category, 'Makanan');
    final id = box.values.last.id;
    await tester.tap(find.byTooltip('Opsi Makan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit transaksi'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '30.000');
    await tester.tap(find.byIcon(Icons.calendar_today_outlined));
    await tester.pumpAndSettle();
    await tester.tap(
      find
          .descendant(
            of: find.byType(DatePickerDialog),
            matching: find.text('1'),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Pilih tanggal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan perubahan'));
    await tester.pumpAndSettle();
    expect(box.length, 2);
    expect(box.values.last.id, id);
    expect(box.values.last.date.day, 1);
    expect(find.text('Rp 70.000'), findsOneWidget);
    await tester.tap(find.text('Semua kategori'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Makanan'));
    await tester.pumpAndSettle();
    expect(find.text('Gaji'), findsNothing);
    await tester.tap(find.text('Semua bulan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Januari 2026'));
    await tester.pumpAndSettle();
    expect(find.text('Rp 70.000'), findsOneWidget);
    await tester.tap(find.text('Reset filter'));
    await tester.pumpAndSettle();
    expect(find.text('Gaji'), findsOneWidget);
    await tester.tap(find.text('Statistik'));
    await tester.pumpAndSettle();
    expect(find.text('Tren 6 bulan'), findsOneWidget);
  });
}
