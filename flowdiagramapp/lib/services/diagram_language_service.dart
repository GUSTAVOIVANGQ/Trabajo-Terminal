import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/flow_keywords.dart';

/// Idioma en el que se muestran y se escriben las palabras de los diagramas.
///
/// No afecta al compilador, que entiende todos los idiomas a la vez.
class DiagramLanguageService extends ChangeNotifier {
  static final DiagramLanguageService _instance =
      DiagramLanguageService._internal();
  factory DiagramLanguageService() => _instance;
  DiagramLanguageService._internal();

  static const String _key = 'diagram_language';

  FlowLanguage _language = FlowKeywords.defaultLanguage;

  FlowLanguage get language => _language;
  FlowVocabulary get words => FlowKeywords.vocabularies[_language]!;

  /// Lee el idioma guardado; sin uno válido queda el predeterminado.
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _language = FlowLanguage.values.asNameMap()[prefs.getString(_key)] ??
        FlowKeywords.defaultLanguage;
    notifyListeners();
  }

  Future<void> setLanguage(FlowLanguage language) async {
    if (language == _language) return;
    _language = language;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, language.name);
  }
}
