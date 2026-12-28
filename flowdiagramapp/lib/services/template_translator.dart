import '../compiler/source_text.dart';
import '../models/diagram_node.dart';
import '../models/diagram_text.dart';
import '../models/flow_keywords.dart';
import '../models/saved_diagram.dart';
import 'diagram_layout.dart';

part 'templates/english_templates.dart';

/// Traducciones de lo que las plantillas llevan escrito en español.
class _TemplateTranslation {
  /// Nombres, descripciones, comentarios y mensajes, completos.
  final Map<String, String> texts;

  /// Variables y funciones.
  final Map<String, String> words;

  const _TemplateTranslation({required this.texts, required this.words});
}

/// Muestra las plantillas en el idioma elegido para los diagramas.
///
/// Las plantillas se definen y se guardan en español; aquí se crea una copia
/// traducida sin tocar la original. Lo que no está en el diccionario se deja
/// como está.
///
/// Para agregar un idioma basta con añadir su diccionario a [_translations].
class TemplateTranslator {
  TemplateTranslator._();

  static const Map<FlowLanguage, _TemplateTranslation> _translations = {
    FlowLanguage.en: _englishTemplates,
  };

  /// La plantilla acomodada, con espacio para sus textos en cada idioma.
  static SavedDiagram tidy(SavedDiagram template) {
    final versions = [
      for (final language in FlowLanguage.values)
        {
          for (final node in translate(template, language).nodes)
            node.id: DiagramText.ofNode(node, language),
        },
    ];
    return DiagramLayout.tidy(template,
        textsOf: (node) => [for (final texts in versions) texts[node.id]!]);
  }

  static SavedDiagram translate(SavedDiagram template, FlowLanguage language) {
    final translation = _translations[language];
    if (translation == null) return template;

    final words = _safeWords(template, translation.words);
    String fullText(String text) => translation.texts[text] ?? text;

    final nodes = {
      for (final node in template.nodes)
        node.id: node.copyWith(
          text: node.type == NodeType.comment
              ? fullText(node.text)
              : _code(
                  DiagramText.ofNode(node, language), translation.texts, words),
          metadata: {
            for (final entry in node.metadata.entries)
              entry.key: _metadata(entry.value, words),
          },
        ),
    };
    return template.copyWith(
      name: fullText(template.name),
      description: fullText(template.description),
      nodes: nodes.values.toList(),
      connections: [
        for (final connection in template.connections)
          connection.between(
              nodes[connection.source.id]!, nodes[connection.target.id]!)
            ..label = DiagramText.ofLabel(connection.label, language),
      ],
    );
  }

  static final RegExp _identifier = RegExp(r'[A-Za-z_]\w*');
  static final RegExp _quoted = RegExp(r'"([^"]*)"');

  /// Palabras que se pueden cambiar sin que dos variables queden con el mismo
  /// nombre, por si la plantilla guardada ya usa alguno de los nuevos.
  static Map<String, String> _safeWords(
      SavedDiagram template, Map<String, String> words) {
    final used = {
      for (final node in template.nodes)
        for (final match in _identifier.allMatches(node.text)) match.group(0)!,
    };
    return {
      for (final entry in words.entries)
        if (!used.contains(entry.value)) entry.key: entry.value,
    };
  }

  static String _code(
          String text, Map<String, String> texts, Map<String, String> words) =>
      mapOutsideQuotes(
        text,
        (code) => _translateWords(code, words),
      ).replaceAllMapped(
        _quoted,
        (match) => '"${texts[match.group(1)!] ?? match.group(1)!}"',
      );

  static String _translateWords(String code, Map<String, String> words) =>
      code.replaceAllMapped(
          _identifier, (match) => words[match.group(0)!] ?? match.group(0)!);

  /// Los metadatos repiten los nombres de las variables del nodo.
  static dynamic _metadata(dynamic value, Map<String, String> words) {
    if (value is String) return _translateWords(value, words);
    if (value is List) {
      return [for (final item in value) _metadata(item, words)];
    }
    return value;
  }
}
