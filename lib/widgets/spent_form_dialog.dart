import 'package:flutter/material.dart';


class SpentFormResult {
  final String title;
  final String amount;
  final bool status;
  final DateTime date;

  const SpentFormResult({
    required this.title,
    required this.amount,
    required this.status,
    required this.date,
  });
}

class SpentFormDialog extends StatefulWidget {
  const SpentFormDialog({super.key});

  @override
  State<SpentFormDialog> createState() => _SpentFormDialogState();
}

class _SpentFormDialogState extends State<SpentFormDialog> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();

  String? _titleError;
  bool _status = false;

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  void _save() {
  final title = _titleController.text.trim();
  final amount = _amountController.text.trim();
  final date = _dateController.text.trim();

  if (title.isEmpty) {
    setState(() {
      _titleError = 'El título no puede estar vacío.';
    });

    return;
  }

  final parsedDate = DateTime.tryParse(date);

  if (parsedDate == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Fecha inválida'),
      ),
    );

    return;
  }

  Navigator.of(context).pop(
    SpentFormResult(
      title: title,
      amount: amount,
      status: _status,
      date: parsedDate,
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nuevo gasto'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _titleController,
            autofocus: true,
            decoration: InputDecoration(
              labelText: 'Título',
              errorText: _titleError,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Monto',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _dateController,
            decoration: const InputDecoration(
              labelText: 'Fecha (YYYY-MM-DD)',
            ),
          ),
          CheckboxListTile(
            value: _status,
            onChanged: (value) {
              setState(() {
                _status = value ?? false;
              });
            },
            title: const Text('Aprobado'),
            controlAffinity: ListTileControlAffinity.leading,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text('Cancelar'),
        ),

        FilledButton(
          onPressed: _save,
          child: const Text('Aceptar'),
        ),
      ],
    );
  }
}
