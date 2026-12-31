import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'models/transaction_model.dart';
import 'screens/home_screen.dart';
import 'screens/startup_screen.dart';
import 'ui.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AppStartup());
}

Future<void> initializeApp() async {
  await Hive.initFlutter();
  final adapter = TransactionModelAdapter();
  if (!Hive.isAdapterRegistered(adapter.typeId)) {
    Hive.registerAdapter(adapter);
  }
  await Hive.openBox<TransactionModel>('transactions_box');
  await Hive.openBox<int>('budgets');
  await Hive.openBox<bool>('appearance');
}

class AppStartup extends StatefulWidget {
  const AppStartup({
    super.key,
    this.initialize = initializeApp,
    this.ready = const MyApp(),
  });

  final Future<void> Function() initialize;
  final Widget ready;

  @override
  State<AppStartup> createState() => _AppStartupState();
}

class _AppStartupState extends State<AppStartup> {
  bool _ready = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    // Let the loading UI paint before starting local storage initialization.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _initialize();
    });
  }

  Future<void> _initialize() async {
    setState(() => _failed = false);
    try {
      await widget.initialize();
      if (mounted) setState(() => _ready = true);
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'mydompetkilat',
          context: ErrorDescription('while opening local storage'),
        ),
      );
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_ready) return widget.ready;
    return MaterialApp(
      title: 'DompetKilat',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      home: StartupScreen(failed: _failed, onRetry: _initialize),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: Hive.box<bool>('appearance').listenable(),
    builder: (context, settings, _) => MaterialApp(
      title: 'DompetKilat',
      debugShowCheckedModeBanner: false,
      locale: const Locale('id', 'ID'),
      supportedLocales: const [Locale('id', 'ID')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: switch (settings.get('dark')) {
        true => ThemeMode.dark,
        false => ThemeMode.light,
        null => ThemeMode.system,
      },
      home: const HomeScreen(),
    ),
  );
}
