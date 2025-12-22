import 'package:flutter/material.dart';

class NewExpenseItemDialog extends StatefulWidget {
  final Function({required String name}) onAddItem;

  const NewExpenseItemDialog({super.key, required this.onAddItem});

  @override
  State<NewExpenseItemDialog> createState() => _NewExpenseItemDialogState();
}

class _NewExpenseItemDialogState extends State<NewExpenseItemDialog> {
  final _nameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      widget.onAddItem(name: _nameController.text.trim());
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nova Atividade / Veículo'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _nameController,
          decoration: const InputDecoration(labelText: 'Nome (Ex: Uber, Venda de Bolos)'),
          validator: (value) => (value == null || value.isEmpty) ? 'O nome é obrigatório.' : null,
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancelar')),
        FilledButton(onPressed: _submit, child: const Text('Criar')),
      ],
    );
  }
}