part of '../code_generator.dart';

// Generador heredado: formato de sentencias C (procesos, condiciones,
// entrada/salida) y utilidades de nombres y tipos.

// Formatea una declaración de proceso para C
String _formatCProcessStatement(String text) {
  String trimmedText = text.trim();

  // Si el texto termina con punto y coma, removerlo para evitar duplicación
  if (trimmedText.endsWith(';')) {
    trimmedText = trimmedText.substring(0, trimmedText.length - 1);
  }

  // Si es una declaración struct, formatearla correctamente
  if (trimmedText.startsWith('struct ')) {
    // Si contiene llaves, es una definición completa de struct
    if (trimmedText.contains('{') && trimmedText.contains('}')) {
      return trimmedText;
    }
    // Si no tiene llaves, puede ser una declaración de variable tipo struct
    return trimmedText;
  }

  // Si es una declaración de puntero (contiene * después de un tipo)
  if (_isPointerDeclaration(trimmedText)) {
    return trimmedText;
  }

  // Si es una declaración de tipo (int, float, char, double, bool)
  if (_isTypeDeclaration(trimmedText)) {
    return trimmedText;
  }

  // Si ya contiene una asignación, usarla directamente
  if (trimmedText.contains('=') && !trimmedText.contains('==')) {
    return trimmedText;
  }

  // Intentar convertir la descripción del proceso a código C
  return trimmedText;
}

// Verifica si el texto es una declaración de tipo de dato
bool _isTypeDeclaration(String text) {
  final types = [
    'int',
    'float',
    'double',
    'char',
    'bool',
    'void',
    'long',
    'short',
    'unsigned',
    'signed',
    'const'
  ];
  final lowerText = text.toLowerCase().trim();
  for (var type in types) {
    if (lowerText.startsWith('$type ') ||
        lowerText.startsWith('const $type ')) {
      return true;
    }
  }
  return false;
}

// Verifica si el texto es una declaración de puntero
bool _isPointerDeclaration(String text) {
  // Patrón: tipo *nombre o tipo* nombre
  final pointerPattern = RegExp(
      r'^(const\s+)?(int|float|double|char|void|long|short|unsigned|signed)\s*\*');
  return pointerPattern.hasMatch(text.toLowerCase().trim());
}

// Formatea una condición para C
String _formatCCondition(String text) {
  // Remover símbolos de interrogación y espacios extra
  String cleanText = text.replaceAll('¿', '').replaceAll('?', '').trim();

  // Si ya contiene operadores de comparación, usarla directamente
  if (cleanText.contains('==') ||
      cleanText.contains('>') ||
      cleanText.contains('<') ||
      cleanText.contains('>=') ||
      cleanText.contains('<=') ||
      cleanText.contains('!=')) {
    return cleanText;
  }

  // Intentar inferir la condición
  if (cleanText.contains(' mayor que ')) {
    return cleanText.replaceAll(' mayor que ', ' > ');
  } else if (cleanText.contains(' menor que ')) {
    return cleanText.replaceAll(' menor que ', ' < ');
  } else if (cleanText.contains(' igual a ')) {
    return cleanText.replaceAll(' igual a ', ' == ');
  }

  // Si no se puede inferir, usar el texto como está
  return cleanText;
}

// Formatea una declaración de entrada para C
String _formatCInputStatement(String text, [String? explicitDataType]) {
  String trimmedText = text.trim();

  // Si ya es una sentencia scanf completa, devolverla tal cual
  if (trimmedText.startsWith('scanf(') && trimmedText.contains(')')) {
    // Remover el punto y coma final si existe para evitar duplicación
    if (trimmedText.endsWith(';')) {
      return trimmedText.substring(0, trimmedText.length - 1);
    }
    return trimmedText;
  }

  // Extraer el nombre de la variable del texto
  String varName = _extractVariableNameFromInput(trimmedText);
  String dataType = explicitDataType ?? _detectDataType(trimmedText);

  // Si el texto contiene una asignación o especificación de variable
  if (text.contains('=')) {
    varName = text.split('=')[0].trim();
    // Limpiar el nombre de la variable de palabras clave
    varName = _cleanVariableName(varName);
  }

  // Generar código según el tipo de dato
  switch (dataType) {
    case 'float':
      return "printf(\"Ingrese $varName: \"); scanf(\"%f\", &$varName)";
    case 'char':
      return "printf(\"Ingrese $varName: \"); scanf(\" %c\", &$varName)";
    case 'string':
      return "printf(\"Ingrese $varName: \"); scanf(\"%s\", $varName)";
    case 'int':
    default:
      return "printf(\"Ingrese $varName: \"); scanf(\"%d\", &$varName)";
  }
}

// Extrae el nombre de la variable de un texto de entrada
String _extractVariableNameFromInput(String text) {
  // Patrones comunes: "Leer variable", "Ingresar variable", "Input variable"
  final patterns = [
    RegExp(r'leer\s+([a-zA-Z_][a-zA-Z0-9_]*)', caseSensitive: false),
    RegExp(r'ingresar\s+([a-zA-Z_][a-zA-Z0-9_]*)', caseSensitive: false),
    RegExp(r'input\s+([a-zA-Z_][a-zA-Z0-9_]*)', caseSensitive: false),
    RegExp(r'scanf.*&([a-zA-Z_][a-zA-Z0-9_]*)', caseSensitive: false),
  ];

  for (final pattern in patterns) {
    final match = pattern.firstMatch(text);
    if (match != null && match.group(1) != null) {
      return match.group(1)!;
    }
  }

  // Si no se encuentra patrón, intentar extraer la última palabra que parezca variable
  final words = text.split(RegExp(r'[\s,]+'));
  for (int i = words.length - 1; i >= 0; i--) {
    final word = words[i].trim();
    if (RegExp(r'^[a-zA-Z_][a-zA-Z0-9_]*$').hasMatch(word) &&
        !_isKeyword(word.toLowerCase())) {
      return word;
    }
  }

  return 'var';
}

// Detecta el tipo de dato del texto de entrada
String _detectDataType(String text) {
  final lowerText = text.toLowerCase();
  if (lowerText.contains('flotante') ||
      lowerText.contains('float') ||
      lowerText.contains('decimal') ||
      lowerText.contains('real')) {
    return 'float';
  } else if (lowerText.contains('caracter') ||
      lowerText.contains('char') ||
      lowerText.contains('carácter')) {
    return 'char';
  } else if (lowerText.contains('cadena') ||
      lowerText.contains('string') ||
      lowerText.contains('texto')) {
    return 'string';
  }
  return 'int';
}

// Verifica si una palabra es una palabra clave a ignorar
bool _isKeyword(String word) {
  const keywords = [
    'leer',
    'ingresar',
    'input',
    'entrada',
    'escribir',
    'mostrar',
    'imprimir',
    'print',
    'output',
    'salida',
    'el',
    'la',
    'los',
    'las',
    'un',
    'una',
    'de',
    'del',
    'al',
    'y',
    'o',
    'a'
  ];
  return keywords.contains(word);
}

// Limpia el nombre de una variable de palabras clave
String _cleanVariableName(String name) {
  final words = name.split(RegExp(r'\s+'));
  for (int i = words.length - 1; i >= 0; i--) {
    final word = words[i].trim();
    if (RegExp(r'^[a-zA-Z_][a-zA-Z0-9_]*$').hasMatch(word) &&
        !_isKeyword(word.toLowerCase())) {
      return word;
    }
  }
  return name.replaceAll(' ', '_');
}

// Formatea una declaración de salida para C
String _formatCOutputStatement(String text) {
  String trimmedText = text.trim();

  // Si ya es una sentencia printf completa, devolverla tal cual
  if (trimmedText.startsWith('printf(') && trimmedText.contains(')')) {
    // Remover el punto y coma final si existe para evitar duplicación
    if (trimmedText.endsWith(';')) {
      return trimmedText.substring(0, trimmedText.length - 1);
    }
    return trimmedText;
  }

  // Detectar si el texto contiene una cadena literal entre comillas
  final stringMatch = RegExp(r'"([^"]*)"').firstMatch(trimmedText);
  if (stringMatch != null) {
    final stringContent = stringMatch.group(1)!;
    // Verificar si hay variables adicionales después de la cadena
    final afterString = trimmedText.substring(stringMatch.end).trim();
    if (afterString.isNotEmpty) {
      // Hay variables para mostrar junto con el texto
      final vars = afterString
          .split(RegExp(r'[,\s]+'))
          .where((v) => v.isNotEmpty && !_isKeyword(v.toLowerCase()))
          .toList();
      if (vars.isNotEmpty) {
        final formatSpecifiers =
            vars.map((v) => _getFormatSpecifierForVar(v)).join(' ');
        return "printf(\"$stringContent $formatSpecifiers\\n\", ${vars.join(', ')})";
      }
    }
    return "printf(\"$stringContent\\n\")";
  }

  // Si no tiene formato especial, lo tratamos como texto a mostrar
  // Pero primero verificamos si no es un comando como "Escribir algo"
  final lowerText = trimmedText.toLowerCase();
  if (lowerText.startsWith('escribir ') ||
      lowerText.startsWith('mostrar ') ||
      lowerText.startsWith('imprimir ') ||
      lowerText.startsWith('print ')) {
    // Extraer lo que se debe mostrar
    final content = trimmedText.substring(trimmedText.indexOf(' ') + 1).trim();

    // Verificar si hay múltiples variables separadas por comas
    if (content.contains(',')) {
      final vars = content
          .split(',')
          .map((v) => v.trim())
          .where((v) => v.isNotEmpty && _isSimpleVariableName(v))
          .toList();
      if (vars.isNotEmpty) {
        // Generar especificadores de formato para cada variable
        final formatSpecifiers =
            vars.map((v) => _getFormatSpecifierForVar(v)).join(' ');
        return "printf(\"$formatSpecifiers\\n\", ${vars.join(', ')})";
      }
    }

    // Una sola variable
    if (_isSimpleVariableName(content)) {
      return "printf(\"${_getFormatSpecifierForVar(content)}\\n\", $content)";
    } else if (content.startsWith('"') && content.endsWith('"')) {
      return "printf(${content.substring(0, content.length)}\\n\")";
    } else {
      // Es un texto literal
      return "printf(\"$content\\n\")";
    }
  }

  // Extraer variables del texto de salida
  String varName = _extractVariableNameFromOutput(trimmedText);

  // Si parece una variable sola, la mostramos
  if (_isSimpleVariableName(varName)) {
    return "printf(\"${_getFormatSpecifierForVar(varName)}\\n\", $varName)";
  }

  return "printf(\"$trimmedText\\n\")";
}

/// Determina el especificador de formato para una variable basándose en su nombre
/// Por convención: nombres que sugieren tipo (ej: 'y' para float, 'z' para char)
/// Esta es una heurística simple - el compilador avanzado usa la tabla de símbolos
String _getFormatSpecifierForVar(String varName) {
  // Convenciones comunes:
  // - Variables que empiezan con 'c' o 'ch' o tienen 'char' suelen ser char
  // - Variables que tienen 'float', 'f', 'y' (por convención matemática) suelen ser float
  // - Variables que tienen 'double', 'd' suelen ser double
  // - El resto se asume int
  final lowerName = varName.toLowerCase();

  // Detectar char
  if (lowerName == 'c' ||
      lowerName == 'z' ||
      lowerName.startsWith('ch') ||
      lowerName.contains('char') ||
      lowerName == 'letra' ||
      lowerName == 'caracter') {
    return '%c';
  }

  // Detectar float/double
  if (lowerName == 'y' ||
      lowerName == 'f' ||
      lowerName.contains('float') ||
      lowerName.contains('decimal') ||
      lowerName.contains('real') ||
      lowerName == 'pi' ||
      lowerName == 'e' ||
      lowerName.contains('promedio') ||
      lowerName.contains('average') ||
      lowerName.contains('celsius') ||
      lowerName.contains('fahrenheit') ||
      lowerName.contains('temp')) {
    return '%f';
  }

  // Detectar double
  if (lowerName == 'd' || lowerName.contains('double')) {
    return '%lf';
  }

  // Detectar string
  if (lowerName.contains('str') ||
      lowerName.contains('nombre') ||
      lowerName.contains('texto') ||
      lowerName.contains('cadena') ||
      lowerName.contains('message') ||
      lowerName.contains('name')) {
    return '%s';
  }

  // Por defecto: int
  return '%d';
}

// Extrae el nombre de la variable de un texto de salida
String _extractVariableNameFromOutput(String text) {
  // Patrones comunes: "Escribir variable", "Mostrar variable", "Print variable"
  final patterns = [
    RegExp(r'escribir\s+([a-zA-Z_][a-zA-Z0-9_]*)', caseSensitive: false),
    RegExp(r'mostrar\s+([a-zA-Z_][a-zA-Z0-9_]*)', caseSensitive: false),
    RegExp(r'imprimir\s+([a-zA-Z_][a-zA-Z0-9_]*)', caseSensitive: false),
    RegExp(r'print\s+([a-zA-Z_][a-zA-Z0-9_]*)', caseSensitive: false),
  ];

  for (final pattern in patterns) {
    final match = pattern.firstMatch(text);
    if (match != null && match.group(1) != null) {
      return match.group(1)!;
    }
  }

  // Si no se encuentra patrón, devolver el texto limpio
  return text;
}

// Verifica si el texto parece un nombre de variable simple
bool _isSimpleVariableName(String text) {
  final simpleName = RegExp(r'^[a-zA-Z_][a-zA-Z0-9_]*$');
  return simpleName.hasMatch(text.trim());
}
