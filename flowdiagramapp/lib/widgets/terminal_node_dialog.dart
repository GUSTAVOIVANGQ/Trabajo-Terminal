import 'package:flutter/material.dart';
import '../compiler/program_flow.dart';
import '../compiler/symbol_table.dart';
import '../models/diagram_node.dart';
import '../models/flow_keywords.dart';
import '../models/node_dialog_result.dart';
import '../models/terminal_info.dart';
import '../services/diagram_language_service.dart';
import 'function_parameters_editor.dart';
import 'option_card.dart';
import '../l10n/app_text.dart';

/// Diálogo de los nodos Inicio y Fin: se elige la opción, sin escribir nada.
///
/// En "Ajustes avanzados" el nodo puede pertenecer a una función en lugar de
/// al programa principal, y ahí se define qué recibe y qué devuelve.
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
  /// Tipos de retorno. El primero deja que se deduzca del nodo de retorno.
  static Map<String, String> get _returnTypes => {
        '': tr('Automático'),
        'void': tr('Nada (void)'),
        'int': tr('Entero (int)'),
        'float': tr('Decimal (float)'),
        'double': tr('Decimal largo (double)'),
        'char': tr('Carácter (char)'),
        'string': tr('Texto (string)'),
        'bool': tr('Lógico (bool)'),
      };

  late TerminalRole _role;
  final FlowLanguage _language = DiagramLanguageService().language;
  late final TextEditingController _functionController;
  late final List<ParameterDraft> _parameters;
  late String _returnType;

  @override
  void initState() {
    super.initState();
    final info = TerminalInfo.of(widget.node);
    final isNew = widget.node.text.trim().isEmpty;
    _role = isNew || info.role == TerminalRole.unknown
        ? widget.newTerminalRole
        : info.role;
    _functionController = TextEditingController(text: info.functionName);
    _parameters =
        FlowParameter.parseAll(info.parameters).map(ParameterDraft.of).toList();
    // "entero" se muestra como "int", que es su opción en la lista.
    _returnType = _returnTypes.keys.firstWhere(
      (name) => name.isNotEmpty && dataTypeFromName(name) == info.returnType,
      orElse: () => '',
    );
  }

  @override
  void dispose() {
    _functionController.dispose();
    for (final parameter in _parameters) {
      parameter.dispose();
    }
    super.dispose();
  }

  String get _function => _functionController.text.trim();

  String? get _functionError {
    if (_function.isEmpty) return null;
    if (_function.contains('(')) {
      return tr('Escribe solo el nombre; los parámetros van abajo');
    }
    return cNameError(_function);
  }

  /// El fin de una función solo lleva su nombre.
  bool get _definesFunction =>
      _function.isNotEmpty && _role == TerminalRole.start;

  bool get _isValid =>
      _functionError == null &&
      (!_definesFunction ||
          _parameters.every((parameter) =>
              FunctionParametersEditor.nameError(parameter, _parameters) ==
              null));

  String get _text {
    var function = _function;
    if (_definesFunction) {
      final named = _parameters.where((p) => !p.isEmpty).toList();
      // "float x, y" haría creer que "y" también es decimal, y es entero.
      final showTypes = named.any((p) => p.prefix.isNotEmpty);
      final parameters = [
        for (final parameter in named)
          showTypes && parameter.prefix.isEmpty
              ? 'int ${parameter.text}'
              : parameter.text,
      ].join(', ');
      if (parameters.isNotEmpty) function = '$function($parameters)';
      if (_returnType.isNotEmpty) function = '$_returnType $function';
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

  void _removeParameter(ParameterDraft parameter) {
    setState(() => _parameters.remove(parameter));
    // Su campo de texto sigue en pantalla hasta el siguiente cuadro.
    WidgetsBinding.instance.addPostFrameCallback((_) => parameter.dispose());
  }

  void _save() {
    widget.node.updateMetadata(TerminalInfo.roleKey, _role.name);
    Navigator.of(context).pop(NodeDialogResult.simple(_text));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final words = FlowKeywords.vocabularies[_language]!;
    final unit = _function.isEmpty ? tr('el programa') : tr('la función');

    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.flag, color: colors.primary),
          const SizedBox(width: 8),
          Expanded(child: Text(tr('Inicio / Fin'))),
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
                      description: tr('Aquí empieza {0}', [unit]),
                      icon: Icons.play_circle_outline,
                      selected: _role == TerminalRole.start,
                      onTap: () => setState(() => _role = TerminalRole.start),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OptionCard(
                      label: words.endLabel,
                      description: tr('Aquí termina {0}', [unit]),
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
                  title: Text(tr('Ajustes avanzados')),
                  tilePadding: EdgeInsets.zero,
                  childrenPadding: const EdgeInsets.only(top: 8, bottom: 8),
                  initiallyExpanded: _functionController.text.isNotEmpty,
                  children: [
                    TextField(
                      controller: _functionController,
                      decoration: InputDecoration(
                        labelText: tr('Función (opcional)'),
                        hintText: tr('Suma'),
                        helperText: tr('Vacío: programa principal (main)'),
                        errorText: _functionError,
                        errorMaxLines: 2,
                        border: const OutlineInputBorder(),
                      ),
                      autocorrect: false,
                      enableSuggestions: false,
                      onChanged: (_) => setState(() {}),
                    ),
                    if (_definesFunction) ...[
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: _returnType,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: tr('Devuelve'),
                          border: const OutlineInputBorder(),
                        ),
                        items: [
                          for (final type in _returnTypes.entries)
                            DropdownMenuItem(
                                value: type.key, child: Text(type.value)),
                        ],
                        onChanged: (type) =>
                            setState(() => _returnType = type ?? ''),
                      ),
                      const SizedBox(height: 16),
                      FunctionParametersEditor(
                        parameters: _parameters,
                        onAdd: () =>
                            setState(() => _parameters.add(ParameterDraft())),
                        onRemove: _removeParameter,
                        onChanged: () => setState(() {}),
                      ),
                    ],
                  ],
                ),
              ),
              if (_function.isNotEmpty && _isValid)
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
          child: Text(tr('Cancelar')),
        ),
        FilledButton(
          onPressed: _isValid ? _save : null,
          child: Text(tr('Guardar')),
        ),
      ],
    );
  }
}
