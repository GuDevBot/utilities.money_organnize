// // Representa um pagamento ou gasto avulso associado a um Produto.
// class ExpenseDetail {
//   final String id;
//   final DateTime dueDate;
//   final double installmentAmount;
//   final double interestPaidAmount;
//   bool isPaid;
  
//   // Campo flexível para detalhes adicionais (Ex: 'tipoGasto': 'IPVA')
//   final Map<String, dynamic> additionalDetails; 

//   ExpenseDetail({
//     required this.id,
//     required this.dueDate,
//     required this.installmentAmount,
//     required this.interestPaidAmount,
//     this.isPaid = false,
//     this.additionalDetails = const {},
//   });
// }