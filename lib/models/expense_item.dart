import 'custom_field.dart';

class ExpenseItem {
  final String id;
  String name;
  List<CustomField> customFields; 

  ExpenseItem({
    required this.id,
    required this.name,
    this.customFields = const [],
  });

  // --- LÓGICA DE FILTRAGEM POR DATA ---
  
  // Filtra transações do Mês Atual
  List<CustomField> get _currentMonthFields {
    final now = DateTime.now();
    return customFields.where((f) => 
      f.date.month == now.month && 
      f.date.year == now.year
    ).toList();
  }

  // --- CÁLCULOS FINANCEIROS DO MÊS ---

  // 1. Receita Bruta (Ganhos Imediatos + Ganhos Fixos Recorrentes)
  double get monthlyRevenue {
    // Soma ganhos variáveis do mês (SOMENTE se recurrencePeriod for 0)
    double variableIncome = _currentMonthFields
        .where((f) => f.type == CustomFieldType.income && f.value is double && f.recurrencePeriod == 0)
        .fold(0.0, (prev, curr) => prev + curr.value);

    // Soma ganhos fixos amortizados (ex: um aluguel que ela recebe)
    double fixedIncome = _calculateTotalAmortized(CustomFieldType.income);

    return variableIncome + fixedIncome;
  }

  // 2. Custo Operacional (Gastos Imediatos + Manutenção Amortizada)
  double get monthlyOperatingCost {
    // Soma gastos variáveis do mês (SOMENTE se recurrencePeriod for 0)
    // ISSO CORRIGE O BUG: Ele ignora o valor total do seguro (que tem period > 0) nesta soma.
    double variableCost = _currentMonthFields
        .where((f) => f.type == CustomFieldType.cost && f.value is double && f.recurrencePeriod == 0)
        .fold(0.0, (prev, curr) => prev + curr.value);

    // Soma custos fixos amortizados (Seguro, IPVA, Troca de Óleo diluída)
    double fixedCost = _calculateTotalAmortized(CustomFieldType.cost);

    return variableCost + fixedCost;
  }

  // 3. Lucro Real (Viabilidade)
  double get monthlyRealProfit => monthlyRevenue - monthlyOperatingCost;

  // --- AUXILIARES ---

  // Calcula o total amortizado mensal de um determinado tipo (Custo ou Ganho)
  double _calculateTotalAmortized(CustomFieldType type) {
    double total = 0.0;
    // Pega apenas os itens configurados como recorrentes (period > 0)
    final recurringFields = customFields.where((f) => 
      f.type == type && 
      f.value is double && 
      f.recurrencePeriod > 0
    );

    for (var field in recurringFields) {
      double value = field.value as double;
      switch (field.recurrenceUnit) {
        case PeriodicityUnit.days:
          // Se for configuração de dias, converte para mensal (x30)
          total += (value / field.recurrencePeriod) * 30; 
          break;
        case PeriodicityUnit.months:
          total += value / field.recurrencePeriod;
          break;
        case PeriodicityUnit.years:
          total += value / (field.recurrencePeriod * 12);
          break;
      }
    }
    return total;
  }
}