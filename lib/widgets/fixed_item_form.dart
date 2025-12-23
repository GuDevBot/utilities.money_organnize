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
    double interestRate, // Novo parâmetro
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
      final interest = double.parse(
        _interestController.text.replaceAll(',', '.'),
      );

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
              Row(
                children: [
                  // JUROS ocupa metade da linha
                  Expanded(
                    flex: 5, // Dá um pouco mais de espaço
                    child: TextFormField(
                      controller: _interestController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      decoration: InputDecoration(
                        labelText: l10n.interestRate, // "Juros/Taxa (%)"
                        hintText: '+10',
                        border: OutlineInputBorder(),
                        isDense: true, // Ajuda a economizar altura vertical
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 16), // Espaço de respiro
                  // FREQUÊNCIA ocupa a outra metade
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
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _interestController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      decoration: InputDecoration(
                        labelText: l10n.interestRate,
                        hintText: '+10 ou -5',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 12,
                        ),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    l10n.every,
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 50,
                    child: TextFormField(
                      controller: _recurrencePeriodController,
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(vertical: 10),
                      ),
                      onChanged: (_) => setState(() {}),
                      validator: (v) {
                        final n = int.tryParse(v ?? '');
                        return (n == null || n <= 0) ? '?' : null;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<PeriodicityUnit>(
                      value: _selectedUnit,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: PeriodicityUnit.days,
                          child: Text(l10n.days),
                        ),
                        DropdownMenuItem(
                          value: PeriodicityUnit.months,
                          child: Text(l10n.months),
                        ),
                        DropdownMenuItem(
                          value: PeriodicityUnit.years,
                          child: Text(l10n.years),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _selectedUnit = v);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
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
