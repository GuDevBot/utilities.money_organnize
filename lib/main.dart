import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:intl/date_symbol_data_local.dart';

// Importações de Localização
import 'l10n/app_localizations.dart'; 
import 'package:flutter_localizations/flutter_localizations.dart';

import 'managers/expense_manager.dart';
import 'managers/language_manager.dart'; // Importe o novo manager
import 'screens/main_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  await initializeDateFormatting('pt_BR', null);

  runApp(
    MultiProvider( 
      providers: [
        ChangeNotifierProvider(create: (_) => ExpenseManager()),
        ChangeNotifierProvider(create: (_) => LanguageManager()),
      ],
      child: const ExpenseTrackerApp(),
    ),
  );
}

class ExpenseTrackerApp extends StatelessWidget {
  const ExpenseTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Ouve as mudanças de idioma
    final languageManager = Provider.of<LanguageManager>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Money Organize', // Título interno (não aparece na UI do app)
      
      // --- CONFIGURAÇÃO DE IDIOMA ---
      locale: languageManager.currentLocale, 
      localizationsDelegates: [
        AppLocalizations.delegate, // O nosso dicionário
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('pt', 'BR'), // Português
        Locale('en', ''),   // Inglês
      ],
      // -----------------------------

      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueAccent),
      ),
      home: const MainScreen(),
    );
  }
}