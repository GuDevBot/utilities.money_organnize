import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

import '../models/custom_field.dart';

enum VariableType { cost, income }

class VariableTransationForm extends StatefulWidget {
  final Function(String key, double value, CustomFieldType type) onAdd;

  const VariableTransationForm({super.key, required this.onAdd});

  @override
  State<VariableTransationForm> createState() => _VariableTransationFormState();
}

class _VariableTransationFormState extends State<VariableTransationForm> {
  final _keyController = TextEditingController();
  final _valueController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  VariableType _selectedType = VariableType.cost;

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final key = _keyController.text.trim();
      final valueString = _valueController.text.trim().replaceAll(',', '.');
      final valueAsDouble = double.tryParse(valueString);

      if (valueAsDouble == null) return;

      final expenseType = _selectedType == VariableType.cost
          ? CustomFieldType.cost
          : CustomFieldType.income;

      widget.onAdd(key, valueAsDouble, expenseType);

      _keyController.clear();
      _valueController.clear();
      setState(() {
        _selectedType = VariableType.cost;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Form(
      key: _formKey,
      child: Column(
        children: [
          DropdownButtonFormField<VariableType>(
            value: _selectedType,
            decoration: InputDecoration(
              labelText: l10n.transactionType,
              border: const OutlineInputBorder(),
            ),
            items: [
              DropdownMenuItem(value: VariableType.cost, child: Text(l10n.expense)),
              DropdownMenuItem(value: VariableType.income, child: Text(l10n.income)),
            ],
            onChanged: (VariableType? newValue) {
              if (newValue != null) {
                setState(() => _selectedType = newValue);
              }
            },
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _keyController,
                  decoration: InputDecoration(
                    labelText: l10n.fieldName,
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return l10n.requiredField;
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextFormField(
                  controller: _valueController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: '${l10n.value} (R\$)',
                    hintText: 'Ex: 800.00',
                    border: const OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) return l10n.requiredField;
                    if (double.tryParse(value.replaceAll(',', '.')) == null) {
                      return l10n.invalidValue;
                    }
                    return null;
                  },
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add_circle, color: Colors.green),
                onPressed: _submit,
                tooltip: l10n.add,
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _keyController.dispose();
    _valueController.dispose();
    super.dispose();
  }
}