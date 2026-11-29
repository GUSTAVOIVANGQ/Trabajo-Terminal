part of '../semantic_analyzer.dart';

// Resultados del análisis semántico y entorno de tipos.

// ============================================
// SEMANTIC ANALYSIS RESULTS
// ============================================

/// Result of semantic analysis for a single node
class NodeSemanticResult {
  /// The node ID
  final String nodeId;

  /// Whether the node passed semantic analysis
  final bool isValid;

  /// List of semantic errors
  final List<CompilerError> errors;

  /// List of semantic warnings
  final List<CompilerError> warnings;

  /// Type information for expressions in this node
  final Map<String, DataType> expressionTypes;

  /// Variables used in this node
  final Set<String> variablesUsed;

  /// Variables declared in this node
  final Set<String> variablesDeclared;

  /// Variables modified in this node
  final Set<String> variablesModified;

  const NodeSemanticResult({
    required this.nodeId,
    required this.isValid,
    this.errors = const [],
    this.warnings = const [],
    this.expressionTypes = const {},
    this.variablesUsed = const {},
    this.variablesDeclared = const {},
    this.variablesModified = const {},
  });
}

/// Result of semantic analysis for the entire diagram
class SemanticAnalysisResult {
  /// Whether the semantic analysis passed
  final bool isValid;

  /// List of all semantic errors
  final List<CompilerError> errors;

  /// List of all semantic warnings
  final List<CompilerError> warnings;

  /// Results for each node
  final Map<String, NodeSemanticResult> nodeResults;

  /// The enhanced symbol table after semantic analysis
  final SymbolTable symbolTable;

  /// Type information collected during analysis
  final TypeEnvironment typeEnvironment;

  /// Scope analysis results
  final ScopeAnalysisResult scopeAnalysis;

  const SemanticAnalysisResult({
    required this.isValid,
    required this.errors,
    required this.warnings,
    required this.nodeResults,
    required this.symbolTable,
    required this.typeEnvironment,
    required this.scopeAnalysis,
  });

  /// Get total error count
  int get errorCount => errors.length;

  /// Get total warning count
  int get warningCount => warnings.length;

  /// Check if there are any undeclared variables
  bool get hasUndeclaredVariables =>
      errors.any((e) => e.code == CompilerErrorCode.undeclaredVariable);

  /// Check if there are type mismatches
  bool get hasTypeMismatches =>
      errors.any((e) => e.code == CompilerErrorCode.typeMismatch);
}

/// Scope analysis results
class ScopeAnalysisResult {
  /// Mapping of node ID to scope level
  final Map<String, int> nodeScopeLevels;

  /// Variables accessible at each node
  final Map<String, Set<String>> accessibleVariables;

  /// Scope hierarchy information
  final Map<String, String?> scopeParents;

  const ScopeAnalysisResult({
    this.nodeScopeLevels = const {},
    this.accessibleVariables = const {},
    this.scopeParents = const {},
  });
}

/// Type environment for tracking expression types
class TypeEnvironment {
  /// Variable types
  final Map<String, DataType> variableTypes;

  /// Expression types (for each expression string)
  final Map<String, DataType> expressionTypes;

  /// Function return types
  final Map<String, DataType> functionReturnTypes;

  /// Array element types
  final Map<String, DataType> arrayElementTypes;

  const TypeEnvironment({
    this.variableTypes = const {},
    this.expressionTypes = const {},
    this.functionReturnTypes = const {},
    this.arrayElementTypes = const {},
  });

  /// Create a mutable copy
  TypeEnvironment copyWith({
    Map<String, DataType>? variableTypes,
    Map<String, DataType>? expressionTypes,
    Map<String, DataType>? functionReturnTypes,
    Map<String, DataType>? arrayElementTypes,
  }) {
    return TypeEnvironment(
      variableTypes: variableTypes ?? Map.from(this.variableTypes),
      expressionTypes: expressionTypes ?? Map.from(this.expressionTypes),
      functionReturnTypes:
          functionReturnTypes ?? Map.from(this.functionReturnTypes),
      arrayElementTypes: arrayElementTypes ?? Map.from(this.arrayElementTypes),
    );
  }
}
