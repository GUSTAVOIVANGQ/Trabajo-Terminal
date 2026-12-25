import '../models/flow_keywords.dart';
import '../services/diagram_language_service.dart';
import 'english_texts.dart';

/// Textos de la app en cada idioma, a partir del texto en español.
///
/// Un idioma nuevo solo necesita su diccionario aquí.
const Map<FlowLanguage, Map<String, String>> appTexts = {
  FlowLanguage.en: englishTexts,
};

/// Texto de la app en el idioma elegido en Ajustes.
///
/// [spanish] es el texto en español, con `{0}`, `{1}`… donde van los valores
/// de [args]. Un texto sin traducción se muestra en español.
String tr(String spanish, [List<Object?> args = const []]) {
  final text = appTexts[DiagramLanguageService().language]?[spanish] ?? spanish;
  if (args.isEmpty) return text;
  return text.replaceAllMapped(_placeholder, (match) {
    final index = int.parse(match[1]!);
    return index < args.length ? '${args[index]}' : match[0]!;
  });
}

final RegExp _placeholder = RegExp(r'\{(\d+)\}');
