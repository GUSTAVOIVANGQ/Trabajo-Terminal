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
      message: tr('Variable no declarada: {0}', [variableName]),
      location: nodeId != null ? SourceLocation(nodeId: nodeId) : null,
    );
  }

  /// Create a duplicate declaration error
  static CompilerError duplicateDeclaration(String variableName,
      {String? nodeId}) {
    return CompilerError.semantic(
      code: CompilerErrorCode.duplicateDeclaration,
      message: tr('Variable ya declarada: {0}', [variableName]),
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
      message: tr(
          'Incompatibilidad de tipos: se esperaba {0}, '
          'pero se encontró {1}',
          [expected.cRepresentation, actual.cRepresentation]),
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
      message: tr(
          'Operación inválida: {0} no puede aplicarse a '
          '{1} y {2}',
          [operator, leftType.cRepresentation, rightType.cRepresentation]),
      severity: CompilerSeverity.warning,
      location: nodeId != null ? SourceLocation(nodeId: nodeId) : null,
    );
  }

  /// Create an uninitialized variable warning
  static CompilerError uninitializedVariable(String variableName,
      {String? nodeId}) {
    return CompilerError.semantic(
      code: CompilerErrorCode.uninitializedVariable,
      message: tr('Variable posiblemente no inicializada: {0}', [variableName]),
      severity: CompilerSeverity.warning,
      location: nodeId != null ? SourceLocation(nodeId: nodeId) : null,
    );
  }

  /// Create an unused variable warning
  static CompilerError unusedVariable(String variableName, {String? nodeId}) {
    return CompilerError.semantic(
      code: CompilerErrorCode.unusedVariable,
      message: tr('Variable declarada pero no usada: {0}', [variableName]),
      severity: CompilerSeverity.warning,
      location: nodeId != null ? SourceLocation(nodeId: nodeId) : null,
    );
  }

  /// Create a division by zero error
  static CompilerError divisionByZero({String? nodeId}) {
    return CompilerError.semantic(
      code: CompilerErrorCode.divisionByZero,
      message: tr('División por cero detectada'),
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
      message: tr('El índice del arreglo debe ser entero, pero es {0}',
          [indexType.cRepresentation]),
      location: nodeId != null ? SourceLocation(nodeId: nodeId) : null,
    );
  }

  /// Create an out of scope error
  static CompilerError outOfScope(String variableName, {String? nodeId}) {
    return CompilerError.semantic(
      code: CompilerErrorCode.outOfScope,
      message: tr('Variable fuera de alcance: {0}', [variableName]),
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
      message: tr('No se puede convertir de {0} a {1}',
          [from.cRepresentation, to.cRepresentation]),
      location: nodeId != null ? SourceLocation(nodeId: nodeId) : null,
    );
  }
}
