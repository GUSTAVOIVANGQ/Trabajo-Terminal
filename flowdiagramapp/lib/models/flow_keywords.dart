/// Diccionario central de las palabras que FlowCode reconoce en los diagramas.
///
/// Es el único lugar donde se definen: el compilador, la validación y los
/// diálogos lo consultan. Todas las palabras de todos los idiomas se reconocen
/// siempre; el idioma solo decide con cuál se escribe el texto de un nodo.
///
/// Para agregar un idioma basta con añadirlo a [FlowLanguage] y a
/// [FlowKeywords.vocabularies]. Las palabras de los conjuntos se escriben en
/// minúsculas y sin acentos (ver [FlowKeywords.fold]).
enum FlowLanguage { es, en }

/// Vocabulario de un idioma.
class FlowVocabulary {
  /// Nombre del idioma, escrito en ese idioma.
  final String name;

  /// Textos con los que se escriben los nodos y las conexiones.
  final String startLabel;
  final String endLabel;
  final String readLabel;
  final String writeLabel;
  final String returnLabel;
  final String yesLabel;
  final String noLabel;
  final String trueLabel;
  final String falseLabel;

  /// Palabras que se reconocen al leer un diagrama.
  final Set<String> start;
  final Set<String> end;

  /// Palabras que, después de "Inicio" o "Fin", indican el programa principal
  /// y no el nombre de una función ("Inicio del programa").
  final Set<String> mainProgram;
  final Set<String> read;
  final Set<String> write;
  final Set<String> returns;
  final Set<String> yes;
  final Set<String> no;
  final Set<String> forLoop;
  final Set<String> whileLoop;

  const FlowVocabulary({
    required this.name,
    required this.startLabel,
    required this.endLabel,
    required this.readLabel,
    required this.writeLabel,
    required this.returnLabel,
    required this.yesLabel,
    required this.noLabel,
    required this.trueLabel,
    required this.falseLabel,
    required this.start,
    required this.end,
    required this.mainProgram,
    required this.read,
    required this.write,
    required this.returns,
    required this.yes,
    required this.no,
    required this.forLoop,
    required this.whileLoop,
  });
}

/// Acción que indica el verbo inicial de un nodo de datos.
enum DataVerb { read, write, returns }

class FlowKeywords {
  FlowKeywords._();

  static const FlowLanguage defaultLanguage = FlowLanguage.es;

  static const Map<FlowLanguage, FlowVocabulary> vocabularies = {
    FlowLanguage.es: FlowVocabulary(
      name: 'Español',
      startLabel: 'Inicio',
      endLabel: 'Fin',
      readLabel: 'Leer',
      writeLabel: 'Mostrar',
      returnLabel: 'Retornar',
      yesLabel: 'Sí',
      noLabel: 'No',
      trueLabel: 'Verdadero',
      falseLabel: 'Falso',
      start: {'inicio', 'iniciar', 'inicia', 'comenzar', 'comienzo', 'empezar'},
      end: {'fin', 'final', 'finalizar', 'finaliza', 'terminar', 'termina'},
      mainProgram: {'de', 'del', 'el', 'la', 'programa', 'principal', 'main'},
      read: {'leer', 'ingresar', 'introducir', 'entrada'},
      write: {'mostrar', 'escribir', 'imprimir', 'salida'},
      // "return" es la palabra de C y también se usa en español.
      returns: {'retornar', 'regresar', 'devolver', 'return'},
      yes: {'si', 'verdadero', 'cierto'},
      no: {'no', 'falso'},
      forLoop: {'para'},
      whileLoop: {'mientras'},
    ),
    FlowLanguage.en: FlowVocabulary(
      name: 'English',
      startLabel: 'Start',
      endLabel: 'End',
      readLabel: 'Read',
      writeLabel: 'Print',
      returnLabel: 'Return',
      yesLabel: 'Yes',
      noLabel: 'No',
      trueLabel: 'True',
      falseLabel: 'False',
      start: {'start', 'begin'},
      end: {'end', 'stop', 'finish'},
      mainProgram: {'of', 'the', 'program', 'main'},
      read: {'read', 'input', 'enter', 'get'},
      write: {'print', 'show', 'display', 'write', 'output'},
      returns: {'return'},
      yes: {'yes', 'true'},
      no: {'no', 'false'},
      forLoop: {'for'},
      whileLoop: {'while'},
    ),
  };

  static Set<String> _all(Set<String> Function(FlowVocabulary) words) =>
      {for (final v in vocabularies.values) ...words(v)};

  static final Set<String> startWords = _all((v) => v.start);
  static final Set<String> endWords = _all((v) => v.end);
  static final Set<String> mainProgramWords = _all((v) => v.mainProgram);
  static final Set<String> readWords = _all((v) => v.read);
  static final Set<String> writeWords = _all((v) => v.write);
  static final Set<String> returnWords = _all((v) => v.returns);
  static final Set<String> yesWords = _all((v) => v.yes);
  static final Set<String> noWords = _all((v) => v.no);
  static final Set<String> forWords = _all((v) => v.forLoop);
  static final Set<String> whileWords = _all((v) => v.whileLoop);

  static const Map<String, String> _accents = {
    'á': 'a', 'à': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', //
    'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e',
    'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i',
    'ó': 'o', 'ò': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o',
    'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u',
    'ñ': 'n', 'ç': 'c',
  };

  /// Minúsculas y sin acentos, para comparar palabras ("Sí" → "si").
  static String fold(String text) => text
      .toLowerCase()
      .split('')
      .map((character) => _accents[character] ?? character)
      .join();

  static final RegExp _word = RegExp(r'[\p{L}_][\p{L}\p{N}_]*', unicode: true);

  /// Palabras del texto, normalizadas con [fold].
  static List<String> wordsOf(String text) =>
      _word.allMatches(text).map((m) => fold(m.group(0)!)).toList();

  static final RegExp _leadingVerb =
      RegExp(r'^\s*(\p{L}+)(?![\p{L}\p{N}_])\s*:?\s*', unicode: true);

  /// Lo que no puede seguir a un verbo: si aparece, la palabra es una variable
  /// que se llama igual ("input = 5", "output, x").
  static final RegExp _notAfterVerb = RegExp(r'^(=|,|\[|\+\+|--|[-+*/%]=)');

  static RegExpMatch? _matchVerb(String text) {
    final match = _leadingVerb.firstMatch(text);
    if (match == null) return null;
    final rest = text.substring(match.end);
    if (_notAfterVerb.hasMatch(rest)) return null;
    // Sin nada después, solo es un verbo si es "return".
    if (rest.trim().isEmpty && !returnWords.contains(fold(match.group(1)!))) {
      return null;
    }
    return match;
  }

  /// Verbo con el que empieza un nodo de datos ("Leer x", "Print x"), o null.
  static DataVerb? dataVerb(String text) {
    final match = _matchVerb(text);
    if (match == null) return null;
    final word = fold(match.group(1)!);
    if (readWords.contains(word)) return DataVerb.read;
    if (writeWords.contains(word)) return DataVerb.write;
    if (returnWords.contains(word)) return DataVerb.returns;
    return null;
  }

  /// Texto de un nodo de datos sin el verbo inicial.
  static String withoutDataVerb(String text) {
    if (dataVerb(text) == null) return text.trim();
    return text.substring(_matchVerb(text)!.end).trim();
  }

  static bool _firstWordIn(String label, Set<String> words) {
    final found = wordsOf(label);
    return found.isNotEmpty && words.contains(found.first);
  }

  /// Etiqueta de la rama verdadera de una decisión.
  static bool isYesLabel(String label) => _firstWordIn(label, yesWords);

  /// Etiqueta de la rama falsa de una decisión.
  static bool isNoLabel(String label) => _firstWordIn(label, noWords);
}
