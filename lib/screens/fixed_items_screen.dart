import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart'; 

import '../models/expense_item.dart';
import '../models/custom_field.dart';

import '../widgets/fixed_item_form.dart';

class FixedItemsScreen extends StatefulWidget {
  final ExpenseItem item;
  final Function(ExpenseItem) onUpdate;

  const FixedItemsScreen({super.key, required this.item, required this.onUpdate});

  @override
  State<FixedItemsScreen> createState() => _FixedItemsScreenState();
}

class _FixedItemsScreenState extends State<FixedItemsScreen> {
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

  void _addFixedField(
    String key,
    double value,
    CustomFieldType type,
    int recurrencePeriod,
    PeriodicityUnit recurrenceUnit,
    double interestRate,
  ) {
    _currentItem.customFields.removeWhere((field) => field.key == key);
    _currentItem.customFields.add(CustomField(
      key: key, value: value, type: type,
      recurrencePeriod: recurrencePeriod, recurrenceUnit: recurrenceUnit,
      interestRate: interestRate,
    ));
    _notifyUpdate();
  }

  void _removeFixedField(String key) {
    _currentItem.customFields.removeWhere((field) => field.key == key);
    _notifyUpdate();
  }

  // Função auxiliar para traduzir unidades
  String _getUnitText(PeriodicityUnit unit, AppLocalizations l10n) {
    switch (unit) {
      case PeriodicityUnit.days: return l10n.days;
      case PeriodicityUnit.months: return l10n.months;
      case PeriodicityUnit.years: return l10n.years;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    final fixedFields = _currentItem.customFields
        .where((f) => f.type != CustomFieldType.info && f.value is double && f.recurrencePeriod > 0)
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.fixedItemsTitle), backgroundColor: Theme.of(context).colorScheme.inversePrimary),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.recurringItems, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(l10n.recurringExamples, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            const Divider(),

            if (fixedFields.isEmpty)
              Padding(padding: const EdgeInsets.all(16.0), child: Text(l10n.noRecurringItems, style: const TextStyle(fontStyle: FontStyle.italic))),

            ...fixedFields.map((field) {
              double monthlyImpact = 0.0;
              final val = field.valueWithInterest; 
              
              if (field.recurrencePeriod > 0) {
                 switch(field.recurrenceUnit) {
                   case PeriodicityUnit.days: monthlyImpact = (val / field.recurrencePeriod) * 30; break;
                   case PeriodicityUnit.months: monthlyImpact = val / field.recurrencePeriod; break;
                   case PeriodicityUnit.years: monthlyImpact = val / (field.recurrencePeriod * 12); break;
                 }
              }

              final isCost = field.type == CustomFieldType.cost;
              String unitText = _getUnitText(field.recurrenceUnit, l10n);
              
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 4),
                child: ListTile(
                  leading: Icon(isCost ? Icons.home : Icons.savings, color: isCost ? Colors.red : Colors.green),
                  title: Text(field.key, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${l10n.base}: R\$ ${field.formattedValue} ${field.interestRate != 0 ? '(+${field.interestRate}% ${l10n.withInterest})' : ''}'),
                      Text(
                        '${l10n.every} ${field.recurrencePeriod} $unitText -> R\$ ${monthlyImpact.toStringAsFixed(2)}/${l10n.month}',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade700, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  trailing: IconButton(icon: const Icon(Icons.delete_outline, color: Colors.redAccent), onPressed: () => _removeFixedField(field.key)),
                ),
              );
            }),

            const SizedBox(height: 32),
            const Divider(),
            Text(l10n.addNew, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            
            FixedItemForm(onAdd: _addFixedField),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}