import 'diagram_node.dart';
import 'flow_keywords.dart';
import 'terminal_info.dart';

/// Textos de un diagrama en el idioma elegido.
///
/// Solo cambian las palabras del diccionario ("Leer edad" → "Read edad"); las
/// variables y los mensajes son del usuario y se respetan. El diagrama guardado
/// no se modifica, así que cambiar de idioma siempre se puede deshacer.
class DiagramText {
  DiagramText._();

  /// Texto con el que se muestra un nodo.
  static String ofNode(DiagramNode node, FlowLanguage language) {
    switch (node.type) {
      case NodeType.terminal:
        return _terminal(node.text, language);
      case NodeType.data:
        return _data(node.text, language);
      default:
        return node.text;
    }
  }

  static final RegExp _firstWord = RegExp(r'^\s*(\p{L}+)', unicode: true);

  static String _terminal(String text, FlowLanguage language) {
    final match = _firstWord.firstMatch(text);
    if (match == null) return text;
    final words = FlowKeywords.vocabularies[language]!;
    final word = FlowKeywords.fold(match.group(1)!);
    if (words.start.contains(word) || words.end.contains(word)) return text;

    final String label;
    if (FlowKeywords.startWords.contains(word)) {
      label = words.startLabel;
    } else if (FlowKeywords.endWords.contains(word)) {
      label = words.endLabel;
    } else {
      return text;
    }
    // "Inicio del programa" → "Start", sin mezclar los dos idiomas.
    final rest = text.substring(match.end);
    final onlyMainWords = !TerminalInfo.parse(text).isFunction &&
        FlowKeywords.wordsOf(rest)
            .every(FlowKeywords.mainProgramWords.contains);
    return onlyMainWords ? label : '$label$rest';
  }

  static String _data(String text, FlowLanguage language) {
    final verb = FlowKeywords.dataVerb(text);
    if (verb == null) return text;
    final match = _firstWord.firstMatch(text)!;
    final word = FlowKeywords.fold(match.group(1)!);
    final words = FlowKeywords.vocabularies[language]!;
    final (known, label) = switch (verb) {
      DataVerb.read => (words.read, words.readLabel),
      DataVerb.write => (words.write, words.writeLabel),
      DataVerb.returns => (words.returns, words.returnLabel),
    };
    return known.contains(word) ? text : '$label${text.substring(match.end)}';
  }

  /// Texto con el que se muestra la etiqueta de una conexión.
  static String ofLabel(String label, FlowLanguage language) {
    final words = FlowKeywords.vocabularies[language]!;
    final word = FlowKeywords.fold(label.trim());
    if (words.yes.contains(word) || words.no.contains(word)) return label;

    // "Verdadero" pasa a "True", y "Sí" a "Yes".
    for (final other in FlowKeywords.vocabularies.values) {
      if (word == FlowKeywords.fold(other.trueLabel)) return words.trueLabel;
      if (word == FlowKeywords.fold(other.falseLabel)) return words.falseLabel;
    }
    if (FlowKeywords.yesWords.contains(word)) return words.yesLabel;
    if (FlowKeywords.noWords.contains(word)) return words.noLabel;
    return label;
  }
}
