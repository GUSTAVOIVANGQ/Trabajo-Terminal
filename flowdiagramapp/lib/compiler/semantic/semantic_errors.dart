part of '../semantic_analyzer.dart';

// Fábrica de errores semánticos.

// ============================================
// SEMANTIC ERROR FACTORY
// ============================================

/// Factory class for creating semantic errors
class SemanticError {
  /// Create an undeclared variable error
  static CompilerError undeclaredVariable(String variableName,
      {String? nodeId}) {
    return CompilerError.semantic(
      code: CompilerErrorCode.undeclaredVariable,
      message: 'Variable no declarada: $variableName',
      location: nodeId != null ? SourceLocation(nodeId: nodeId) : null,
    );
  }

  /// Create a duplicate declaration error
  static CompilerError duplicateDeclaration(String variableName,
      {String? nodeId}) {
    return CompilerError.semantic(
      code: CompilerErrorCode.duplicateDeclaration,
      message: 'Variable ya declarada: $variableName',
      location: nodeId != null ? SourceLocation(nodeId: nodeId) : null,
    );
  }

  /// Create a type mismatch error
  static CompilerError typeMismatch({
    required DataType expected,
    required DataType actual,
    String? nodeId,
  }) {
    return CompilerError.semantic(
      code: CompilerErrorCode.typeMismatch,
      message:
          'Incompatibilidad de tipos: se esperaba ${expected.cRepresentation}, '
          'pero se encontró ${actual.cRepresentation}',
      severity: CompilerSeverity.warning,
      location: nodeId != null ? SourceLocation(nodeId: nodeId) : null,
    );
  }

  /// Create an invalid operation error
  static CompilerError invalidOperation(
    String operator,
    DataType leftType,
    DataType rightType, {
    String? nodeId,
  }) {
    return CompilerError.semantic(
      code: CompilerErrorCode.invalidOperation,
      message: 'Operación inválida: $operator no puede aplicarse a '
          '${leftType.cRepresentation} y ${rightType.cRepresentation}',
      severity: CompilerSeverity.warning,
      location: nodeId != null ? SourceLocation(nodeId: nodeId) : null,
    );
  }

  /// Create an uninitialized variable warning
  static CompilerError uninitializedVariable(String variableName,
      {String? nodeId}) {
    return CompilerError.semantic(
      code: CompilerErrorCode.uninitializedVariable,
      message: 'Variable posiblemente no inicializada: $variableName',
      severity: CompilerSeverity.warning,
      location: nodeId != null ? SourceLocation(nodeId: nodeId) : null,
    );
  }

  /// Create an unused variable warning
  static CompilerError unusedVariable(String variableName, {String? nodeId}) {
    return CompilerError.semantic(
      code: CompilerErrorCode.unusedVariable,
      message: 'Variable declarada pero no usada: $variableName',
      severity: CompilerSeverity.warning,
      location: nodeId != null ? SourceLocation(nodeId: nodeId) : null,
    );
  }

  /// Create a division by zero error
  static CompilerError divisionByZero({String? nodeId}) {
    return CompilerError.semantic(
      code: CompilerErrorCode.divisionByZero,
      message: 'División por cero detectada',
      location: nodeId != null ? SourceLocation(nodeId: nodeId) : null,
    );
  }

  /// Create an invalid array index error
  static CompilerError invalidArrayIndex({
    required DataType indexType,
    String? nodeId,
  }) {
    return CompilerError.semantic(
      code: CompilerErrorCode.invalidArrayIndex,
      message:
          'El índice del arreglo debe ser entero, pero es ${indexType.cRepresentation}',
      location: nodeId != null ? SourceLocation(nodeId: nodeId) : null,
    );
  }

  /// Create an out of scope error
  static CompilerError outOfScope(String variableName, {String? nodeId}) {
    return CompilerError.semantic(
      code: CompilerErrorCode.outOfScope,
      message: 'Variable fuera de alcance: $variableName',
      location: nodeId != null ? SourceLocation(nodeId: nodeId) : null,
    );
  }

  /// Create an invalid type conversion error
  static CompilerError invalidTypeConversion({
    required DataType from,
    required DataType to,
    String? nodeId,
  }) {
    return CompilerError.semantic(
      code: CompilerErrorCode.invalidTypeConversion,
      message:
          'No se puede convertir de ${from.cRepresentation} a ${to.cRepresentation}',
      location: nodeId != null ? SourceLocation(nodeId: nodeId) : null,
    );
  }
}
