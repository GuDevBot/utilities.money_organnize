import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../managers/expense_manager.dart';
import '../widgets/summary_card.dart';

class FinancialSummaryScreen extends StatelessWidget {
  const FinancialSummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final expenseManager = Provider.of<ExpenseManager>(context);
    final items = expenseManager.items;

    if (items.isEmpty) return const Center(child: Text('Nenhuma atividade cadastrada.'));

    // Consolida dados de TODAS as atividades (Uber, Bolos, etc.)
    double totalRevenue = 0;
    double totalCost = 0;

    for (var item in items) {
      totalRevenue += item.monthlyRevenue;
      totalCost += item.monthlyOperatingCost;
    }

    final totalProfit = totalRevenue - totalCost;

    return Scaffold(
      appBar: AppBar(title: const Text('Saúde Financeira Geral')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Card Principal
            SummaryCard(
              title: totalProfit >= 0 ? 'Lucro Real Consolidado' : 'Prejuízo Consolidado',
              value: 'R\$ ${totalProfit.abs().toStringAsFixed(2)}',
              icon: totalProfit >= 0 ? Icons.thumb_up_alt : Icons.warning_amber_rounded,
              color: totalProfit >= 0 ? Colors.green.shade800 : Colors.red.shade800,
            ),
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: SummaryCard(
                    title: 'Receitas',
                    value: 'R\$ ${totalRevenue.toStringAsFixed(0)}',
                    icon: Icons.arrow_upward,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SummaryCard(
                    title: 'Custos Totais',
                    value: 'R\$ ${totalCost.toStringAsFixed(0)}',
                    icon: Icons.arrow_downward,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            const Text('Por Atividade:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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