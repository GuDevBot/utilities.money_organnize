import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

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
    final l10n = AppLocalizations.of(context)!;

    return AlertDialog(
      title: Text(l10n.newActivity),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _nameController,
          decoration: InputDecoration(labelText: l10n.newActivityHint),
          validator: (value) => (value == null || value.isEmpty) ? l10n.requiredField : null,
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.cancel)),
        FilledButton(onPressed: _submit, child: Text(l10n.create)),
      ],
    );
  }
}