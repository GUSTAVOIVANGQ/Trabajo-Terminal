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

  @override
  String toString() {
    if (nodeId != null) {
      return 'nodo "${nodeName ?? nodeId}", línea $line, columna $column';
    }
    return 'línea $line, columna $column';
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
  String toString() {
    final buffer = StringBuffer();

    buffer.write('[${severity.prefix}] ');
    buffer.write('[${code.numericCode}] ');
    buffer.write('${phase.displayName}: ');
    buffer.write(message);

    if (location != null) {
      buffer.write(' en $location');
    }

    if (problematicText != null) {
      buffer.write(' (texto: "$problematicText")');
    }

    return buffer.toString();
  }

  /// Returns a detailed multi-line representation
  String toDetailedString() {
    final buffer = StringBuffer();

    buffer
        .writeln('${severity.emoji} ${severity.prefix} [${code.numericCode}]');
    buffer.writeln('Fase: ${phase.displayName}');
    buffer.writeln('Mensaje: $message');

    if (location != null) {
      buffer.writeln('Ubicación: $location');
    }

    if (problematicText != null) {
      buffer.writeln('Texto problemático: "$problematicText"');
    }

    if (suggestion != null) {
      buffer.writeln('Sugerencia: $suggestion');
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
      message: 'Carácter inesperado: "$char"',
      location: location,
      problematicText: char,
      suggestion: 'Verifica que el carácter sea válido en este contexto',
    );
  }

  /// Unterminated string error
  factory LexicalError.unterminatedString(SourceLocation location) {
    return LexicalError(
      code: CompilerErrorCode.unterminatedString,
      message: 'Cadena de texto no terminada',
      location: location,
      suggestion: 'Añade las comillas de cierre al final de la cadena',
    );
  }

  /// Invalid number error
  factory LexicalError.invalidNumber(String text, SourceLocation location) {
    return LexicalError(
      code: CompilerErrorCode.invalidNumber,
      message: 'Número inválido: "$text"',
      location: location,
      problematicText: text,
      suggestion: 'Verifica el formato del número',
    );
  }

  /// Invalid identifier error
  factory LexicalError.invalidIdentifier(String text, SourceLocation location) {
    return LexicalError(
      code: CompilerErrorCode.invalidIdentifier,
      message: 'Identificador inválido: "$text"',
      location: location,
      problematicText: text,
      suggestion:
          'Los identificadores deben comenzar con una letra o guión bajo',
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
      message:
          'Token inesperado: "$token"${expected != null ? ", se esperaba $expected" : ""}',
      location: location,
      problematicText: token,
      suggestion: expected != null
          ? 'Reemplaza "$token" con $expected'
          : 'Verifica la sintaxis en esta posición',
    );
  }

  /// Missing token error
  factory SyntaxError.missingToken(String expected, SourceLocation location) {
    return SyntaxError(
      code: CompilerErrorCode.missingToken,
      message: 'Se esperaba: $expected',
      location: location,
      suggestion: 'Añade $expected en esta posición',
    );
  }

  /// Unbalanced parentheses error
  factory SyntaxError.unbalancedParentheses(SourceLocation location,
      {bool missing = true}) {
    return SyntaxError(
      code: CompilerErrorCode.unbalancedParentheses,
      message: missing
          ? 'Falta paréntesis de cierre ")"'
          : 'Paréntesis de cierre ")" sin paréntesis de apertura',
      location: location,
      suggestion: missing
          ? 'Añade ")" para cerrar el paréntesis'
          : 'Elimina ")" o añade "(" correspondiente',
    );
  }

  /// Unbalanced brackets error
  factory SyntaxError.unbalancedBrackets(SourceLocation location,
      {bool missing = true}) {
    return SyntaxError(
      code: CompilerErrorCode.unbalancedBrackets,
      message: missing
          ? 'Falta corchete de cierre "]"'
          : 'Corchete de cierre "]" sin corchete de apertura',
      location: location,
      suggestion: missing
          ? 'Añade "]" para cerrar el corchete'
          : 'Elimina "]" o añade "[" correspondiente',
    );
  }

  /// Unbalanced braces error
  factory SyntaxError.unbalancedBraces(SourceLocation location,
      {bool missing = true}) {
    return SyntaxError(
      code: CompilerErrorCode.unbalancedBraces,
      message: missing
          ? 'Falta llave de cierre "}"'
          : 'Llave de cierre "}" sin llave de apertura',
      location: location,
      suggestion: missing
          ? 'Añade "}" para cerrar la llave'
          : 'Elimina "}" o añade "{" correspondiente',
    );
  }

  /// Invalid expression error
  factory SyntaxError.invalidExpression(SourceLocation location,
      {String? details}) {
    return SyntaxError(
      code: CompilerErrorCode.invalidExpression,
      message: 'Expresión inválida${details != null ? ": $details" : ""}',
      location: location,
      suggestion: 'Verifica la sintaxis de la expresión',
    );
  }

  /// Invalid assignment error
  factory SyntaxError.invalidAssignment(SourceLocation location,
      {String? details}) {
    return SyntaxError(
      code: CompilerErrorCode.invalidAssignment,
      message: 'Asignación inválida${details != null ? ": $details" : ""}',
      location: location,
      suggestion:
          'El lado izquierdo de una asignación debe ser una variable o elemento de arreglo',
    );
  }

  /// Invalid declaration error
  factory SyntaxError.invalidDeclaration(SourceLocation location,
      {String? details}) {
    return SyntaxError(
      code: CompilerErrorCode.invalidDeclaration,
      message: 'Declaración inválida${details != null ? ": $details" : ""}',
      location: location,
      suggestion: 'Verifica el formato: tipo nombre [= valor];',
    );
  }

  /// Invalid statement error
  factory SyntaxError.invalidStatement(SourceLocation location,
      {String? details}) {
    return SyntaxError(
      code: CompilerErrorCode.invalidStatement,
      message: 'Sentencia inválida${details != null ? ": $details" : ""}',
      location: location,
      suggestion: 'Verifica la sintaxis de la sentencia',
    );
  }

  /// Missing semicolon error
  factory SyntaxError.missingSemicolon(SourceLocation location) {
    return SyntaxError(
      code: CompilerErrorCode.missingSemicolon,
      message: 'Falta punto y coma ";"',
      location: location,
      suggestion: 'Añade ";" al final de la sentencia',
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
      return '✅ Sin errores ni advertencias';
    }

    final parts = <String>[];
    if (errors > 0) {
      parts.add('$errors error${errors > 1 ? 'es' : ''}');
    }
    if (warnings > 0) {
      parts.add('$warnings advertencia${warnings > 1 ? 's' : ''}');
    }

    return parts.join(', ');
  }

  @override
  String toString() {
    if (_errors.isEmpty) return 'No errors';
    return _errors.map((e) => e.toString()).join('\n');
  }
}
