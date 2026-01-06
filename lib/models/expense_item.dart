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

  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name};
  }

  static ExpenseItem fromMap(Map<String, dynamic> map) {
    return ExpenseItem(id: map['id'], name: map['name'], customFields: []);
  }

  List<CustomField> get _currentMonthFields {
    final now = DateTime.now();
    return customFields.where((f) => f.date.month == now.month && f.date.year == now.year).toList();
  }

  double get monthlyRevenue {
    double variableIncome = _currentMonthFields
        .where((f) => f.type == CustomFieldType.income && f.value is double && f.recurrencePeriod == 0)
        .fold(0.0, (prev, curr) => prev + (curr.valueWithInterest)); // Usa valor com juros (embora raro em variável)
    double fixedIncome = _calculateTotalAmortized(CustomFieldType.income);
    return variableIncome + fixedIncome;
  }

  double get monthlyOperatingCost {
    double variableCost = _currentMonthFields
        .where((f) => f.type == CustomFieldType.cost && f.value is double && f.recurrencePeriod == 0)
        .fold(0.0, (prev, curr) => prev + (curr.valueWithInterest));
    double fixedCost = _calculateTotalAmortized(CustomFieldType.cost);
    return variableCost + fixedCost;
  }

  double get monthlyRealProfit => monthlyRevenue - monthlyOperatingCost;

  double _calculateTotalAmortized(CustomFieldType type) {
    double total = 0.0;
    final recurringFields = customFields.where((f) => 
      f.type == type && f.value is double && f.recurrencePeriod > 0
    );

    for (var field in recurringFields) {
      // MUDANÇA: Usa valueWithInterest (Base + Juros) para o cálculo
      double finalValue = field.valueWithInterest; 

      switch (field.recurrenceUnit) {
        case PeriodicityUnit.days: total += (finalValue / field.recurrencePeriod) * 30; break;
        case PeriodicityUnit.months: total += finalValue / field.recurrencePeriod; break;
        case PeriodicityUnit.years: total += finalValue / (field.recurrencePeriod * 12); break;
      }
    }
    return total;
  }

  // Método para Exportação (Inclui os filhos 'customFields')
  Map<String, dynamic> toExportJson() {
    return {
      'id': id,
      'name': name,
      'customFields': customFields.map((f) => f.toMap(id)).toList(),
    };
  }

  // Método para Importação
  static ExpenseItem fromExportJson(Map<String, dynamic> map) {
    final item = ExpenseItem(
      id: map['id'],
      name: map['name'],
    );
    
    if (map['customFields'] != null) {
      item.customFields = (map['customFields'] as List)
          .map((fMap) => CustomField.fromMap(fMap))
          .toList();
    }
    return item;
  }
}