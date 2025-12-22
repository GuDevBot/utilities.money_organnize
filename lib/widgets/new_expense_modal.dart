import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../managers/expense_manager.dart';
import '../models/expense_item.dart';
import 'new_expense_item_dialog.dart';

class NewExpenseModal extends StatelessWidget {
  const NewExpenseModal({super.key});

  @override
  Widget build(BuildContext context) {
    final expenseManager = Provider.of<ExpenseManager>(context, listen: false);

    return Padding(
      padding: EdgeInsets.only(
        top: 20,
        left: 16,
        right: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Nova Atividade',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          
          NewExpenseItemDialog(
            // CORREÇÃO: Removemos totalAmount e interest, agora pede só o nome
            onAddItem: ({required String name}) {
              final newItem = ExpenseItem(
                id: DateTime.now().toString(),
                name: name,
              );
              expenseManager.addExpenseItem(newItem);
              Navigator.of(context).pop(); 
            },
          ),
        ],
      ),
    );
  }
}