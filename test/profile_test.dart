import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:mydompetkilat/main.dart';
import 'package:mydompetkilat/models/transaction_model.dart';

void main() {
  setUpAll(() async {
    Hive.registerAdapter(TransactionModelAdapter());
    await Hive.openBox<bool>('appearance', bytes: Uint8List(0));
    await Hive.openBox<int>('budgets', bytes: Uint8List(0));
    final box = await Hive.openBox<TransactionModel>(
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
  tearDownAll(Hive.close);

  testWidgets('Halaman profil dan preferensi tampil rapi di layar kecil', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 960);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Profil pengguna'), findsOneWidget);
    expect(find.text('Sahabat DompetKilat'), findsOneWidget);
    expect(find.text('Transaksi'), findsOneWidget);
    await tester.tap(find.text('Mode privasi'));
    await tester.pumpAndSettle();
    expect(find.text('Aktif'), findsOneWidget);
  });
}
