import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

import '../models/expense_item.dart';
import '../models/custom_field.dart';

import '../widgets/custom_field_form.dart';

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
    String key,
    dynamic value,
    CustomFieldType type, [
    SubmissionAction action = SubmissionAction.overwrite,
    int recurrencePeriod = 1,
    PeriodicityUnit recurrenceUnit = PeriodicityUnit.months,
    double interestRate = 0.0,
  ]) {
    if (action == SubmissionAction.overwrite || type == CustomFieldType.info) {
      _currentItem.customFields.removeWhere((field) => field.key == key);
      _currentItem.customFields.add(
        CustomField(
          key: key,
          value: value,
          type: type,
          recurrencePeriod: recurrencePeriod,
          recurrenceUnit: recurrenceUnit,
          interestRate: interestRate,
        ),
      );
    } else if (action == SubmissionAction.accumulate && value is double) {
      final idx = _currentItem.customFields.indexWhere(
        (field) => field.key == key,
      );
      if (idx != -1) {
        final existing = _currentItem.customFields[idx];
        final newVal = (existing.value is double)
            ? (existing.value as double) + value
            : value;
        // Mantém a periodicidade original ao acumular
        _currentItem.customFields[idx] = CustomField(
          key: key,
          value: newVal,
          type: type,
          recurrencePeriod: existing.recurrencePeriod,
          recurrenceUnit: existing.recurrenceUnit,
        );
      } else {
        _currentItem.customFields.add(
          CustomField(
            key: key,
            value: value,
            type: type,
            recurrencePeriod: recurrencePeriod,
            recurrenceUnit: recurrenceUnit,
            interestRate: interestRate,
          ),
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
    // 1. Acessa o dicionário usando o context da tela
    final l10n = AppLocalizations.of(context)!;

    final controller = TextEditingController(text: field.value.toString());

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${l10n.edit} ${field.key}'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: l10n.value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              final val =
                  double.tryParse(controller.text.replaceAll(',', '.')) ??
                  field.value;
              _addCustomField(
                field.key,
                val,
                field.type,
                SubmissionAction.overwrite,
                field.recurrencePeriod,
                field.recurrenceUnit,
              );
              Navigator.pop(ctx);
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }

  void _openAddDialog(CustomField field) {
    final l10n = AppLocalizations.of(context)!;

    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${l10n.add} ${field.key}'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: l10n.value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              final val = double.tryParse(controller.text.replaceAll(',', '.'));
              if (val != null) {
                _addCustomField(
                  field.key,
                  val,
                  field.type,
                  SubmissionAction.accumulate,
                );
                Navigator.pop(ctx);
              }
            },
            child: Text(l10n.add),
          ),
        ],
      ),
    );
  }

  void _editName() {
    // 1. Acessa o dicionário
    final l10n = AppLocalizations.of(context)!;

    final controller = TextEditingController(text: _currentItem.name);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.renameActivity),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(labelText: l10n.name),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              _currentItem.name = controller.text;
              _notifyUpdate();
              Navigator.pop(ctx);
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Filtra transações imediatas (period == 0) para a lista
    final transactions = _currentItem.customFields
        .where((f) => f.recurrencePeriod == 0 && f.type != CustomFieldType.info)
        .toList();

    final revenue = _currentItem.monthlyRevenue;
    final cost = _currentItem.monthlyOperatingCost;
    final profit = _currentItem.monthlyRealProfit;

    return Scaffold(
      appBar: AppBar(
        title: Text(_currentItem.name),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: l10n.renameActivity,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (ctx) => FixedItemsScreen(
                    item: _currentItem,
                    onUpdate: widget.onUpdate,
                  ),
                ),
              ).then((_) => _notifyUpdate());
            },
          ),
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
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    l10n.operationalResult,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          l10n.totalRevenue,
                          style: TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        flex: 0,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '+ R\$ ${revenue.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${l10n.costs} (${l10n.immediateAndReserve})',
                        style: TextStyle(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '- R\$ ${cost.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24, thickness: 1.2),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.realProfit,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        'R\$ ${profit.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: profit >= 0
                              ? Colors.blue.shade800
                              : Colors.red.shade800,
                        ),
                      ),
                    ],
                  ),
                  if (profit < 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        l10n.profitAttention,
                        style: TextStyle(
                          color: Colors.red.shade700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            Text(
              l10n.monthTransactions,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            if (transactions.isEmpty)
              Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Text(
                    l10n.noTransactionMonth,
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ),

            ...transactions.map((field) {
              final isCost = field.type == CustomFieldType.cost;
              return Card(
                elevation: 0,
                color: isCost
                    ? Colors.red.withValues(alpha: 0.05)
                    : Colors.green.withValues(alpha: 0.05),
                margin: const EdgeInsets.symmetric(vertical: 4),
                child: ListTile(
                  leading: Icon(
                    isCost ? Icons.trending_down : Icons.trending_up,
                    color: isCost ? Colors.red : Colors.green,
                  ),
                  title: Text(
                    field.key,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(field.formattedValue),
                  onTap: () => _openEditDialog(field),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.add_circle_outline,
                          color: Colors.blue,
                        ),
                        onPressed: () => _openAddDialog(field),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.grey),
                        onPressed: () => _removeCustomField(field.key),
                      ),
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: 24),
            Text(
              l10n.newTransaction,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            VariableTransationForm(
              onAdd: (key, value, type) => _addCustomField(
                key,
                value,
                type,
                SubmissionAction.accumulate,
                0,
                PeriodicityUnit.months,
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
