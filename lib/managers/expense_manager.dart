import 'package:flutter/material.dart';

import '../models/expense_item.dart';

import '../services/database_helper.dart';

class ExpenseManager extends ChangeNotifier {
  List<ExpenseItem> _expenseItems = [];

  List<ExpenseItem> get items => _expenseItems;

  ExpenseManager() {
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      _expenseItems = await DatabaseHelper.instance.getAllItems();
    } catch (e) {
      debugPrint("ERRO AO CARREGAR BANCO: $e");
      _expenseItems = [];
    }
    notifyListeners();
  }

  Future<void> addExpenseItem(ExpenseItem item) async {
    try {
      await DatabaseHelper.instance.insertItem(item);
      _expenseItems.add(item);
      notifyListeners();
    } catch (e) {
      debugPrint("Erro ao adicionar item: $e");
    }
  }

  Future<void> updateExpenseItem(ExpenseItem updatedItem) async {
    try {
      await DatabaseHelper.instance.updateItem(updatedItem);
      final index = _expenseItems.indexWhere((item) => item.id == updatedItem.id);
      if (index != -1) {
        _expenseItems[index] = updatedItem;
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Erro ao atualizar item: $e");
    }
  }
}