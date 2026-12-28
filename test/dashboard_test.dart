import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:mydompetkilat/main.dart';
import 'package:mydompetkilat/models/transaction_model.dart';

void main() {
  late Box<TransactionModel> box;
  setUpAll(() async {
    Hive.registerAdapter(TransactionModelAdapter());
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
      await tester.tap(find.byTooltip('Sembunyikan nominal'));
      await tester.pumpAndSettle();
      expect(find.textContaining('100.000'), findsNothing);
      await tester.tap(find.text('Statistik'));
      await tester.pumpAndSettle();
      expect(find.text('Arus kas'), findsOneWidget);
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
    await tester.enterText(find.byType(TextFormField).last, 'Makan');
    await tester.tap(find.text('Simpan transaksi'));
    await tester.pumpAndSettle();
    expect(find.text('Rp 75.000'), findsOneWidget);
  });
}
