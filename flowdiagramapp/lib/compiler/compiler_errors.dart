import '../l10n/app_text.dart';

/// Compiler Errors for FlowCode Diagram Compiler
/// Defines error types and error handling for all compilation phases
///
/// This is part of the source-to-source compiler that transforms
/// flowchart diagrams into C code through proper compilation phases.

part 'errors/error_codes.dart';

/// Represents a location in the source (node text)
class SourceLocation {
  final int line;
  final int column;
  final int offset;
  final String? nodeId;
  final String? nodeName;

  const SourceLocation({
    this.line = 1,
    this.column = 1,
    this.offset = 0,
    this.nodeId,
    this.nodeName,
  });

  /// La misma ubicación, con el texto del nodo en vez de su identificador.
  SourceLocation named(String? name) => SourceLocation(
        line: line,
        column: column,
        offset: offset,
        nodeId: nodeId,
        nodeName: name ?? nodeName,
      );

  @override
  String toString() {
    if (nodeId != null) {
      return tr('nodo "{0}", línea {1}, columna {2}',
          [nodeName ?? nodeId, line, column]);
    }
    return tr('línea {0}, columna {1}', [line, column]);
  }

  String toShortString() => '($line:$column)';
}

/// Base class for all compiler errors
class CompilerError {
  /// The error code
  final CompilerErrorCode code;

  /// The severity of the error
  final CompilerSeverity severity;

  /// The phase where the error occurred
  final CompilerPhase phase;

  /// Human-readable error message
  final String message;

  /// The location where the error occurred
  final SourceLocation? location;

  /// The problematic text/token
  final String? problematicText;

  /// Suggestion for how to fix the error
  final String? suggestion;

  /// Additional context information
  final Map<String, dynamic>? context;

  const CompilerError({
    required this.code,
    required this.severity,
    required this.phase,
    required this.message,
    this.location,
    this.problematicText,
    this.suggestion,
    this.context,
  });

  /// Creates a lexical error
  factory CompilerError.lexical({
    required CompilerErrorCode code,
    required String message,
    SourceLocation? location,
    String? problematicText,
    String? suggestion,
    CompilerSeverity severity = CompilerSeverity.error,
  }) {
    return CompilerError(
      code: code,
      severity: severity,
      phase: CompilerPhase.lexical,
      message: message,
      location: location,
      problematicText: problematicText,
      suggestion: suggestion,
    );
  }

  /// Creates a syntactic error
  factory CompilerError.syntactic({
    required CompilerErrorCode code,
    required String message,
    SourceLocation? location,
    String? problematicText,
    String? suggestion,
    CompilerSeverity severity = CompilerSeverity.error,
  }) {
    return CompilerError(
      code: code,
      severity: severity,
      phase: CompilerPhase.syntactic,
      message: message,
      location: location,
      problematicText: problematicText,
      suggestion: suggestion,
    );
  }

  /// Creates a semantic error
  factory CompilerError.semantic({
    required CompilerErrorCode code,
    required String message,
    SourceLocation? location,
    String? problematicText,
    String? suggestion,
    CompilerSeverity severity = CompilerSeverity.error,
  }) {
    return CompilerError(
      code: code,
      severity: severity,
      phase: CompilerPhase.semantic,
      message: message,
      location: location,
      problematicText: problematicText,
      suggestion: suggestion,
    );
  }

  @override
  String toString() => describe();

  /// Describe el error; [nodeName] es el texto del nodo donde ocurrió.
  String describe({String? nodeName}) {
    final buffer = StringBuffer();

    buffer.write('[${severity.prefix}] ');
    buffer.write('[${code.numericCode}] ');
    buffer.write('${phase.displayName}: ');
    buffer.write(message);

    if (location != null) {
      buffer.write(tr(' en {0}', [location!.named(nodeName)]));
    }

    if (problematicText != null) {
      buffer.write(tr(' (texto: "{0}")', [problematicText]));
    }

    return buffer.toString();
  }

  /// Returns a detailed multi-line representation
  String toDetailedString() {
    final buffer = StringBuffer();

    buffer
        .writeln('${severity.emoji} ${severity.prefix} [${code.numericCode}]');
    buffer.writeln(tr('Fase: {0}', [phase.displayName]));
    buffer.writeln(tr('Mensaje: {0}', [message]));

    if (location != null) {
      buffer.writeln(tr('Ubicación: {0}', [location]));
    }

    if (problematicText != null) {
      buffer.writeln(tr('Texto problemático: "{0}"', [problematicText]));
    }

    if (suggestion != null) {
      buffer.writeln(tr('Sugerencia: {0}', [suggestion]));
    }

    return buffer.toString();
  }

  /// Convert to JSON-compatible map
  Map<String, dynamic> toJson() {
    return {
      'code': code.numericCode,
      'codeName': code.name,
      'severity': severity.name,
      'phase': phase.name,
      'message': message,
      'location': location != null
          ? {
              'line': location!.line,
              'column': location!.column,
              'nodeId': location!.nodeId,
            }
          : null,
      'problematicText': problematicText,
      'suggestion': suggestion,
    };
  }
}

/// Lexical-specific error
class LexicalError extends CompilerError {
  LexicalError({
    required CompilerErrorCode code,
    required String message,
    SourceLocation? location,
    String? problematicText,
    String? suggestion,
    CompilerSeverity severity = CompilerSeverity.error,
  }) : super(
          code: code,
          severity: severity,
          phase: CompilerPhase.lexical,
          message: message,
          location: location,
          problematicText: problematicText,
          suggestion: suggestion,
        );

  /// Unexpected character error
  factory LexicalError.unexpectedCharacter(
      String char, SourceLocation location) {
    return LexicalError(
      code: CompilerErrorCode.unexpectedCharacter,
      message: tr('Carácter inesperado: "{0}"', [char]),
      location: location,
      problematicText: char,
      suggestion: tr('Verifica que el carácter sea válido en este contexto'),
    );
  }

  /// Unterminated string error
  factory LexicalError.unterminatedString(SourceLocation location) {
    return LexicalError(
      code: CompilerErrorCode.unterminatedString,
      message: tr('Cadena de texto no terminada'),
      location: location,
      suggestion: tr('Añade las comillas de cierre al final de la cadena'),
    );
  }

  /// Invalid number error
  factory LexicalError.invalidNumber(String text, SourceLocation location) {
    return LexicalError(
      code: CompilerErrorCode.invalidNumber,
      message: tr('Número inválido: "{0}"', [text]),
      location: location,
      problematicText: text,
      suggestion: tr('Verifica el formato del número'),
    );
  }

  /// Invalid identifier error
  factory LexicalError.invalidIdentifier(String text, SourceLocation location) {
    return LexicalError(
      code: CompilerErrorCode.invalidIdentifier,
      message: tr('Identificador inválido: "{0}"', [text]),
      location: location,
      problematicText: text,
      suggestion:
          tr('Los identificadores deben comenzar con una letra o guión bajo'),
    );
  }
}

/// Syntax-specific error for Phase 2
class SyntaxError extends CompilerError {
  SyntaxError({
    required CompilerErrorCode code,
    required String message,
    SourceLocation? location,
    String? problematicText,
    String? suggestion,
    CompilerSeverity severity = CompilerSeverity.error,
  }) : super(
          code: code,
          severity: severity,
          phase: CompilerPhase.syntactic,
          message: message,
          location: location,
          problematicText: problematicText,
          suggestion: suggestion,
        );

  /// Unexpected token error
  factory SyntaxError.unexpectedToken(String token, SourceLocation location,
      {String? expected}) {
    return SyntaxError(
      code: CompilerErrorCode.unexpectedToken,
      message: tr('Token inesperado: "{0}"{1}', [
        token,
        expected != null ? tr(', se esperaba {0}', [expected]) : ""
      ]),
      location: location,
      problematicText: token,
      suggestion: expected != null
          ? tr('Reemplaza "{0}" con {1}', [token, expected])
          : tr('Verifica la sintaxis en esta posición'),
    );
  }

  /// Missing token error
  factory SyntaxError.missingToken(String expected, SourceLocation location) {
    return SyntaxError(
      code: CompilerErrorCode.missingToken,
      message: tr('Se esperaba: {0}', [expected]),
      location: location,
      suggestion: tr('Añade {0} en esta posición', [expected]),
    );
  }

  /// Unbalanced parentheses error
  factory SyntaxError.unbalancedParentheses(SourceLocation location,
      {bool missing = true}) {
    return SyntaxError(
      code: CompilerErrorCode.unbalancedParentheses,
      message: missing
          ? tr('Falta paréntesis de cierre ")"')
          : tr('Paréntesis de cierre ")" sin paréntesis de apertura'),
      location: location,
      suggestion: missing
          ? tr('Añade ")" para cerrar el paréntesis')
          : tr('Elimina ")" o añade "(" correspondiente'),
    );
  }

  /// Unbalanced brackets error
  factory SyntaxError.unbalancedBrackets(SourceLocation location,
      {bool missing = true}) {
    return SyntaxError(
      code: CompilerErrorCode.unbalancedBrackets,
      message: missing
          ? tr('Falta corchete de cierre "]"')
          : tr('Corchete de cierre "]" sin corchete de apertura'),
      location: location,
      suggestion: missing
          ? tr('Añade "]" para cerrar el corchete')
          : tr('Elimina "]" o añade "[" correspondiente'),
    );
  }

  /// Unbalanced braces error
  factory SyntaxError.unbalancedBraces(SourceLocation location,
      {bool missing = true}) {
    return SyntaxError(
      code: CompilerErrorCode.unbalancedBraces,
      message: missing
          ? tr('Falta llave de cierre "}"')
          : tr('Llave de cierre "}" sin llave de apertura'),
      location: location,
      suggestion: missing
          ? tr('Añade "}" para cerrar la llave')
          : tr('Elimina "}" o añade "{" correspondiente'),
    );
  }

  /// Invalid expression error
  factory SyntaxError.invalidExpression(SourceLocation location,
      {String? details}) {
    return SyntaxError(
      code: CompilerErrorCode.invalidExpression,
      message:
          tr('Expresión inválida{0}', [details != null ? ": $details" : ""]),
      location: location,
      suggestion: tr('Verifica la sintaxis de la expresión'),
    );
  }

  /// Invalid assignment error
  factory SyntaxError.invalidAssignment(SourceLocation location,
      {String? details}) {
    return SyntaxError(
      code: CompilerErrorCode.invalidAssignment,
      message:
          tr('Asignación inválida{0}', [details != null ? ": $details" : ""]),
      location: location,
      suggestion: tr(
          'El lado izquierdo de una asignación debe ser una variable o elemento de arreglo'),
    );
  }

  /// Invalid declaration error
  factory SyntaxError.invalidDeclaration(SourceLocation location,
      {String? details}) {
    return SyntaxError(
      code: CompilerErrorCode.invalidDeclaration,
      message:
          tr('Declaración inválida{0}', [details != null ? ": $details" : ""]),
      location: location,
      suggestion: tr('Verifica el formato: tipo nombre [= valor];'),
    );
  }

  /// Invalid statement error
  factory SyntaxError.invalidStatement(SourceLocation location,
      {String? details}) {
    return SyntaxError(
      code: CompilerErrorCode.invalidStatement,
      message:
          tr('Sentencia inválida{0}', [details != null ? ": $details" : ""]),
      location: location,
      suggestion: tr('Verifica la sintaxis de la sentencia'),
    );
  }

  /// Missing semicolon error
  factory SyntaxError.missingSemicolon(SourceLocation location) {
    return SyntaxError(
      code: CompilerErrorCode.missingSemicolon,
      message: tr('Falta punto y coma ";"'),
      location: location,
      suggestion: tr('Añade ";" al final de la sentencia'),
    );
  }
}

/// Collection of compiler errors with utilities
class CompilerErrorCollection {
  final List<CompilerError> _errors = [];

  /// Add an error to the collection
  void add(CompilerError error) {
    _errors.add(error);
  }

  /// Add multiple errors
  void addAll(Iterable<CompilerError> errors) {
    _errors.addAll(errors);
  }

  /// Get all errors
  List<CompilerError> get all => List.unmodifiable(_errors);

  /// Get errors by severity
  List<CompilerError> getBySeverity(CompilerSeverity severity) {
    return _errors.where((e) => e.severity == severity).toList();
  }

  /// Get errors by phase
  List<CompilerError> getByPhase(CompilerPhase phase) {
    return _errors.where((e) => e.phase == phase).toList();
  }

  /// Check if there are any errors (not just warnings)
  bool get hasErrors => _errors.any((e) =>
      e.severity == CompilerSeverity.error ||
      e.severity == CompilerSeverity.fatal);

  /// Check if there are any fatal errors
  bool get hasFatalErrors =>
      _errors.any((e) => e.severity == CompilerSeverity.fatal);

  /// Get the count of errors
  int get errorCount => _errors
      .where((e) =>
          e.severity == CompilerSeverity.error ||
          e.severity == CompilerSeverity.fatal)
      .length;

  /// Get the count of warnings
  int get warningCount =>
      _errors.where((e) => e.severity == CompilerSeverity.warning).length;

  /// Check if collection is empty
  bool get isEmpty => _errors.isEmpty;

  /// Check if collection is not empty
  bool get isNotEmpty => _errors.isNotEmpty;

  /// Clear all errors
  void clear() {
    _errors.clear();
  }

  /// Get a summary string
  String get summary {
    final errors = errorCount;
    final warnings = warningCount;

    if (errors == 0 && warnings == 0) {
      return tr('✅ Sin errores ni advertencias');
    }

    final parts = <String>[];
    if (errors > 0) {
      parts.add(errorCountText(errors));
    }
    if (warnings > 0) {
      parts.add(warningCountText(warnings));
    }

    return parts.join(', ');
  }

  @override
  String toString() {
    if (_errors.isEmpty) return 'No errors';
    return _errors.map((e) => e.toString()).join('\n');
  }
}

/// "1 error", "3 errores"…
String errorCountText(int count) =>
    count == 1 ? tr('1 error') : tr('{0} errores', [count]);

/// "1 advertencia", "3 advertencias"…
String warningCountText(int count) =>
    count == 1 ? tr('1 advertencia') : tr('{0} advertencias', [count]);
