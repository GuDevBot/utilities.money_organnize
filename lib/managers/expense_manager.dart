import 'package:flutter/material.dart';
import '../models/expense_item.dart';

class ExpenseManager extends ChangeNotifier {
  final List<ExpenseItem> _expenseItems = [];

  List<ExpenseItem> get items => _expenseItems;

  void addExpenseItem(ExpenseItem item) {
    _expenseItems.add(item);
    notifyListeners();
  }

  void updateExpenseItem(ExpenseItem updatedItem) {
    final index = _expenseItems.indexWhere((item) => item.id == updatedItem.id);
    if (index != -1) {
      _expenseItems[index] = updatedItem;
      notifyListeners();
    }
  }
}