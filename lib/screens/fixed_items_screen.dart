import 'package:flutter/material.dart';
import '../models/expense_item.dart';
import '../models/custom_field.dart';
import '../widgets/fixed_item_form.dart';

class FixedItemsScreen extends StatefulWidget {
  final ExpenseItem item;
  final Function(ExpenseItem) onUpdate;

  const FixedItemsScreen({
    super.key,
    required this.item,
    required this.onUpdate,
  });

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
  ) {
    _currentItem.customFields.removeWhere((field) => field.key == key);

    _currentItem.customFields.add(
      CustomField(
        key: key,
        value: value,
        type: type,
        recurrencePeriod: recurrencePeriod,
        recurrenceUnit: recurrenceUnit,
      ),
    );

    _notifyUpdate();
  }

  void _removeFixedField(String key) {
    _currentItem.customFields.removeWhere((field) => field.key == key);
    _notifyUpdate();
  }

  void _openEditDialog(CustomField field) {
    final valueController = TextEditingController(text: field.value.toString());
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Editar ${field.key}'),
        content: TextField(
          controller: valueController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Novo Valor'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancelar')),
          TextButton(
            onPressed: () {
              final novoValor = double.tryParse(valueController.text.replaceAll(',', '.'));
              
              if (novoValor != null) {
                _addFixedField(
                  field.key, 
                  novoValor, 
                  field.type,
                  field.recurrencePeriod,
                  field.recurrenceUnit,
                ); 
                Navigator.of(ctx).pop();
              }
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // CORREÇÃO AQUI: Adicionado '&& f.recurrencePeriod > 0'
    // Isso garante que gastos imediatos (period == 0) não apareçam nesta lista.
    final fixedFields = _currentItem.customFields
        .where((f) => f.type != CustomFieldType.info && f.value is double && f.recurrencePeriod > 0)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuração de Custos Fixos'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Itens Recorrentes',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Text(
              'Manutenções, Seguros, Impostos diluídos no tempo.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const Divider(),

            if (fixedFields.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text('Nenhum item recorrente registrado.', style: TextStyle(fontStyle: FontStyle.italic)),
              ),

            ...fixedFields.map((field) {
              double monthlyImpact = 0.0;
              if (field.value is double && field.recurrencePeriod > 0) {
                 final val = field.value as double;
                 switch(field.recurrenceUnit) {
                   case PeriodicityUnit.days: monthlyImpact = (val / field.recurrencePeriod) * 30; break;
                   case PeriodicityUnit.months: monthlyImpact = val / field.recurrencePeriod; break;
                   case PeriodicityUnit.years: monthlyImpact = val / (field.recurrencePeriod * 12); break;
                 }
              }

              final isCost = field.type == CustomFieldType.cost;
              final iconColor = isCost ? Colors.red : Colors.green;
              
              String unitText = '';
              switch(field.recurrenceUnit) {
                case PeriodicityUnit.days: unitText = 'Dias'; break;
                case PeriodicityUnit.months: unitText = 'Meses'; break;
                case PeriodicityUnit.years: unitText = 'Anos'; break;
              }

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 4),
                child: ListTile(
                  leading: Icon(isCost ? Icons.arrow_circle_up : Icons.arrow_circle_down, color: iconColor),
                  title: Text(field.key, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Total: R\$ ${field.formattedValue}'),
                      Text(
                        'A cada ${field.recurrencePeriod} $unitText -> R\$ ${monthlyImpact.toStringAsFixed(2)}/mês',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                      ),
                    ],
                  ),
                  onTap: () => _openEditDialog(field),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                    onPressed: () => _removeFixedField(field.key),
                  ),
                ),
              );
            }),

            const SizedBox(height: 32),
            const Divider(),

            const Text('Adicionar Novo', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),

            FixedItemForm(
              onAdd: _addFixedField,
            ),
            
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}