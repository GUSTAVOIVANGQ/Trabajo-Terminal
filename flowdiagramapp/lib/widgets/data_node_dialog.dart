import 'package:flutter/material.dart';
import '../models/diagram_node.dart';
import '../models/flow_keywords.dart';
import '../models/node_dialog_result.dart';
import '../services/diagram_language_service.dart';
import 'option_card.dart';

class DataNodeDialog extends StatefulWidget {
  final DiagramNode node;

  const DataNodeDialog({super.key, required this.node});

  @override
  State<DataNodeDialog> createState() => _DataNodeDialogState();
}

class _DataNodeDialogState extends State<DataNodeDialog> {
  DataVerb _action = DataVerb.read;
  String _selectedDataType = 'auto';
  late TextEditingController _inputController;
  late TextEditingController _messageController;
  late TextEditingController _variablesController;
  late TextEditingController _returnController;

  @override
  void initState() {
    super.initState();
    _parseExistingText();
  }

  void _parseExistingText() {
    String text = widget.node.text.trim();
    _inputController = TextEditingController();
    _messageController = TextEditingController();
    _variablesController = TextEditingController();
    _returnController = TextEditingController();
    _selectedDataType = widget.node.metadata['inputType'] as String? ?? 'auto';

    final cleaned = FlowKeywords.withoutDataVerb(text);
    _action = FlowKeywords.dataVerb(text) ?? DataVerb.read;
    if (_action == DataVerb.returns) {
      _returnController.text = cleaned.replaceFirst(RegExp(r'\s*;$'), '');
    } else if (_action == DataVerb.write) {
      final stringMatch =
          RegExp(r'^"([^"]*)"(?:,\s*(.*))?$').firstMatch(cleaned);
      if (stringMatch != null) {
        _messageController.text = stringMatch.group(1) ?? '';
        _variablesController.text = stringMatch.group(2) ?? '';
      } else if (cleaned.startsWith('"') && cleaned.endsWith('"')) {
        _messageController.text = cleaned.replaceAll('"', '');
      } else {
        _variablesController.text = cleaned;
      }
    } else {
      _inputController.text = cleaned;
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    _messageController.dispose();
    _variablesController.dispose();
    _returnController.dispose();
    super.dispose();
  }

  String _generateText() {
    final words = DiagramLanguageService().words;
    if (_action == DataVerb.returns) {
      final value = _returnController.text.trim();
      return value.isEmpty ? '' : '${words.returnLabel} $value';
    } else if (_action == DataVerb.read) {
      final content = _inputController.text.trim();
      if (content.isEmpty) return '';
      return '${words.readLabel} $content';
    } else {
      final msg = _messageController.text.trim();
      final vars = _variablesController.text.trim();

      if (msg.isEmpty && vars.isEmpty) return '';

      if (msg.isNotEmpty && vars.isNotEmpty) {
        return '${words.writeLabel} "$msg", $vars';
      } else if (msg.isNotEmpty) {
        return '${words.writeLabel} "$msg"';
      } else {
        return '${words.writeLabel} $vars';
      }
    }
  }

  static const Map<DataVerb, IconData> _icons = {
    DataVerb.read: Icons.input,
    DataVerb.write: Icons.output,
    DataVerb.returns: Icons.keyboard_return,
  };

  Widget _buildAction(DataVerb action, String label, String description) {
    return Expanded(
      child: OptionCard(
        label: label,
        description: description,
        icon: _icons[action]!,
        selected: _action == action,
        onTap: () => setState(() => _action = action),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final preview = _generateText();

    return AlertDialog(
      title: Row(
        children: [
          Icon(
            _icons[_action],
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 8),
          const Text('Entrada / Salida'),
        ],
      ),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.85,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Selector Entrada / Salida / Retorno
              const Text('Tipo de operación',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 10),
              // Las tres tarjetas toman la altura de la más alta.
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildAction(DataVerb.read, 'Entrada', 'Pide un dato'),
                    const SizedBox(width: 8),
                    _buildAction(DataVerb.write, 'Salida', 'Muestra un dato'),
                    const SizedBox(width: 8),
                    _buildAction(
                        DataVerb.returns, 'Retorno', 'Devuelve un dato'),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Campo de dato/variable
              if (_action == DataVerb.returns) ...[
                const Text(
                  'Valor que devuelve la función',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _returnController,
                  decoration: const InputDecoration(
                    hintText: 'Ej: resultado, a + b',
                    border: OutlineInputBorder(),
                  ),
                  autocorrect: false,
                  onChanged: (_) => setState(() {}),
                ),
              ] else if (_action == DataVerb.read) ...[
                const Text(
                  'Variable donde se guarda',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _inputController,
                  decoration: const InputDecoration(
                    hintText: 'Ej: edad, nombre, numero',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Tipo de dato',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _selectedDataType,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  items: const [
                    DropdownMenuItem(
                        value: 'auto', child: Text('Auto (Inferir)')),
                    DropdownMenuItem(value: 'int', child: Text('Entero (int)')),
                    DropdownMenuItem(
                        value: 'float', child: Text('Decimal (float)')),
                    DropdownMenuItem(
                        value: 'char', child: Text('Carácter (char)')),
                    DropdownMenuItem(
                        value: 'string', child: Text('Texto (string)')),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => _selectedDataType = val);
                    }
                  },
                ),
              ] else ...[
                const Text(
                  'Mensaje a mostrar',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _messageController,
                  decoration: const InputDecoration(
                    hintText: 'Ej: El resultado es',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Variables (Opcional)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _variablesController,
                  decoration: const InputDecoration(
                    hintText: 'Ej: resultado, suma',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ],
              const SizedBox(height: 20),

              // Vista previa
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.visibility,
                            size: 16,
                            color: Theme.of(context).colorScheme.primary),
                        const SizedBox(width: 6),
                        Text('Vista previa',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.primary,
                                fontSize: 13)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      preview.isEmpty ? '(completa el campo)' : preview,
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 14,
                        color: preview.isEmpty ? Colors.grey : Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: preview.isEmpty
              ? null
              : () {
                  if (_action == DataVerb.read) {
                    if (_selectedDataType == 'auto') {
                      widget.node.metadata.remove('inputType');
                    } else {
                      widget.node
                          .updateMetadata('inputType', _selectedDataType);
                    }
                  }
                  Navigator.of(context).pop(NodeDialogResult.simple(preview));
                },
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
