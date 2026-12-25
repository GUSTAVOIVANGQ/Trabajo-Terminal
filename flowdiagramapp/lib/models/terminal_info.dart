import '../compiler/symbol_table.dart';
import 'diagram_node.dart';
import 'flow_keywords.dart';

/// Papel de un nodo terminal dentro del diagrama.
enum TerminalRole { start, end, unknown }

/// Interpretación de un nodo terminal: si es inicio o fin, y si pertenece al
/// programa principal o a una función ("Inicio Suma(x, y)").
class TerminalInfo {
  /// Clave de metadata donde el diálogo guarda el papel elegido.
  static const String roleKey = 'terminalRole';

  final TerminalRole role;

  /// Nombre de la función, o null si pertenece al programa principal.
  final String? functionName;

  /// Parámetros tal como se escribieron, sin paréntesis.
  final String parameters;

  /// Tipo de retorno tal como se escribió ("Inicio float Suma(x)"), o vacío
  /// si se deduce de lo que devuelve la función.
  final String returnTypeName;

  const TerminalInfo({
    required this.role,
    this.functionName,
    this.parameters = '',
    this.returnTypeName = '',
  });

  bool get isStart => role == TerminalRole.start;
  bool get isEnd => role == TerminalRole.end;
  DataType? get returnType => dataTypeFromName(returnTypeName);
  bool get isFunction => functionName != null;
  bool get isMainStart => isStart && !isFunction;
  bool get isMainEnd => isEnd && !isFunction;

  /// Interpreta un nodo. El papel elegido en el diálogo tiene prioridad; los
  /// diagramas anteriores no lo tienen y se interpretan por su texto.
  factory TerminalInfo.of(DiagramNode node) {
    if (node.type != NodeType.terminal) {
      return const TerminalInfo(role: TerminalRole.unknown);
    }
    final parsed = TerminalInfo.parse(node.text);
    final saved = node.metadata[roleKey];
    for (final role in [TerminalRole.start, TerminalRole.end]) {
      if (saved == role.name) {
        return TerminalInfo(
          role: role,
          functionName: parsed.functionName,
          parameters: parsed.parameters,
          returnTypeName: parsed.returnTypeName,
        );
      }
    }
    return parsed;
  }

  static final RegExp _firstWord = RegExp(
      r'^\s*(\p{L}+)(?![\p{L}\p{N}_])\s*(.*)$',
      unicode: true,
      dotAll: true);

  static final RegExp _function =
      RegExp(r'^(?:([A-Za-z]+)\s+)?([A-Za-z_]\w*)\s*(\(([^)]*)\))?\s*$');

  /// Interpreta el texto de un nodo terminal.
  factory TerminalInfo.parse(String text) {
    // Un terminal vacío siempre se ha considerado el inicio.
    if (text.trim().isEmpty)
      return const TerminalInfo(role: TerminalRole.start);

    final first = _firstWord.firstMatch(text);
    if (first != null) {
      final word = FlowKeywords.fold(first.group(1)!);
      final role = _roleOf(word);
      if (role != TerminalRole.unknown) {
        final function = _function.firstMatch(first.group(2)!);
        final typeName = function?.group(1) ?? '';
        final name = function?.group(2);
        final hasParentheses = function?.group(3) != null;
        // Sin paréntesis solo es función si empieza con mayúscula, para no
        // confundir "Inicio suma" con una función llamada "suma".
        final isFunction = name != null &&
            !FlowKeywords.mainProgramWords.contains(FlowKeywords.fold(name)) &&
            (typeName.isEmpty
                ? hasParentheses || RegExp(r'^[A-Z]').hasMatch(name)
                : hasParentheses && dataTypeFromName(typeName) != null);
        return TerminalInfo(
          role: role,
          functionName: isFunction ? name : null,
          parameters: isFunction ? (function!.group(4) ?? '').trim() : '',
          returnTypeName: isFunction ? typeName : '',
        );
      }
    }

    // La palabra clave puede no ser la primera ("Nodo de inicio").
    for (final word in FlowKeywords.wordsOf(text)) {
      final role = _roleOf(word);
      if (role != TerminalRole.unknown) {
        return TerminalInfo(role: role);
      }
    }

    // Compatibilidad: antes bastaba con que el texto contuviera la palabra.
    final folded = FlowKeywords.fold(text);
    if (folded.contains('inicio') || folded.contains('start')) {
      return const TerminalInfo(role: TerminalRole.start);
    }
    if (folded.contains('fin') || folded.contains('end')) {
      return const TerminalInfo(role: TerminalRole.end);
    }
    return const TerminalInfo(role: TerminalRole.unknown);
  }

  static TerminalRole _roleOf(String word) {
    if (FlowKeywords.startWords.contains(word)) return TerminalRole.start;
    if (FlowKeywords.endWords.contains(word)) return TerminalRole.end;
    return TerminalRole.unknown;
  }

  /// Texto con el que se escribe un nodo terminal. [function] es la firma
  /// opcional de la función, por ejemplo "float Suma(int x)".
  static String textFor(
    TerminalRole role, {
    String function = '',
    FlowLanguage language = FlowKeywords.defaultLanguage,
  }) {
    final words = FlowKeywords.vocabularies[language]!;
    final label = role == TerminalRole.end ? words.endLabel : words.startLabel;
    final signature = function.trim();
    return signature.isEmpty ? label : '$label $signature';
  }
}
