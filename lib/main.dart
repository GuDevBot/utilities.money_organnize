// main.dart (Ajustado)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'managers/expense_manager.dart';
import 'screens/main_screen.dart'; // Renomeei a tela inicial para MainScreen

void main() {
  runApp(
    // Injeta o ExpenseManager aqui
    ChangeNotifierProvider(
      create: (context) => ExpenseManager(),
      child: const ExpenseTrackerApp(),
    ),
  );
}

class ExpenseTrackerApp extends StatelessWidget {
  const ExpenseTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flexible Expense Tracker',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueAccent),
      ),
      home: const MainScreen(), // ✨ Usa MainScreen
    );
  }
}