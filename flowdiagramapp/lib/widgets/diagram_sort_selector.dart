import 'package:flutter/material.dart';
import '../l10n/app_text.dart';
import '../models/diagram_sort.dart';

/// Menú para elegir por qué dato se ordena y flecha para invertir el sentido.
class DiagramSortSelector extends StatelessWidget {
  const DiagramSortSelector({
    super.key,
    required this.sort,
    required this.fields,
    required this.onChanged,
  });

  final DiagramSort sort;
  final List<DiagramSortField> fields;
  final ValueChanged<DiagramSort> onChanged;

  static String _label(DiagramSortField field) => switch (field) {
        DiagramSortField.name => tr('Nombre'),
        DiagramSortField.modified => tr('Modificación'),
        DiagramSortField.created => tr('Creación'),
        DiagramSortField.size => tr('Tamaño'),
      };

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = isDark ? Colors.grey[300]! : Colors.grey[800]!;
    final selectedColor = isDark ? const Color(0xFF34D399) : Colors.teal;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        PopupMenuButton<DiagramSortField>(
          tooltip: tr('Ordenar por'),
          position: PopupMenuPosition.under,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          onSelected: (field) {
            if (field != sort.field) onChanged(DiagramSort.by(field));
          },
          itemBuilder: (context) => [
            for (final field in fields)
              PopupMenuItem(
                value: field,
                child: Semantics(
                  selected: field == sort.field,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _label(field),
                        style: field == sort.field
                            ? TextStyle(
                                color: selectedColor,
                                fontWeight: FontWeight.bold)
                            : null,
                      ),
                      const SizedBox(width: 24),
                      Icon(Icons.check,
                          size: 20,
                          color: field == sort.field
                              ? selectedColor
                              : Colors.transparent),
                    ],
                  ),
                ),
              ),
          ],
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.sort, size: 20, color: color),
                const SizedBox(width: 6),
                Text(_label(sort.field),
                    style: TextStyle(fontSize: 14, color: color)),
              ],
            ),
          ),
        ),
        Container(width: 1, height: 18, color: color.withOpacity(0.4)),
        IconButton(
          icon: Icon(sort.ascending ? Icons.arrow_upward : Icons.arrow_downward,
              size: 20),
          color: color,
          tooltip:
              sort.ascending ? tr('Orden ascendente') : tr('Orden descendente'),
          onPressed: () => onChanged(sort.reversed),
        ),
      ],
    );
  }
}
