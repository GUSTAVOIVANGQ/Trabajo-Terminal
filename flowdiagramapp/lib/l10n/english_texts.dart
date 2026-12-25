import 'english/compiler_english.dart';
import 'english/editor_english.dart';
import 'english/screens_english.dart';
import 'english/services_english.dart';
import 'english/tutorials_english.dart';

/// Textos de la app en inglés, por el texto en español.
const Map<String, String> englishTexts = {
  ...screensEnglish,
  ...editorEnglish,
  ...tutorialsEnglish,
  ...servicesEnglish,
  ...compilerEnglish,
};
