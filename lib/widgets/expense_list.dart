import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart';

import '../managers/expense_manager.dart';

import '../screens/expense_detail_screen.dart';


class ExpenseList extends StatelessWidget {
  const ExpenseList({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final expenseManager = Provider.of<ExpenseManager>(context);
    final expenseItems = expenseManager.items;

    if (expenseItems.isEmpty) {
      return Center(child: Text(l10n.noActivity));
    }

    return ListView.builder(
      itemCount: expenseItems.length,
      padding: const EdgeInsets.all(8),
      itemBuilder: (context, index) {
        final item = expenseItems[index];
        final monthlyProfit = item.monthlyRealProfit;

        return Card(
          elevation: 2,
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: const Icon(Icons.business_center, color: Colors.white),
            ),
            title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            // Mostra o Lucro Real do mês em vez do valor total do carro
            subtitle: Text(
              '${l10n.profitThisMonth} R\$ ${monthlyProfit.toStringAsFixed(2)}',
              style: TextStyle(
                color: monthlyProfit >= 0 ? Colors.green.shade700 : Colors.red.shade700,
                fontWeight: FontWeight.w500
              ),
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => ExpenseDetailScreen(
                    item: item,
                    onUpdate: (updatedItem) => expenseManager.updateExpenseItem(updatedItem),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}