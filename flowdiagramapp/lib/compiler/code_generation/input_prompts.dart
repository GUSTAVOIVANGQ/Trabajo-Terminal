part of '../code_generator_advanced.dart';

/// Mensajes que piden cada dato antes de leerlo ("Ingrese x: ").
extension _CodeGenInputPrompts on AdvancedCodeGenerator {
  /// Verbos con los que un mensaje pide un dato, sin acentos.
  static final RegExp _askingWord = RegExp(
      r'^(ingres(a|e|ar)|introdu(ce|zca|cir)|escrib(a|e|ir)|digit(a|e|ar)|'
      r'tecle(a|e|ar)|captur(a|e|ar)|proporcion(a|e|ar)|indi(ca|que|car)|'
      r'eli(ge|ja|gir)|seleccion(a|e|ar)|dame|enter|type|choose|select)$');

  static final RegExp _literalText = RegExp(r'"((?:\\.|[^"\\])*)"');
  static final RegExp _changesValue = RegExp(r'\+\+|--|=|\(');

  /// Si el diagrama ya pide el dato justo antes de [node], por cualquiera de
  /// los caminos que llegan a él.
  bool _isAlreadyAsked(DiagramNode node) {
    final previous = _graph.previous(node);
    return previous.isNotEmpty && previous.every(_asksForData);
  }

  bool _asksForData(DiagramNode node) {
    if (node.type != NodeType.data && node.type != NodeType.process) {
      return false;
    }
    final statements = splitStatements(node.text);
    if (statements.isEmpty) return false;
    final last = statements.last;
    final isCall = last.startsWith('printf');
    if (!isCall &&
        (node.type != NodeType.data || dataActionOf(node) != DataVerb.write)) {
      return false;
    }

    final messages =
        _literalText.allMatches(last).map((m) => m.group(1)!).toList();
    if (messages.isEmpty) return false;
    if (messages.expand(FlowKeywords.wordsOf).any(_askingWord.hasMatch)) {
      return true;
    }
    // "Edad:" pide un dato, pero "Edad:", edad lo muestra.
    final showsValue = isCall
        ? splitTopLevel(last, ',').length > 1 || last.contains('%')
        : !last.trimRight().endsWith('"') && !last.trimRight().endsWith('")');
    final message = messages.last.replaceFirst(RegExp(r'(\\n|\s)+$'), '');
    return !showsValue && (message.endsWith(':') || message.endsWith('?'));
  }

  /// Sentencia que pide [variables]. En un arreglo muestra la posición que
  /// toca leer: "Ingrese datos[0]: ".
  String _promptCode(List<String> variables) {
    final arguments = <String>[];
    final names = [
      for (final variable in variables) _promptName(variable, arguments),
    ].join(', ');
    final suffix = arguments.isEmpty ? '' : ', ${arguments.join(', ')}';
    return 'printf("${tr('Ingrese {0}: ', [names])}"$suffix);';
  }

  String _promptName(String variable, List<String> arguments) {
    final name = variable.replaceFirst(RegExp(r'^[*&\s]+'), '');
    return name.splitMapJoin(
      RegExp(r'\[([^\[\]]+)\]'),
      onMatch: (match) {
        final index = match.group(1)!.trim();
        // Un índice como "i++" se evaluaría dos veces: se muestra tal cual.
        final canShowValue = int.tryParse(index) == null &&
            !_changesValue.hasMatch(index) &&
            _scope.types.typeOf(index) == DataType.integer;
        if (!canShowValue) return '[${_escapeFormat(index)}]';
        arguments.add(_toC(index));
        return '[%d]';
      },
      onNonMatch: _escapeFormat,
    );
  }

  String _escapeFormat(String text) =>
      text.replaceAll(r'\', r'\\').replaceAll('"', r'\"').replaceAll('%', '%%');
}
