import 'package:flutter/material.dart';
import '../compiler/program_flow.dart';
import '../compiler/source_text.dart';
import '../models/diagram_node.dart';
import '../models/flow_keywords.dart';
import '../models/node_dialog_result.dart';
import '../models/terminal_info.dart';
import '../services/diagram_language_service.dart';
import 'option_card.dart';

/// Diálogo de los nodos Inicio y Fin: se elige la opción, sin escribir nada.
///
/// En "Ajustes avanzados" el nodo puede pertenecer a una función en lugar de
/// al programa principal.
class TerminalNodeDialog extends StatefulWidget {
  final DiagramNode node;

  /// Opción marcada cuando el nodo todavía no tiene texto.
  final TerminalRole newTerminalRole;

  const TerminalNodeDialog({
    super.key,
    required this.node,
    this.newTerminalRole = TerminalRole.start,
  });

  @override
  State<TerminalNodeDialog> createState() => _TerminalNodeDialogState();
}

class _TerminalNodeDialogState extends State<TerminalNodeDialog> {
  static final RegExp _signature =
      RegExp(r'^([A-Za-z_]\w*)\s*(?:\(([^()]*)\))?$');

  /// Nombres que el C generado ya usa para otra cosa.
  static const Set<String> _reservedNames = {
    'auto', 'break', 'case', 'char', 'const', 'continue', 'default', 'do', //
    'double', 'else', 'enum', 'extern', 'float', 'for', 'goto', 'if', 'int',
    'long', 'register', 'return', 'short', 'signed', 'sizeof', 'static',
    'struct', 'switch', 'typedef', 'union', 'unsigned', 'void', 'volatile',
    'while', 'bool', 'true', 'false', 'printf', 'scanf',
  };

  late TerminalRole _role;
  final FlowLanguage _language = DiagramLanguageService().language;
  late final TextEditingController _functionController;

  @override
  void initState() {
    super.initState();
    final info = TerminalInfo.of(widget.node);
    final isNew = widget.node.text.trim().isEmpty;
    _role = isNew || info.role == TerminalRole.unknown
        ? widget.newTerminalRole
        : info.role;
    _functionController = TextEditingController(
      text: !info.isFunction
          ? ''
          : info.parameters.isEmpty
              ? info.functionName
              : '${info.functionName}(${info.parameters})',
    );
  }

  @override
  void dispose() {
    _functionController.dispose();
    super.dispose();
  }

  String? get _functionError {
    final text = _functionController.text.trim();
    if (text.isEmpty) return null;
    final match = _signature.firstMatch(text);
    if (match == null) return 'Escríbela así: Suma(x, y)';
    final name = match.group(1)!;
    if (_reservedNames.contains(name) ||
        FlowKeywords.mainProgramWords.contains(FlowKeywords.fold(name))) {
      return 'Usa otro nombre: "$name" está reservado';
    }
    final parameters = match.group(2) ?? '';
    if (FlowParameter.parseAll(parameters).length !=
        splitTopLevel(parameters, ',').length) {
      return 'Revisa los parámetros, por ejemplo: int x, float y';
    }
    return null;
  }

  String get _text {
    var function = _functionController.text.trim();
    if (function.isNotEmpty && _role == TerminalRole.end) {
      function = _signature.firstMatch(function)?.group(1) ?? function;
    }
    final text = TerminalInfo.textFor(
      _role,
      function: function,
      language: _language,
    );
    // Los paréntesis distinguen "Inicio suma()" del texto "Inicio suma".
    final needsParentheses =
        function.isNotEmpty && !TerminalInfo.parse(text).isFunction;
    return needsParentheses ? '$text()' : text;
  }

  void _save() {
    widget.node.updateMetadata(TerminalInfo.roleKey, _role.name);
    Navigator.of(context).pop(NodeDialogResult.simple(_text));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final words = FlowKeywords.vocabularies[_language]!;
    final error = _functionError;

    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.flag, color: colors.primary),
          const SizedBox(width: 8),
          const Expanded(child: Text('Inicio / Fin')),
        ],
      ),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.85,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: OptionCard(
                      label: words.startLabel,
                      description: 'Aquí empieza el programa',
                      icon: Icons.play_circle_outline,
                      selected: _role == TerminalRole.start,
                      onTap: () => setState(() => _role = TerminalRole.start),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OptionCard(
                      label: words.endLabel,
                      description: 'Aquí termina el programa',
                      icon: Icons.stop_circle_outlined,
                      selected: _role == TerminalRole.end,
                      onTap: () => setState(() => _role = TerminalRole.end),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Theme(
                data: Theme.of(context)
                    .copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  title: const Text('Ajustes avanzados'),
                  tilePadding: EdgeInsets.zero,
                  childrenPadding: const EdgeInsets.only(top: 8, bottom: 8),
                  initiallyExpanded: _functionController.text.isNotEmpty,
                  children: [
                    TextField(
                      controller: _functionController,
                      decoration: InputDecoration(
                        labelText: 'Función (opcional)',
                        hintText: 'Suma(x, y)',
                        helperText: 'Vacío: programa principal (main)',
                        errorText: error,
                        border: const OutlineInputBorder(),
                      ),
                      autocorrect: false,
                      enableSuggestions: false,
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                ),
              ),
              if (_functionController.text.trim().isNotEmpty && error == null)
                Text(
                  _text,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    color: colors.onSurfaceVariant,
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
          onPressed: error == null ? _save : null,
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
