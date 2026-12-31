import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/app_text.dart';
import '../models/saved_diagram.dart';
import 'diagram_thumbnail.dart';

/// Lo que se puede hacer con un diagrama desde el inicio.
enum DiagramAction { details, edit, copy, export, delete }

/// Texto con la cantidad de nodos: "1 nodo", "12 nodos".
String nodeCountText(SavedDiagram diagram) {
  final count = diagram.nodes.length;
  return count == 1 ? tr('1 nodo') : tr('{0} nodos', [count]);
}

/// Abre el menú de un diagrama y devuelve la opción elegida.
///
/// Las plantillas no se pueden cambiar ni eliminar.
Future<DiagramAction?> showDiagramOptions(
  BuildContext context,
  SavedDiagram diagram,
) =>
    _showSheet(context, (context) => _DiagramOptions(diagram: diagram));

/// Abre una lista para elegir uno de [values].
Future<T?> showChoiceSheet<T>(
  BuildContext context, {
  required String title,
  required List<T> values,
  required IconData Function(T) icon,
  required String Function(T) label,
}) =>
    _showSheet(
      context,
      (context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SheetHeader(title: title),
          for (final value in values)
            _SheetOption(icon: icon(value), label: label(value), value: value),
        ],
      ),
    );

/// Muestra los datos de un diagrama.
Future<void> showDiagramDetails(BuildContext context, SavedDiagram diagram) {
  final date = DateFormat('dd/MM/yyyy HH:mm');
  final rows = [
    if (diagram.description.trim().isNotEmpty)
      (tr('Descripción'), diagram.description.trim()),
    (tr('Nodos'), '${diagram.nodes.length}'),
    (tr('Conexiones'), '${diagram.connections.length}'),
    if (!diagram.isTemplate) ...[
      (tr('Creación'), date.format(diagram.createdAt)),
      (tr('Modificación'), date.format(diagram.updatedAt)),
    ],
  ];
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(diagram.name),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (label, value) in rows)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: Theme.of(context).textTheme.labelMedium),
                    Text(value, style: Theme.of(context).textTheme.bodyLarge),
                  ],
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(tr('Cerrar')),
        ),
      ],
    ),
  );
}

Future<T?> _showSheet<T>(BuildContext context, WidgetBuilder builder) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        top: false,
        child: SingleChildScrollView(child: builder(context)),
      ),
    );

class _DiagramOptions extends StatelessWidget {
  const _DiagramOptions({required this.diagram});

  final SavedDiagram diagram;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final date = DateFormat('dd/MM/yy').format(diagram.updatedAt);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SheetHeader(
          title: diagram.name,
          subtitle: diagram.isTemplate
              ? nodeCountText(diagram)
              : '$date • ${nodeCountText(diagram)}',
        ),
        Container(
          height: 200,
          color: isDark ? const Color(0xFF334155) : Colors.grey[100],
          child: DiagramThumbnail(
            nodes: diagram.nodes,
            connections: diagram.connections,
            placeholder: const Center(
              child: Icon(Icons.account_tree, size: 48, color: Colors.grey),
            ),
          ),
        ),
        const SizedBox(height: 8),
        _SheetOption(
          icon: Icons.info_outline,
          label: tr('Detalles'),
          value: DiagramAction.details,
        ),
        if (!diagram.isTemplate)
          _SheetOption(
            icon: Icons.edit_outlined,
            label: tr('Editar nombre y descripción'),
            value: DiagramAction.edit,
          ),
        const Divider(height: 1),
        _SheetOption(
          icon: Icons.copy_outlined,
          label: diagram.isTemplate
              ? tr('Copiar a Mis Diagramas')
              : tr('Crear una copia'),
          value: DiagramAction.copy,
        ),
        _SheetOption(
          icon: Icons.ios_share,
          label: tr('Exportar y compartir'),
          value: DiagramAction.export,
        ),
        if (!diagram.isTemplate) ...[
          const Divider(height: 1),
          _SheetOption(
            icon: Icons.delete_outline,
            label: tr('Eliminar diagrama'),
            value: DiagramAction.delete,
            color: isDark ? Colors.red[300] : Colors.red[700],
          ),
        ],
      ],
    );
  }
}

class _SheetHeader extends StatelessWidget {
  const _SheetHeader({required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 8, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                if (subtitle case final subtitle?)
                  Text(subtitle, style: textTheme.bodyMedium),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            tooltip: tr('Cerrar'),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

/// Opción que cierra el menú y devuelve [value].
class _SheetOption extends StatelessWidget {
  const _SheetOption({
    required this.icon,
    required this.label,
    required this.value,
    this.color,
  });

  final IconData icon;
  final String label;
  final Object? value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? Theme.of(context).colorScheme.onSurface;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      leading: Icon(icon, color: color),
      title: Text(label, style: TextStyle(color: color)),
      onTap: () => Navigator.of(context).pop(value),
    );
  }
}
