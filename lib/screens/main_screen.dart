import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// Importe a localização gerada
import '../l10n/app_localizations.dart';

import '../managers/expense_manager.dart';
import '../managers/language_manager.dart'; // Importe o language manager
import '../models/expense_item.dart';
import '../widgets/expense_list.dart';
import 'financial_summary_screen.dart';
import '../widgets/new_expense_item_dialog.dart';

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
          Provider.of<ExpenseManager>(context, listen: false).addExpenseItem(newItem);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Pega as traduções atuais
    final l10n = AppLocalizations.of(context)!;
    
    // Título dinâmico
    final title = _selectedIndex == 0 ? l10n.myActivities : l10n.generalPerformance;

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          // MENU DE IDIOMAS
          PopupMenuButton<Locale>(
            icon: const Icon(Icons.language),
            onSelected: (Locale locale) {
              Provider.of<LanguageManager>(context, listen: false).changeLanguage(locale);
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<Locale>>[
              const PopupMenuItem<Locale>(
                value: Locale('pt', 'BR'),
                child: Row(children: [Text('🇧🇷 Português')]),
              ),
              const PopupMenuItem<Locale>(
                value: Locale('en', ''),
                child: Row(children: [Text('🇺🇸 English')]),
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