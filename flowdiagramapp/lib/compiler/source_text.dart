/// Utilidades para dividir el texto de los nodos sin romper cadenas,
/// paréntesis, corchetes ni llaves.

/// Recorre [text] e informa de cada carácter que está fuera de comillas y de
/// cualquier agrupación.
void _scanTopLevel(String text, void Function(int index, String char) onChar) {
  var depth = 0;
  String? quote;
  for (var i = 0; i < text.length; i++) {
    final char = text[i];
    if (quote != null) {
      if (char == r'\') {
        i++;
      } else if (char == quote) {
        quote = null;
      }
      continue;
    }
    if (char == '"' || char == "'") {
      quote = char;
    } else if ('([{'.contains(char)) {
      depth++;
    } else if (')]}'.contains(char)) {
      depth--;
    } else if (depth == 0) {
      onChar(i, char);
    }
  }
}

/// Divide por [separator] solo en el nivel superior. Omite partes vacías.
List<String> splitTopLevel(String text, String separator) {
  final parts = <String>[];
  var start = 0;
  _scanTopLevel(text, (index, char) {
    if (char == separator) {
      parts.add(text.substring(start, index));
      start = index + 1;
    }
  });
  parts.add(text.substring(start));
  return parts.map((p) => p.trim()).where((p) => p.isNotEmpty).toList();
}

final RegExp _quoted = RegExp('"(?:\\\\.|[^"\\\\])*"|\'(?:\\\\.|[^\'\\\\])*\'');

/// [code] con los textos entre comillas en blanco, sin cambiar su longitud.
String blankTexts(String code) =>
    code.replaceAllMapped(_quoted, (match) => ' ' * match.group(0)!.length);

/// Posición donde se cierra el paréntesis, corchete o llave que se abre en
/// [open], o -1 si no se cierra.
int closingIndex(String text, int open) {
  final code = blankTexts(text);
  var depth = 0;
  for (var i = open; i < code.length; i++) {
    if ('([{'.contains(code[i])) depth++;
    if (')]}'.contains(code[i]) && --depth == 0) return i;
  }
  return -1;
}

/// Lo que hay en los corchetes con que empieza [text]: "n" y "v[0]" en
/// "[n][v[0]] = x".
List<String> bracketTexts(String text) {
  final texts = <String>[];
  var start = 0;
  while (true) {
    while (start < text.length && text[start].trim().isEmpty) {
      start++;
    }
    final close = start < text.length && text[start] == '['
        ? closingIndex(text, start)
        : -1;
    if (close < 0) return texts;
    texts.add(text.substring(start + 1, close).trim());
    start = close + 1;
  }
}

bool _isBalanced(String text) {
  var depth = 0;
  String? quote;
  for (var i = 0; i < text.length; i++) {
    final char = text[i];
    if (quote != null) {
      if (char == r'\') {
        i++;
      } else if (char == quote) {
        quote = null;
      }
    } else if (char == '"' || char == "'") {
      quote = char;
    } else if ('([{'.contains(char)) {
      depth++;
    } else if (')]}'.contains(char)) {
      depth--;
    }
  }
  return depth <= 0 && quote == null;
}

final RegExp _endsOpen = RegExp(r'(,|=|&&|\|\||[<>*/%]|(?<!\+)\+|(?<!-)-)$');
final RegExp _startsAsContinuation =
    RegExp(r'^(,|=|&&|\|\||[<>/%)\]}]|\+(?!\+)|-(?!-))');

/// Sentencias de un nodo de proceso, una por elemento y sin ";" final.
///
/// Un salto de línea puede separar dos sentencias o ser solo un ajuste visual
/// ("int a,\nb"); se considera ajuste cuando la línea queda incompleta.
List<String> splitStatements(String text) {
  final lines = text
      .split(RegExp(r'\r\n|\r|\n'))
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty);

  final joined = <String>[];
  for (final line in lines) {
    final previous = joined.isEmpty ? null : joined.last;
    final continues = previous != null &&
        !previous.startsWith('//') &&
        !line.startsWith('//') &&
        (!_isBalanced(previous) ||
            _endsOpen.hasMatch(previous) ||
            _startsAsContinuation.hasMatch(line));
    if (continues) {
      joined[joined.length - 1] = '$previous $line';
    } else {
      joined.add(line);
    }
  }

  return [
    for (final line in joined)
      if (line.startsWith('//') || line.startsWith('/*'))
        line
      else
        ...splitTopLevel(line, ';'),
  ];
}

/// Condición de un nodo de decisión sin los signos de interrogación, que los
/// diagramas de versiones anteriores tienen: "¿edad > 18?" es "edad > 18".
///
/// Los signos entre comillas son parte de la condición: `letra == '?'`.
String conditionText(String text) =>
    mapOutsideQuotes(text, (part) => part.replaceAll(RegExp('[¿?]'), ''))
        .trim();

/// Aplica [transform] a los tramos de [text] que están fuera de comillas.
String mapOutsideQuotes(String text, String Function(String) transform) {
  return text.splitMapJoin(_quoted, onNonMatch: transform);
}
