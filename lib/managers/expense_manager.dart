import 'package:flutter/material.dart';

import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:convert';
import 'dart:io';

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
      final index = _expenseItems.indexWhere(
        (item) => item.id == updatedItem.id,
      );
      if (index != -1) {
        _expenseItems[index] = updatedItem;
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Erro ao atualizar item: $e");
    }
  }

  Future<void> exportDatabase(BuildContext context) async {
    try {
      // 1. Converte todos os itens carregados para uma lista de Mapas
      final List<Map<String, dynamic>> dataList = _expenseItems
          .map((item) => item.toExportJson())
          .toList();

      // 2. Transforma em Texto JSON
      final String jsonString = jsonEncode(dataList);

      // 3. Salva em um arquivo temporário
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/backup_financeiro.json');
      await file.writeAsString(jsonString);

      // 4. Abre o menu de compartilhamento do celular
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)], 
          text: 'Backup Organização Financeira',
          subject: 'Backup Financeiro', // Opcional, útil para emails
        ),
      );
    } catch (e) {
      debugPrint("Erro ao exportar: $e");
      // Aqui você pode mostrar um SnackBar de erro se quiser
    }
  }

  Future<void> importDatabase(BuildContext context) async {
    try {
      // 1. Abre o seletor de arquivos
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        final String jsonString = await file.readAsString();

        // 2. Decodifica o JSON
        final List<dynamic> jsonList = jsonDecode(jsonString);

        // 3. Limpa o banco atual (Opcional, mas recomendado para evitar conflito)
        await DatabaseHelper.instance.deleteAll();
        _expenseItems.clear();

        // 4. Insere os novos itens
        for (var jsonItem in jsonList) {
          final newItem = ExpenseItem.fromExportJson(jsonItem);
          await DatabaseHelper.instance.insertItem(newItem);
          _expenseItems.add(newItem); // Adiciona na memória também
        }

        notifyListeners();

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Dados importados com sucesso!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint("Erro ao importar: $e");
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao importar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
