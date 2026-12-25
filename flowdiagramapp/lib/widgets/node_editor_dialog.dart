import 'package:flutter/material.dart';
import '../models/diagram_node.dart';
import '../models/terminal_info.dart';
import 'process_node_dialog.dart';
import 'decision_node_dialog.dart';
import 'data_node_dialog.dart';
import 'preparation_node_dialog.dart';
import 'subprocess_node_dialog.dart';
import 'connector_node_dialog.dart';
import 'comment_node_dialog.dart';
import 'terminal_node_dialog.dart';
import '../l10n/app_text.dart';

class NodeEditorDialog extends StatefulWidget {
  final DiagramNode node;

  /// Opción marcada al abrir un nodo Inicio/Fin que todavía no tiene texto.
  final TerminalRole newTerminalRole;

  const NodeEditorDialog({
    super.key,
    required this.node,
    this.newTerminalRole = TerminalRole.start,
  });

  @override
  State<NodeEditorDialog> createState() => _NodeEditorDialogState();
}

class _NodeEditorDialogState extends State<NodeEditorDialog> {
  late TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.node.text);
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Para nodos de inicio y fin, usar el diálogo especializado
    if (widget.node.type == NodeType.terminal) {
      return TerminalNodeDialog(
        node: widget.node,
        newTerminalRole: widget.newTerminalRole,
      );
    }

    // Para nodos de proceso, usar el diálogo especializado
    if (widget.node.type == NodeType.process) {
      return ProcessNodeDialog(node: widget.node);
    }

    // Para nodos de decisión, usar el diálogo especializado
    if (widget.node.type == NodeType.decision) {
      return DecisionNodeDialog(node: widget.node);
    }

    // Para nodos de datos (entrada/salida), usar el diálogo especializado
    if (widget.node.type == NodeType.data) {
      return DataNodeDialog(node: widget.node);
    }

    // Para nodos de preparación/inicialización, usar el diálogo especializado
    if (widget.node.type == NodeType.preparation) {
      return PreparationNodeDialog(node: widget.node);
    }

    // Para nodos de subproceso/predefined process, usar el diálogo especializado
    if (widget.node.type == NodeType.predefinedProcess) {
      return SubprocessNodeDialog(node: widget.node);
    }

    // Para nodos de conector (in-page y off-page), usar el diálogo especializado
    if (widget.node.type == NodeType.connector ||
        widget.node.type == NodeType.offPageConnector) {
      return ConnectorNodeDialog(node: widget.node);
    }

    // Para nodos de comentario/anotación, usar el diálogo especializado
    if (widget.node.type == NodeType.comment ||
        widget.node.type == NodeType.annotation) {
      return CommentNodeDialog(node: widget.node);
    }

    String dialogTitle;
    String hintText;

    switch (widget.node.type) {
      case NodeType.process:
        dialogTitle = tr('Editar Proceso');
        hintText = tr('Describe el proceso (ej: suma = a + b)');
        break;
      case NodeType.decision:
        dialogTitle = tr('Editar Condición');
        hintText = tr('¿Condición? (ej: edad >= 18)');
        break;
      case NodeType.preparation:
        dialogTitle = tr('Editar Preparación');
        hintText = tr('Inicialización de bucle (ej: i = 0, contador = 1)');
        break;
      case NodeType.data:
        dialogTitle = tr('Editar Dato');
        hintText =
            tr('Describe entrada o salida (ej: leer edad, mostrar resultado)');
        break;
      case NodeType.predefinedProcess:
        dialogTitle = tr('Editar Subproceso/Función');
        hintText = tr('Nombre de la función (ej: calcularPromedio)');
        break;
      // ISO 5807 symbols without specialized dialogs use default
      default:
        dialogTitle = tr('Editar {0}', [widget.node.type.isoName]);
        hintText = tr('Ingrese el texto del nodo');
        break;
    }

    return AlertDialog(
      title: Text(dialogTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr('Tipo: {0}', [_getNodeTypeName(widget.node.type)]),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _textController,
            decoration: InputDecoration(
              labelText: tr('Texto'),
              hintText: hintText,
              border: const OutlineInputBorder(),
            ),
            maxLines: 3,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(tr('Cancelar')),
        ),
        FilledButton(
          onPressed: () {
            Navigator.of(context).pop(_textController.text);
          },
          child: Text(tr('Guardar')),
        ),
      ],
    );
  }

  String _getNodeTypeName(NodeType type) {
    switch (type) {
      case NodeType.terminal:
        return tr('Terminal (Inicio/Fin)');
      case NodeType.process:
        return tr('Proceso');
      case NodeType.decision:
        return tr('Decisión');
      case NodeType.preparation:
        return tr('Preparación');
      case NodeType.data:
        return tr('Dato (Entrada/Salida)');
      case NodeType.predefinedProcess:
        return tr('Subproceso/Función');
      default:
        return type.isoName;
    }
  }
}
