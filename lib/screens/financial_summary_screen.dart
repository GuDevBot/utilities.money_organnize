import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/app_localizations.dart'; 

import '../managers/expense_manager.dart';

import '../widgets/summary_card.dart';
import '../widgets/monthly_chart.dart';

class FinancialSummaryScreen extends StatelessWidget {
  const FinancialSummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    final expenseManager = Provider.of<ExpenseManager>(context);
    final items = expenseManager.items;

    if (items.isEmpty) return Center(child: Text(l10n.noActivity));

    double totalRevenue = 0;
    double totalCost = 0;

    for (var item in items) {
      totalRevenue += item.monthlyRevenue;
      totalCost += item.monthlyOperatingCost;
    }

    final totalProfit = totalRevenue - totalCost;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.financialHealth)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MonthlyChart(items: items),
            const SizedBox(height: 24),

            SummaryCard(
              title: totalProfit >= 0 ? l10n.consolidatedProfit : l10n.consolidatedLoss,
              value: 'R\$ ${totalProfit.abs().toStringAsFixed(2)}',
              icon: totalProfit >= 0 ? Icons.thumb_up_alt : Icons.warning_amber_rounded,
              color: totalProfit >= 0 ? Colors.green.shade800 : Colors.red.shade800,
            ),
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: SummaryCard(
                    title: l10n.totalRevenue, // Traduzido
                    value: 'R\$ ${totalRevenue.toStringAsFixed(0)}',
                    icon: Icons.arrow_upward,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SummaryCard(
                    title: l10n.totalCosts, // Traduzido
                    value: 'R\$ ${totalCost.toStringAsFixed(0)}',
                    icon: Icons.arrow_downward,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            Text(l10n.byActivity, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), // Traduzido
            const Divider(),

            ...items.map((item) {
              final p = item.monthlyRealProfit;
              return ListTile(
                title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                trailing: Text(
                  'R\$ ${p.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: p >= 0 ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                    fontSize: 16
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}