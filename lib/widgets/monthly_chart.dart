import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';

import '../models/expense_item.dart';
import '../models/custom_field.dart';

class MonthlyChart extends StatelessWidget {
  final List<ExpenseItem> items;

  const MonthlyChart({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // 1. Prepara os dados dos últimos 6 meses
    final List<_ChartData> chartData = _generateLast6MonthsData();

    // Encontra o valor máximo para ajustar a escala Y do gráfico
    double maxY = 0;
    for (var data in chartData) {
      if (data.income > maxY) maxY = data.income;
      if (data.expense > maxY) maxY = data.expense;
    }
    // Adiciona uma folga no topo do gráfico (20%)
    maxY = maxY * 1.2;
    if (maxY == 0) maxY = 100;

    return AspectRatio(
      aspectRatio: 1.5,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.semiannualPerformance,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black54),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Expanded(
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: maxY,
                    // Remove grades e bordas feias
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      show: true,
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      // Legenda da Esquerda (Valores)
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 40,
                          getTitlesWidget: (value, meta) {
                            if (value == 0) return const SizedBox.shrink();
                            // Simplifica valores: 1000 -> 1k
                            return Text(
                              '${(value / 1000).toStringAsFixed(0)}k',
                              style: const TextStyle(color: Colors.grey, fontSize: 10),
                            );
                          },
                        ),
                      ),
                      // Legenda de Baixo (Meses)
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            final index = value.toInt();
                            if (index >= 0 && index < chartData.length) {
                              return Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Text(
                                  chartData[index].monthLabel,
                                  style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 12),
                                ),
                              );
                            }
                            return const SizedBox.shrink();
                          },
                        ),
                      ),
                    ),
                    // As Barras
                    barGroups: chartData.asMap().entries.map((entry) {
                      final index = entry.key;
                      final data = entry.value;
                      return BarChartGroupData(
                        x: index,
                        barRods: [
                          // Barra de Receita (Verde)
                          BarChartRodData(
                            toY: data.income,
                            color: Colors.green,
                            width: 12,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          // Barra de Despesa (Vermelho)
                          BarChartRodData(
                            toY: data.expense,
                            color: Colors.redAccent,
                            width: 12,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // Legenda simples
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.circle, size: 10, color: Colors.green),
                  SizedBox(width: 4),
                  Text(l10n.income, style: TextStyle(fontSize: 12)),
                  SizedBox(width: 16),
                  Icon(Icons.circle, size: 10, color: Colors.redAccent),
                  SizedBox(width: 4),
                  Text(l10n.costs, style: TextStyle(fontSize: 12)),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  // Lógica para calcular os últimos 6 meses
  List<_ChartData> _generateLast6MonthsData() {
    List<_ChartData> data = [];
    final now = DateTime.now();

    // Loop dos últimos 6 meses (incluindo o atual)
    for (int i = 5; i >= 0; i--) {
      // Calcula o mês alvo (ex: Se hoje é Dez, i=1 -> Nov)
      final targetDate = DateTime(now.year, now.month - i, 1);
      
      double monthlyIncome = 0;
      double monthlyExpense = 0;

      // Itera sobre TODAS as atividades (Uber, Bolo...)
      for (var item in items) {
        // 1. Custos Variáveis DAQUELE mês específico
        final variableCost = item.customFields
            .where((f) => f.type == CustomFieldType.cost && f.value is double && f.recurrencePeriod == 0)
            .where((f) => f.date.month == targetDate.month && f.date.year == targetDate.year)
            .fold(0.0, (prev, curr) => prev + (curr.valueWithInterest)); // Usa valor com juros

        // 2. Custos Fixos (Assume que sempre existiram para simplificar a visualização)
        final fixedCost = _calculateAmortized(item, CustomFieldType.cost);

        // 3. Receitas Variáveis
        final variableIncome = item.customFields
            .where((f) => f.type == CustomFieldType.income && f.value is double && f.recurrencePeriod == 0)
            .where((f) => f.date.month == targetDate.month && f.date.year == targetDate.year)
            .fold(0.0, (prev, curr) => prev + (curr.valueWithInterest));

        // 4. Receitas Fixas
        final fixedIncome = _calculateAmortized(item, CustomFieldType.income);

        monthlyIncome += (variableIncome + fixedIncome);
        monthlyExpense += (variableCost + fixedCost);
      }

      data.add(_ChartData(
        monthLabel: DateFormat.MMM('pt_BR').format(targetDate), // Ex: "Dez"
        income: monthlyIncome,
        expense: monthlyExpense,
      ));
    }
    return data;
  }

  // Reutiliza a lógica de amortização do ExpenseItem
  double _calculateAmortized(ExpenseItem item, CustomFieldType type) {
    double total = 0.0;
    final recurring = item.customFields.where((f) => f.type == type && f.value is double && f.recurrencePeriod > 0);
    
    for (var f in recurring) {
      double val = f.valueWithInterest;
      switch (f.recurrenceUnit) {
        case PeriodicityUnit.days: total += (val / f.recurrencePeriod) * 30; break;
        case PeriodicityUnit.months: total += val / f.recurrencePeriod; break;
        case PeriodicityUnit.years: total += val / (f.recurrencePeriod * 12); break;
      }
    }
    return total;
  }
}

class _ChartData {
  final String monthLabel;
  final double income;
  final double expense;
  _ChartData({required this.monthLabel, required this.income, required this.expense});
}