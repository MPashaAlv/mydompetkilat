import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:mydompetkilat/main.dart';
import 'package:mydompetkilat/models/budget.dart';
import 'package:mydompetkilat/models/transaction_model.dart';

TransactionModel entry(
  DateTime date, {
  bool expense = true,
  String category = 'Makanan',
}) => TransactionModel(
  id: date.toString(),
  title: 'Kopi',
  amount: 8000,
  date: date,
  isExpense: expense,
  category: category,
);

void main() {
  test(
    'Hanya pengeluaran pada kategori, bulan dan tahun yang sesuai dihitung',
    () {
      final month = DateTime(2026, 1);
      final items = Budget.monthly(
        month,
        {'Makanan': 10000, 'Belanja': 5000},
        [
          entry(month),
          entry(month, expense: false),
          entry(month, category: 'Lainnya'),
          entry(DateTime(2025, 1)),
          entry(DateTime(2026, 2)),
        ],
      );
      expect(items.map((b) => b.spent), [8000, 0]);
      expect(items.first.status, 'Hampir mencapai batas');
      expect(items.last.status, 'Dalam batas');
      expect(const Budget('Makanan', 8000, 8000).status, 'Batas tercapai');
      expect(const Budget('Makanan', 8000, 8001).status, 'Melebihi anggaran');
    },
  );

  late Box<TransactionModel> box;
  setUpAll(() async {
    Hive.registerAdapter(TransactionModelAdapter());
    await Hive.openBox<bool>('appearance', bytes: Uint8List(0));
    await Hive.openBox<int>('budgets', bytes: Uint8List(0));
    box = await Hive.openBox<TransactionModel>(
      'transactions_box',
      bytes: Uint8List(0),
    );
  });
  tearDownAll(Hive.close);

  testWidgets('Tambah, pantau, ubah dan hapus anggaran di layar kecil', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 850);
    addTearDown(tester.view.reset);
    Future<void> tap(Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tap(find.text('Anggaran'));
    await tap(find.text('Tambah anggaran'));
    await tester.enterText(find.byType(TextFormField), '0');
    await tap(find.text('Simpan'));
    expect(find.text('Nominal harus lebih dari nol'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), '10.000');
    await tap(find.text('Simpan'));
    expect(find.text('Sisa Rp 10.000'), findsOneWidget);
    await box.add(entry(DateTime.now()));
    await tester.pumpAndSettle();
    expect(find.text('80% • Hampir mencapai batas'), findsOneWidget);
    await tap(find.byTooltip('Bulan berikutnya'));
    expect(find.text('Belum ada anggaran untuk bulan ini.'), findsOneWidget);
    await tap(find.byTooltip('Bulan sebelumnya'));
    await tap(find.byTooltip('Opsi anggaran Makanan'));
    await tap(find.text('Edit anggaran'));
    await tester.enterText(find.byType(TextFormField), '5.000');
    await tap(find.text('Simpan'));
    expect(find.text('160% • Melebihi anggaran'), findsOneWidget);
    expect(find.text('Lebih Rp 3.000'), findsOneWidget);
    await tap(find.text('Beranda'));
    expect(find.textContaining('Rp 8.000 dari Rp 5.000'), findsOneWidget);
    await tap(find.byTooltip('Sembunyikan nominal'));
    expect(find.textContaining('5.000'), findsNothing);
    await tap(find.text('Anggaran bulan ini'));
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.textContaining('8.000'), findsNothing);
    await tap(find.byTooltip('Opsi anggaran Makanan'));
    await tap(find.text('Hapus anggaran'));
    await tap(find.text('Hapus'));
    expect(Hive.box<int>('budgets').isEmpty, isTrue);
    expect(box.length, 1);
  });
}
