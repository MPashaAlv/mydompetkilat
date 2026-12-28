import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart'; // Tambahkan import ini
import 'models/transaction_model.dart';       // Tambahkan import model ini
import 'screens/home_screen.dart';

void main() async {
  // Wajib dipanggil sebelum Hive.initFlutter jika fungsi main() memakai async
  WidgetsFlutterBinding.ensureInitialized(); 

  // 1. Menyalakan mesin Hive
  await Hive.initFlutter();

  // 2. Mendaftarkan 'penerjemah' (Adapter) yang tadi dibuat oleh build_runner
  Hive.registerAdapter(TransactionModelAdapter());

  // 3. Membuka 'Kardus/Kotak' tempat kita menyimpan transaksi
  await Hive.openBox<TransactionModel>('transactions_box');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DompetKilat',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueAccent),
        useMaterial3: true,
      ),
      // Nah, di sini kita memberitahu Flutter bahwa halaman pertamanya adalah HomeScreen
      home: HomeScreen(), 
      
      // Menghilangkan pita "DEBUG" di pojok kanan atas (opsional)
      debugShowCheckedModeBanner: false, 
    );
  }
}