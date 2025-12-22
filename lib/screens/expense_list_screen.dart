import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../managers/expense_manager.dart';
import '../models/expense_item.dart';
import '../widgets/new_expense_item_dialog.dart';

// Nota: Normalmente esta lógica estaria dentro do main_screen.dart ou expense_list.dart (widget), 
// mas vou atualizar este arquivo caso você o esteja usando como tela independente.

class ExpenseListScreen extends StatefulWidget {
  const ExpenseListScreen({super.key});

  @override
  State<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends State<ExpenseListScreen> {
  
  void _openNewItemDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => NewExpenseItemDialog(
        onAddItem: ({required String name}) {
          final newItem = ExpenseItem(
            id: DateTime.now().toString(),
            name: name,
          );
          // Adiciona via Provider (recomendado) ou localmente
          Provider.of<ExpenseManager>(context, listen: false).addExpenseItem(newItem);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Este arquivo parece ser redundante com o widget ExpenseList + MainScreen, 
    // mas mantive a estrutura caso use isoladamente.
    return Scaffold(
      appBar: AppBar(title: const Text('Minhas Atividades')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openNewItemDialog(context),
        child: const Icon(Icons.add),
      ),
      body: const Center(child: Text('Use a MainScreen para visualizar a lista.')),
    );
  }
}