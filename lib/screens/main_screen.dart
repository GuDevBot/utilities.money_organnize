import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../managers/expense_manager.dart';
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
    const ExpenseList(), // Tela 1: Lista de Atividades
    const FinancialSummaryScreen(), // Tela 2: Resumo Geral
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // Função corrigida para abrir o diálogo
  void _openNewItemDialog() {
    showDialog(
      context: context,
      builder: (ctx) => NewExpenseItemDialog(
        onAddItem: ({required String name}) {
          // Cria a nova atividade
          final newItem = ExpenseItem(
            id: DateTime.now().toString(),
            name: name,
          );
          // Adiciona ao gerenciador de estado
          Provider.of<ExpenseManager>(context, listen: false).addExpenseItem(newItem);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = _selectedIndex == 0 ? 'Minhas Atividades' : 'Performance Geral';

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      
      body: _widgetOptions.elementAt(_selectedIndex), 

      // Botão flutuante só aparece na tela de lista (índice 0)
      floatingActionButton: _selectedIndex == 0 
          ? FloatingActionButton.extended(
              onPressed: _openNewItemDialog,
              label: const Text('Nova Atividade'),
              icon: const Icon(Icons.add),
            )
          : null, 
          
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt),
            label: 'Atividades',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.pie_chart),
            label: 'Resumo',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        onTap: _onItemTapped,
      ),
    );
  }
}