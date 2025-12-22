enum CustomFieldType { cost, income, info }

enum PeriodicityUnit { days, months, years }

class CustomField {
  final String key;
  final dynamic value; // Valor total do gasto (ex: 300 reais da troca de óleo)
  final CustomFieldType type;
  final DateTime date;
  
  // Novos campos para flexibilidade
  final int recurrencePeriod; // Ex: 3
  final PeriodicityUnit recurrenceUnit; // Ex: months

  CustomField({
    required this.key,
    required this.value,
    required this.type,
    this.recurrencePeriod = 1, // Padrão: 1
    this.recurrenceUnit = PeriodicityUnit.months, // Padrão: Mês
    DateTime? date,
  }) : date = date ?? DateTime.now();

  String get formattedValue {
    if ((type == CustomFieldType.cost || type == CustomFieldType.income) && value is double) {
      return 'R\$ ${value.toStringAsFixed(2)}';
    }
    return value.toString();
  }
}