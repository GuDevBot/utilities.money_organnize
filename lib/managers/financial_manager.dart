// import '../models/expense_item.dart';
// import '../models/custom_field.dart';
// import '../models/financial_summary.dart';

// class FinancialManager {
//   static const String investedKey = 'Valor Investido';
//   static const String currentKey = 'Valor Atual';

//   final String investmentCategoryTitle; 

//   FinancialManager({this.investmentCategoryTitle = 'Investimentos'});

//   FinancialSummary calculateSummary(List<ExpenseItem> allItems) {
//     double totalInvested = 0.0;
//     double totalCurrentValue = 0.0;

//     final itemsToCalculate = allItems.where((item) {
//       // Filtra pela categoria de investimento ou inclui todos se não houver filtro
//       return item.name == investmentCategoryTitle || investmentCategoryTitle.isEmpty;
//     }).toList();

//     for (var item in itemsToCalculate) {
//       // Busca os campos necessários
//       final investedField = item.customFields.firstWhere(
//         (field) => field.key == investedKey && field.value is double,
//         orElse: () => CustomField(key: '', value: 0.0, type: CustomFieldType.cost),
//       );
      
//       final currentField = item.customFields.firstWhere(
//         (field) => field.key == currentKey && field.value is double,
//         orElse: () => CustomField(key: '', value: 0.0, type: CustomFieldType.cost),
//       );

//       totalInvested += investedField.value as double;
//       totalCurrentValue += currentField.value as double;
//     }

//     final totalProfitLoss = totalCurrentValue - totalInvested;
    
//     double totalProfitLossPercentage = 0.0;
//     if (totalInvested != 0.0) {
//       totalProfitLossPercentage = (totalProfitLoss / totalInvested) * 100;
//     }

//     return FinancialSummary(
//       totalInvested: totalInvested,
//       totalCurrentValue: totalCurrentValue,
//       totalProfitLoss: totalProfitLoss,
//       totalProfitLossPercentage: totalProfitLossPercentage,
//     );
//   }
// }