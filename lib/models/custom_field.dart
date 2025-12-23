enum CustomFieldType { cost, income, info }

enum PeriodicityUnit { days, months, years }

class CustomField {
  final String key;
  final dynamic value; 
  final CustomFieldType type;
  final DateTime date;
  
  final int recurrencePeriod;
  final PeriodicityUnit recurrenceUnit;
  
  // NOVO CAMPO: Taxa de Juros (pode ser negativa ou positiva)
  final double interestRate; 

  CustomField({
    required this.key,
    required this.value,
    required this.type,
    this.recurrencePeriod = 1,
    this.recurrenceUnit = PeriodicityUnit.months,
    this.interestRate = 0.0, // Padrão é 0%
    DateTime? date,
  }) : date = date ?? DateTime.now();

  // Valor com Juros Aplicados
  double get valueWithInterest {
    if (value is double) {
      return value * (1 + (interestRate / 100));
    }
    return 0.0;
  }

  String get formattedValue {
    if ((type == CustomFieldType.cost || type == CustomFieldType.income) && value is double) {
      return 'R\$ ${valueWithInterest.toStringAsFixed(2)}';
    }
    return value.toString();
  }

  Map<String, dynamic> toMap(String expenseItemId) {
    return {
      'expense_item_id': expenseItemId,
      'key': key,
      'value': value.toString(),
      'type': type.name,
      'recurrence_period': recurrencePeriod,
      'recurrence_unit': recurrenceUnit.name,
      'interest_rate': interestRate,
      'date': date.toIso8601String(),
    };
  }

  static CustomField fromMap(Map<String, dynamic> map) {
    dynamic parsedValue = map['value'];
    final doubleVal = double.tryParse(parsedValue);
    if (doubleVal != null) parsedValue = doubleVal;

    return CustomField(
      key: map['key'],
      value: parsedValue,
      type: CustomFieldType.values.byName(map['type']),
      recurrencePeriod: map['recurrence_period'],
      recurrenceUnit: PeriodicityUnit.values.byName(map['recurrence_unit']),
      interestRate: map['interest_rate'] ?? 0.0,
      date: DateTime.parse(map['date']),
    );
  }
}