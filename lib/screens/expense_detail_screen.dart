import 'package:flutter/material.dart';

import '../widgets/custom_field_form.dart';
import '../models/expense_item.dart';
import '../models/custom_field.dart';
import 'fixed_items_screen.dart'; 

enum SubmissionAction { overwrite, accumulate }

class ExpenseDetailScreen extends StatefulWidget {
  final ExpenseItem item;
  final Function(ExpenseItem) onUpdate;

  const ExpenseDetailScreen({
    super.key,
    required this.item,
    required this.onUpdate,
  });

  @override
  State<ExpenseDetailScreen> createState() => _ExpenseDetailScreenState();
}

class _ExpenseDetailScreenState extends State<ExpenseDetailScreen> {
  late ExpenseItem _currentItem;

  @override
  void initState() {
    super.initState();
    _currentItem = widget.item;
    _currentItem.customFields = List.of(_currentItem.customFields);
  }

  void _notifyUpdate() {
    setState(() {});
    widget.onUpdate(_currentItem);
  }

  // --- LÓGICA DE GERENCIAMENTO DE CAMPOS ---
  void _addCustomField(
    String key, dynamic value, CustomFieldType type, 
    [SubmissionAction action = SubmissionAction.overwrite, 
    int recurrencePeriod = 1, PeriodicityUnit recurrenceUnit = PeriodicityUnit.months]
  ) {
    if (action == SubmissionAction.overwrite || type == CustomFieldType.info) {
      _currentItem.customFields.removeWhere((field) => field.key == key);
      _currentItem.customFields.add(CustomField(
        key: key, value: value, type: type, 
        recurrencePeriod: recurrencePeriod, recurrenceUnit: recurrenceUnit
      ));
    } else if (action == SubmissionAction.accumulate && value is double) {
      final idx = _currentItem.customFields.indexWhere((field) => field.key == key);
      if (idx != -1) {
        final existing = _currentItem.customFields[idx];
        final newVal = (existing.value is double) ? (existing.value as double) + value : value;
        // Mantém a periodicidade original ao acumular
        _currentItem.customFields[idx] = CustomField(
            key: key, value: newVal, type: type, 
            recurrencePeriod: existing.recurrencePeriod, recurrenceUnit: existing.recurrenceUnit
        );
      } else {
        // Se criar novo ao acumular, usa os parâmetros passados (importante para o fix de zero)
        _currentItem.customFields.add(
          CustomField(
            key: key, value: value, type: type,
            recurrencePeriod: recurrencePeriod, recurrenceUnit: recurrenceUnit
          )
        );
      }
    }
    _notifyUpdate();
  }

  void _removeCustomField(String key) {
    _currentItem.customFields.removeWhere((field) => field.key == key);
    _notifyUpdate();
  }

  void _openEditDialog(CustomField field) {
    final controller = TextEditingController(text: field.value.toString());
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: Text('Editar ${field.key}'),
      content: TextField(controller: controller, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Novo Valor')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
        TextButton(onPressed: () {
          final val = double.tryParse(controller.text.replaceAll(',', '.')) ?? field.value;
          _addCustomField(field.key, val, field.type, SubmissionAction.overwrite, field.recurrencePeriod, field.recurrenceUnit);
          Navigator.pop(ctx);
        }, child: const Text('Salvar'))
      ],
    ));
  }

  void _openAddDialog(CustomField field) {
    final controller = TextEditingController();
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: Text('Adicionar à ${field.key}'),
      content: TextField(controller: controller, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Valor a somar')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
        TextButton(onPressed: () {
          final val = double.tryParse(controller.text.replaceAll(',', '.'));
          if (val != null) {
            // Ao adicionar valor extra a um campo existente, não mexemos na periodicidade (null ou padrão ok pois vai acumular)
            _addCustomField(field.key, val, field.type, SubmissionAction.accumulate);
            Navigator.pop(ctx);
          }
        }, child: const Text('Adicionar'))
      ],
    ));
  }

  void _editName() {
    final controller = TextEditingController(text: _currentItem.name);
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Renomear Atividade'),
      content: TextField(controller: controller, decoration: const InputDecoration(labelText: 'Nome')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
        TextButton(onPressed: () {
          _currentItem.name = controller.text;
          _notifyUpdate();
          Navigator.pop(ctx);
        }, child: const Text('Salvar'))
      ],
    ));
  }

  @override
  Widget build(BuildContext context) {
    // Filtra transações imediatas (period == 0) para a lista
    final transactions = _currentItem.customFields.where((f) => f.recurrencePeriod == 0 && f.type != CustomFieldType.info).toList();
    
    final revenue = _currentItem.monthlyRevenue;
    final cost = _currentItem.monthlyOperatingCost;
    final profit = _currentItem.monthlyRealProfit;

    return Scaffold(
      appBar: AppBar(
        title: Text(_currentItem.name),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(icon: const Icon(Icons.settings), tooltip: 'Configurar Custos Recorrentes', onPressed: () {
            Navigator.push(context, MaterialPageRoute(builder: (ctx) => FixedItemsScreen(item: _currentItem, onUpdate: widget.onUpdate)))
            .then((_) => _notifyUpdate());
          }),
          IconButton(icon: const Icon(Icons.edit), onPressed: _editName),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- DASHBOARD DE VIABILIDADE ---
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, offset: const Offset(0, 4))],
              ),
              child: Column(
                children: [
                  const Text('Resultado Operacional (Este Mês)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Receita Total', style: TextStyle(color: Colors.green, fontWeight: FontWeight.w600)),
                      Text('+ R\$ ${revenue.toStringAsFixed(2)}', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Custos (Imediato + Reserva)', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w600)),
                      Text('- R\$ ${cost.toStringAsFixed(2)}', style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const Divider(height: 24, thickness: 1.2),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('LUCRO REAL', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                      Text(
                        'R\$ ${profit.toStringAsFixed(2)}', 
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: profit >= 0 ? Colors.blue.shade800 : Colors.red.shade800)
                      ),
                    ],
                  ),
                  if (profit < 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text('Atenção: A operação está dando prejuízo.', style: TextStyle(color: Colors.red.shade700, fontSize: 12)),
                    )
                ],
              ),
            ),

            const SizedBox(height: 24),
            const Text('Movimentações do Mês', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),

            if (transactions.isEmpty)
               const Padding(padding: EdgeInsets.symmetric(vertical: 20), child: Center(child: Text('Nenhuma movimentação neste mês.', style: TextStyle(color: Colors.grey)))),

            ...transactions.map((field) {
              final isCost = field.type == CustomFieldType.cost;
              return Card(
                elevation: 0,
                color: isCost ? Colors.red.withValues(alpha: 0.05) : Colors.green.withValues(alpha: 0.05),
                margin: const EdgeInsets.symmetric(vertical: 4),
                child: ListTile(
                  leading: Icon(isCost ? Icons.trending_down : Icons.trending_up, color: isCost ? Colors.red : Colors.green),
                  title: Text(field.key, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(field.formattedValue),
                  onTap: () => _openEditDialog(field),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(icon: const Icon(Icons.add_circle_outline, color: Colors.blue), onPressed: () => _openAddDialog(field)),
                      IconButton(icon: const Icon(Icons.close, color: Colors.grey), onPressed: () => _removeCustomField(field.key)),
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: 24),
            const Text('Nova Movimentação', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            VariableTransationForm(
              // CORREÇÃO CRÍTICA: Definimos recurrencePeriod: 0
              // Isso garante que não seja contado como custo fixo duplicado!
              onAdd: (key, value, type) => _addCustomField(
                key, 
                value, 
                type, 
                SubmissionAction.accumulate, 
                0, // Period = 0 (Imediato)
                PeriodicityUnit.months
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}