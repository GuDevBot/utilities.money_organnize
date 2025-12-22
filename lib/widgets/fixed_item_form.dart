import 'package:flutter/material.dart';
import '../models/custom_field.dart';

class FixedItemForm extends StatefulWidget {
  final Function(
    String key, 
    double value, 
    CustomFieldType type, 
    int recurrencePeriod, 
    PeriodicityUnit recurrenceUnit
  ) onAdd;

  const FixedItemForm({super.key, required this.onAdd});

  @override
  State<FixedItemForm> createState() => _FixedItemFormState();
}

class _FixedItemFormState extends State<FixedItemForm> {
  final _formKey = GlobalKey<FormState>();
  final _keyController = TextEditingController();
  final _valueController = TextEditingController();
  final _recurrencePeriodController = TextEditingController(text: '1');

  CustomFieldType _selectedType = CustomFieldType.cost;
  PeriodicityUnit _selectedUnit = PeriodicityUnit.months;

  @override
  void dispose() {
    _keyController.dispose();
    _valueController.dispose();
    _recurrencePeriodController.dispose();
    super.dispose();
  }

  double _calculateMonthlyPreview() {
    final value = double.tryParse(_valueController.text.replaceAll(',', '.')) ?? 0.0;
    final period = int.tryParse(_recurrencePeriodController.text) ?? 1;
    
    if (period == 0) return 0.0;

    switch (_selectedUnit) {
      case PeriodicityUnit.days:
        return (value / period) * 30;
      case PeriodicityUnit.months:
        return value / period;
      case PeriodicityUnit.years:
        return value / (period * 12);
    }
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final key = _keyController.text.trim();
      final value = double.parse(_valueController.text.replaceAll(',', '.'));
      final period = int.parse(_recurrencePeriodController.text);

      widget.onAdd(key, value, _selectedType, period, _selectedUnit);

      _keyController.clear();
      _valueController.clear();
      _recurrencePeriodController.text = '1';
      setState(() {
        _selectedType = CustomFieldType.cost;
        _selectedUnit = PeriodicityUnit.months;
      });
      
      FocusScope.of(context).unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final monthlyPreview = _calculateMonthlyPreview();
    final isCost = _selectedType == CustomFieldType.cost;

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: SegmentedButton<CustomFieldType>(
                      segments: const [
                        ButtonSegment(value: CustomFieldType.cost, label: Text('Despesa'), icon: Icon(Icons.money_off)),
                        ButtonSegment(value: CustomFieldType.income, label: Text('Ganho'), icon: Icon(Icons.attach_money)),
                      ],
                      selected: {_selectedType},
                      onSelectionChanged: (Set<CustomFieldType> newSelection) {
                        setState(() {
                          _selectedType = newSelection.first;
                        });
                      },
                      style: ButtonStyle(
                        backgroundColor: WidgetStateProperty.resolveWith<Color?>(
                          (states) {
                            if (states.contains(WidgetState.selected)) {
                              return _selectedType == CustomFieldType.cost 
                                ? Colors.red.shade100 
                                : Colors.green.shade100;
                            }
                            return null;
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      controller: _keyController,
                      decoration: const InputDecoration(labelText: 'Nome', border: OutlineInputBorder()),
                      validator: (v) => v == null || v.isEmpty ? 'Nome obrigatório' : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _valueController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Valor Total', prefixText: 'R\$ ', border: OutlineInputBorder()),
                      onChanged: (_) => setState(() {}),
                      validator: (v) => (v == null || v.isEmpty || double.tryParse(v.replaceAll(',', '.')) == null) ? 'Inválido' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text('A cada:', style: TextStyle(fontWeight: FontWeight.w500)),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 60,
                    child: TextFormField(
                      controller: _recurrencePeriodController,
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(vertical: 10)),
                      onChanged: (_) => setState(() {}),
                      validator: (v) {
                        final n = int.tryParse(v ?? '');
                        return (n == null || n <= 0) ? '?' : null;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<PeriodicityUnit>(
                      value: _selectedUnit,
                      decoration: const InputDecoration(border: OutlineInputBorder(), contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10)),
                      items: const [
                        DropdownMenuItem(value: PeriodicityUnit.days, child: Text('Dias')),
                        DropdownMenuItem(value: PeriodicityUnit.months, child: Text('Meses')),
                        DropdownMenuItem(value: PeriodicityUnit.years, child: Text('Anos')),
                      ],
                      onChanged: (v) { if (v != null) setState(() => _selectedUnit = v); },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  // CORREÇÃO AQUI: withOpacity -> withValues
                  color: isCost 
                    ? Colors.red.withValues(alpha: 0.1) 
                    : Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isCost 
                      ? Colors.red.withValues(alpha: 0.3) 
                      : Colors.green.withValues(alpha: 0.3)
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.info_outline, size: 16, color: isCost ? Colors.red.shade700 : Colors.green.shade700),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        monthlyPreview > 0
                            ? 'Isso equivale a R\$ ${monthlyPreview.toStringAsFixed(2)} por mês.'
                            : 'Preencha o valor e a frequência.',
                        style: TextStyle(
                          color: isCost ? Colors.red.shade800 : Colors.green.shade800,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.add),
                label: const Text('Adicionar Item Fixo'),
                style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}