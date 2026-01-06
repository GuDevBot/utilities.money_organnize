import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';

import '../managers/expense_manager.dart';
import '../managers/language_manager.dart';

import '../models/expense_item.dart';

import '../widgets/expense_list.dart';
import '../widgets/new_expense_item_dialog.dart';

import 'financial_summary_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  final List<Widget> _widgetOptions = <Widget>[
    const ExpenseList(),
    const FinancialSummaryScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _openNewItemDialog() {
    showDialog(
      context: context,
      builder: (ctx) => NewExpenseItemDialog(
        onAddItem: ({required String name}) {
          final newItem = ExpenseItem(
            id: DateTime.now().toString(),
            name: name,
          );
          Provider.of<ExpenseManager>(
            context,
            listen: false,
          ).addExpenseItem(newItem);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Pega as traduções atuais
    final l10n = AppLocalizations.of(context)!;

    final expenseManager = Provider.of<ExpenseManager>(context, listen: false);

    // Título dinâmico
    final title = _selectedIndex == 0
        ? l10n.myActivities
        : l10n.generalPerformance;

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          PopupMenuButton<String>(
            // Mudei para String para caber mais opções
            icon: const Icon(Icons.settings), // Mudei o ícone para engrenagem
            onSelected: (String value) {
              if (value == 'pt') {
                Provider.of<LanguageManager>(
                  context,
                  listen: false,
                ).changeLanguage(const Locale('pt', 'BR'));
              } else if (value == 'en') {
                Provider.of<LanguageManager>(
                  context,
                  listen: false,
                ).changeLanguage(const Locale('en', ''));
              } else if (value == 'export') {
                expenseManager.exportDatabase(context);
              } else if (value == 'import') {
                // Confirmação de segurança antes de importar
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Importar Backup'),
                    content: const Text(
                      'Isso apagará os dados atuais e substituirá pelo backup. Deseja continuar?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: Text(l10n.cancel),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          expenseManager.importDatabase(context);
                        },
                        child: const Text('Importar'),
                      ),
                    ],
                  ),
                );
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(
                value: 'pt',
                child: Row(
                  children: [
                    Icon(Icons.language, size: 20),
                    SizedBox(width: 8),
                    Text('Português'),
                  ],
                ),
              ),
              const PopupMenuItem<String>(
                value: 'en',
                child: Row(
                  children: [
                    Icon(Icons.language, size: 20),
                    SizedBox(width: 8),
                    Text('English'),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem<String>(
                value: 'export',
                child: Row(
                  children: [
                    Icon(Icons.upload, size: 20),
                    SizedBox(width: 8),
                    Text('Exportar Backup'),
                  ],
                ),
              ),
              const PopupMenuItem<String>(
                value: 'import',
                child: Row(
                  children: [
                    Icon(Icons.download, size: 20),
                    SizedBox(width: 8),
                    Text('Importar Backup'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),

      body: _widgetOptions.elementAt(_selectedIndex),

      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton.extended(
              onPressed: _openNewItemDialog,
              label: Text(l10n.newActivity), // Texto traduzido
              icon: const Icon(Icons.add),
            )
          : null,

      bottomNavigationBar: BottomNavigationBar(
        items: <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: const Icon(Icons.list_alt),
            label: l10n.myActivities, // Texto traduzido
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.pie_chart),
            label: l10n.generalPerformance, // Texto traduzido
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        onTap: _onItemTapped,
      ),
    );
  }
}
