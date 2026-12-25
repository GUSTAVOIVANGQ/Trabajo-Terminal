import 'package:flutter/material.dart';
import '../compiler/program_flow.dart';
import '../compiler/symbol_table.dart';
import '../models/flow_keywords.dart';
import '../l10n/app_text.dart';

/// Palabras que el C generado ya usa para otra cosa.
const Set<String> _reservedNames = {
  'auto', 'break', 'case', 'char', 'const', 'continue', 'default', 'do', //
  'double', 'else', 'enum', 'extern', 'float', 'for', 'goto', 'if', 'int',
  'long', 'register', 'return', 'short', 'signed', 'sizeof', 'static',
  'struct', 'switch', 'typedef', 'union', 'unsigned', 'void', 'volatile',
  'while', 'bool', 'true', 'false', 'printf', 'scanf',
};

/// Explica por qué [name] no sirve como nombre en C, o null si es válido.
String? cNameError(String name) {
  if (!RegExp(r'^[A-Za-z_]\w*$').hasMatch(name)) {
    return tr('Usa solo letras sin acento, números y _');
  }
  if (_reservedNames.contains(name) ||
      FlowKeywords.mainProgramWords.contains(FlowKeywords.fold(name))) {
    return tr('Usa otro nombre: "{0}" está reservado', [name]);
  }
  return null;
}

/// Parámetro que se está escribiendo en el diálogo.
class ParameterDraft {
  final TextEditingController name;

  /// Lo que va antes y después del nombre: "int *" y "[]".
  String prefix;
  String suffix;

  ParameterDraft({String name = '', this.prefix = 'int', this.suffix = ''})
      : name = TextEditingController(text: name);

  ParameterDraft.of(FlowParameter parameter)
      : this(
          name: parameter.name,
          prefix: parameter.prefix,
          suffix: parameter.suffix,
        );

  bool get isEmpty => name.text.trim().isEmpty;

  /// Parámetro como se escribe en el nodo, por ejemplo "int *x".
  String get text {
    final separator = prefix.isEmpty || prefix.endsWith('*') ? '' : ' ';
    return '$prefix$separator${name.text.trim()}$suffix';
  }

  void dispose() => name.dispose();
}

typedef _ParameterType = ({String label, String prefix, String suffix});

/// Lista editable de los parámetros de una función.
///
/// Los que se quedan sin nombre se ignoran al guardar.
class FunctionParametersEditor extends StatelessWidget {
  final List<ParameterDraft> parameters;
  final VoidCallback onAdd;
  final ValueChanged<ParameterDraft> onRemove;
  final VoidCallback onChanged;

  const FunctionParametersEditor({
    super.key,
    required this.parameters,
    required this.onAdd,
    required this.onRemove,
    required this.onChanged,
  });

  static List<_ParameterType> get _types => [
        (label: tr('Entero (int)'), prefix: 'int', suffix: ''),
        (label: tr('Decimal (float)'), prefix: 'float', suffix: ''),
        (label: tr('Decimal largo (double)'), prefix: 'double', suffix: ''),
        (label: tr('Carácter (char)'), prefix: 'char', suffix: ''),
        (label: tr('Texto (string)'), prefix: 'string', suffix: ''),
        (label: tr('Lógico (bool)'), prefix: 'bool', suffix: ''),
        (label: tr('Arreglo de enteros'), prefix: 'int', suffix: '[]'),
        (label: tr('Arreglo de decimales'), prefix: 'float', suffix: '[]'),
        (label: tr('Puntero a entero'), prefix: 'int *', suffix: ''),
        (label: tr('Puntero a decimal'), prefix: 'float *', suffix: ''),
      ];

  /// Clave que comparten las formas de escribir un tipo: "", "int" y "entero".
  static String _typeKey(String prefix, String suffix) {
    final name = prefix.replaceAll('*', ' ').trim();
    final type = name.isEmpty ? DataType.integer : dataTypeFromName(name);
    final stars = '*' * '*'.allMatches(prefix).length;
    return '${type?.name ?? name}$stars${suffix.replaceAll(' ', '')}';
  }

  /// Error de un nombre, o null. Un nombre vacío no es un error.
  static String? nameError(
      ParameterDraft parameter, List<ParameterDraft> parameters) {
    if (parameter.isEmpty) return null;
    final name = parameter.name.text.trim();
    final repeated =
        parameters.where((other) => other.name.text.trim() == name).length > 1;
    return repeated ? tr('Este nombre está repetido') : cNameError(name);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Ocupa todo el ancho para que la lista quede a la izquierda.
        SizedBox(
          width: double.infinity,
          child: Text(tr('Parámetros'),
              style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
        if (parameters.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(tr('La función no recibe datos'),
                style: const TextStyle(fontSize: 12)),
          ),
        for (final parameter in parameters) _buildParameter(context, parameter),
        TextButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.add),
          label: Text(tr('Agregar parámetro')),
        ),
      ],
    );
  }

  Widget _buildParameter(BuildContext context, ParameterDraft parameter) {
    final current = _typeKey(parameter.prefix, parameter.suffix);
    final types = [
      ..._types,
      // Un tipo escrito a mano que no está en la lista se conserva.
      if (_types.every((t) => _typeKey(t.prefix, t.suffix) != current))
        (
          label: '${parameter.prefix} ${parameter.suffix}'.trim(),
          prefix: parameter.prefix,
          suffix: parameter.suffix,
        ),
    ];

    return Padding(
      key: ObjectKey(parameter),
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              children: [
                TextField(
                  controller: parameter.name,
                  decoration: InputDecoration(
                    labelText: tr('Nombre'),
                    errorText: nameError(parameter, parameters),
                    errorMaxLines: 2,
                    isDense: true,
                    border: const OutlineInputBorder(),
                  ),
                  autocorrect: false,
                  enableSuggestions: false,
                  onChanged: (_) => onChanged(),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: current,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: tr('Tipo'),
                    isDense: true,
                    border: const OutlineInputBorder(),
                  ),
                  items: [
                    for (final type in types)
                      DropdownMenuItem(
                        value: _typeKey(type.prefix, type.suffix),
                        child:
                            Text(type.label, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (key) {
                    if (key == null || key == current) return;
                    final type = types
                        .firstWhere((t) => _typeKey(t.prefix, t.suffix) == key);
                    parameter.prefix = type.prefix;
                    parameter.suffix = type.suffix;
                    onChanged();
                  },
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: tr('Quitar parámetro'),
            onPressed: () => onRemove(parameter),
          ),
        ],
      ),
    );
  }
}
