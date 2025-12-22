import 'package:flutter/material.dart';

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

      // 1. Garante que o valor é double e captura o erro de parsing
      final valueAsDouble = double.tryParse(valueString);

      if (valueAsDouble == null) {
        return;
      }

      // 2. Converte o tipo interno do formulário para o tipo do modelo
      final expenseType = _selectedType == VariableType.cost
          ? CustomFieldType.cost
          : CustomFieldType.income;

      // 3. Chama a função onAdd com o valor correto
      widget.onAdd(key, valueAsDouble, expenseType);

      // Limpa os campos após a submissão
      _keyController.clear();
      _valueController.clear();
      setState(() {
        _selectedType = VariableType.cost;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          DropdownButtonFormField<VariableType>(
            value: _selectedType,
            decoration: const InputDecoration(
              labelText: 'Tipo de Transação',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(value: VariableType.cost, child: Text('Custo')),
              DropdownMenuItem(
                value: VariableType.income,
                child: Text('Ganho'),
              ),
            ],
            onChanged: (VariableType? newValue) {
              // ✨ CORRIGIDO: Usa VariableType
              if (newValue != null) {
                setState(() {
                  _selectedType = newValue;
                });
              }
            },
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              // Campo para o nome/chave (Ex: IPVA)
              Expanded(
                child: TextFormField(
                  controller: _keyController,
                  decoration: const InputDecoration(
                    labelText: 'Nome do Campo (Chave)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'O nome do campo é obrigatório';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 16),
              // Campo para o valor (Ex: 800.00)
              Expanded(
                child: TextFormField(
                  controller: _valueController,
                  // Sugestão: Use teclado numérico já que o tipo é double
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Valor (R\$)', // Texto mais claro
                    hintText: 'Ex: 800.00',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'O valor é obrigatório';
                    }
                    // Valida se pode ser convertido para double
                    if (double.tryParse(value.replaceAll(',', '.')) == null) {
                      return 'Insira um número válido.';
                    }
                    return null;
                  },
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add_circle, color: Colors.green),
                onPressed: _submit,
                tooltip: 'Adicionar Campo',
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
