part of '../code_generator_advanced.dart';

// Opciones, resultado y métricas de la generación de código.

/// Options for code generation
class CodeGenOptions {
  /// Whether to include comments in the generated code
  final bool includeComments;

  /// Whether to include header timestamp
  final bool includeTimestamp;

  /// Indentation string (default: 4 spaces)
  final String indentation;

  /// Target C standard (c99, c11, c17)
  final String targetCStandard;

  /// Whether to generate debug printf statements
  final bool debugMode;

  const CodeGenOptions({
    this.includeComments = true,
    this.includeTimestamp = true,
    this.indentation = '  ',
    this.targetCStandard = 'c99',
    this.debugMode = false,
  });

  static const CodeGenOptions defaults = CodeGenOptions();
}

/// Result of code generation
class CodeGenerationResult {
  /// Whether code generation was successful
  final bool success;

  /// The generated C code
  final String code;

  /// Any errors during generation
  final List<CompilerError> errors;

  /// Code generation metrics
  final CodeGenMetrics metrics;

  const CodeGenerationResult({
    required this.success,
    required this.code,
    this.errors = const [],
    required this.metrics,
  });
}

/// Metrics for code generation
class CodeGenMetrics {
  final int linesOfCode;
  final int functionsGenerated;
  final int variablesUsed;
  final int generationTimeMs;

  const CodeGenMetrics({
    this.linesOfCode = 0,
    this.functionsGenerated = 0,
    this.variablesUsed = 0,
    this.generationTimeMs = 0,
  });
}
