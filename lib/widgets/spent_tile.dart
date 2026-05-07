import 'package:flutter/material.dart';
import 'package:examen_practico/models/spent_model.dart';

class SpentTile extends StatelessWidget {
  final SpentModel spent;
  final VoidCallback onToggle;

  const SpentTile({
    super.key,
    required this.spent,
    required this.onToggle
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(
          spent.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
              Text(
                spent.amount.toString(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                spent.date.toIso8601String(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Checkbox(
                value: spent.status,
                onChanged: (bool? newValue) {
                  if (newValue != null) {
                    onToggle();
                  }
                },
              ),
            const SizedBox(height: 4),
            Text(
              spent.pendingSync
                  ? 'Sincronización pendiente'
                  : 'Sincronizada',
              style: TextStyle(
                color: spent.pendingSync
                    ? Theme.of(context).colorScheme.error
                    : Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
      )
    );
  }
}