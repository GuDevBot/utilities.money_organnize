import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

import '../models/custom_field.dart';

class FixedItemForm extends StatefulWidget {
  final Function(
    String key,
    double value,
    CustomFieldType type,
    int recurrencePeriod,
    PeriodicityUnit recurrenceUnit,
    double interestRate,
  )
  onAdd;

  const FixedItemForm({super.key, required this.onAdd});

  @override
  State<FixedItemForm> createState() => _FixedItemFormState();
}

class _FixedItemFormState extends State<FixedItemForm> {
  final _formKey = GlobalKey<FormState>();
  final _keyController = TextEditingController();
  final _valueController = TextEditingController();
  final _recurrencePeriodController = TextEditingController(text: '1');
  final _interestController = TextEditingController(
    text: '0',
  ); // Controlador de Juros

  CustomFieldType _selectedType = CustomFieldType.cost;
  PeriodicityUnit _selectedUnit = PeriodicityUnit.months;

  @override
  void dispose() {
    _keyController.dispose();
    _valueController.dispose();
    _recurrencePeriodController.dispose();
    _interestController.dispose();
    super.dispose();
  }

  double _calculateMonthlyPreview() {
    final value =
        double.tryParse(_valueController.text.replaceAll(',', '.')) ?? 0.0;
    final period = int.tryParse(_recurrencePeriodController.text) ?? 1;
    final interest =
        double.tryParse(_interestController.text.replaceAll(',', '.')) ?? 0.0;

    if (period == 0) return 0.0;

    // Aplica juros antes de dividir
    final totalWithInterest = value * (1 + (interest / 100));

    switch (_selectedUnit) {
      case PeriodicityUnit.days:
        return (totalWithInterest / period) * 30;
      case PeriodicityUnit.months:
        return totalWithInterest / period;
      case PeriodicityUnit.years:
        return totalWithInterest / (period * 12);
    }
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final key = _keyController.text.trim();
      final value = double.parse(_valueController.text.replaceAll(',', '.'));
      final period = int.parse(_recurrencePeriodController.text);

      final interest =
          double.tryParse(_interestController.text.replaceAll(',', '.')) ?? 0.0;

      widget.onAdd(key, value, _selectedType, period, _selectedUnit, interest);

      _keyController.clear();
      _valueController.clear();
      _recurrencePeriodController.text = '1';
      _interestController.text = '0';
      setState(() {
        _selectedType = CustomFieldType.cost;
        _selectedUnit = PeriodicityUnit.months;
      });

      FocusScope.of(context).unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
              // 1. SELETOR DE TIPO (CUSTO / GANHO)
              Row(
                children: [
                  Expanded(
                    child: SegmentedButton<CustomFieldType>(
                      segments: [
                        ButtonSegment(
                          value: CustomFieldType.cost,
                          label: Text(l10n.expense),
                          icon: Icon(Icons.money_off),
                        ),
                        ButtonSegment(
                          value: CustomFieldType.income,
                          label: Text(l10n.income),
                          icon: Icon(Icons.attach_money),
                        ),
                      ],
                      selected: {_selectedType},
                      onSelectionChanged: (Set<CustomFieldType> newSelection) {
                        setState(() => _selectedType = newSelection.first);
                      },
                      style: ButtonStyle(
                        backgroundColor:
                            WidgetStateProperty.resolveWith<Color?>((states) {
                              if (states.contains(WidgetState.selected)) {
                                return _selectedType == CustomFieldType.cost
                                    ? Colors.red.shade100
                                    : Colors.green.shade100;
                              }
                              return null;
                            }),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // 2. CAMPOS DE NOME E VALOR (Restaurado!)
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      controller: _keyController,
                      decoration: InputDecoration(
                        labelText: l10n.name,
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) =>
                          v == null || v.isEmpty ? l10n.requiredField : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _valueController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: l10n.baseValue,
                        prefixText: 'R\$ ',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (_) => setState(() {}),
                      validator: (v) =>
                          (v == null ||
                              v.isEmpty ||
                              double.tryParse(v.replaceAll(',', '.')) == null)
                          ? l10n.invalidValue
                          : null,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // 3. JUROS E FREQUÊNCIA (O novo design otimizado)
              Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: TextFormField(
                      controller: _interestController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      decoration: InputDecoration(
                        labelText: l10n.interestRate,
                        hintText: '+10',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.every,
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey[700],
                            ),
                          ),
                          Row(
                            children: [
                              SizedBox(
                                width: 30,
                                child: TextFormField(
                                  controller: _recurrencePeriodController,
                                  textAlign: TextAlign.center,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    isCollapsed: true,
                                    border: InputBorder.none,
                                  ),
                                  onChanged: (_) => setState(() {}),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: DropdownButtonFormField<PeriodicityUnit>(
                                  value: _selectedUnit,
                                  isExpanded: true,
                                  decoration: const InputDecoration.collapsed(
                                    hintText: '',
                                  ),
                                  items: [
                                    DropdownMenuItem(
                                      value: PeriodicityUnit.days,
                                      child: Text(
                                        l10n.days,
                                        style: TextStyle(fontSize: 13),
                                      ),
                                    ),
                                    DropdownMenuItem(
                                      value: PeriodicityUnit.months,
                                      child: Text(
                                        l10n.months,
                                        style: TextStyle(fontSize: 13),
                                      ),
                                    ),
                                    DropdownMenuItem(
                                      value: PeriodicityUnit.years,
                                      child: Text(
                                        l10n.years,
                                        style: TextStyle(fontSize: 13),
                                      ),
                                    ),
                                  ],
                                  onChanged: (v) {
                                    if (v != null) {
                                      setState(() => _selectedUnit = v);
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // 4. PREVIEW E BOTÃO SALVAR
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isCost
                      ? Colors.red.withValues(alpha: 0.1)
                      : Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isCost
                        ? Colors.red.withValues(alpha: 0.3)
                        : Colors.green.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 16,
                      color: isCost
                          ? Colors.red.shade700
                          : Colors.green.shade700,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        monthlyPreview > 0
                            ? 'R\$ ${monthlyPreview.toStringAsFixed(2)} ${l10n.monthlyWithTax}'
                            : l10n.fillValues,
                        style: TextStyle(
                          color: isCost
                              ? Colors.red.shade800
                              : Colors.green.shade800,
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
                label: Text(l10n.save),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
