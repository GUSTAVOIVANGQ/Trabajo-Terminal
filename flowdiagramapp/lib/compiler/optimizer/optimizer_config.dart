part of '../code_optimizer.dart';

// Resultados, métricas y configuración del optimizador.

// ============================================
// OPTIMIZATION RESULTS
// ============================================

/// Result of a single optimization pass
class OptimizationPassResult {
  /// Name of the optimization pass
  final String passName;

  /// Number of optimizations applied
  final int optimizationsApplied;

  /// Description of changes made
  final List<String> changes;

  /// Time taken in milliseconds
  final int timeMs;

  const OptimizationPassResult({
    required this.passName,
    required this.optimizationsApplied,
    this.changes = const [],
    this.timeMs = 0,
  });
}

/// Result of the complete optimization phase
class OptimizationResult {
  /// Whether optimization was successful
  final bool success;

  /// The optimized AST
  final ProgramNode? optimizedAST;

  /// Results from each optimization pass
  final List<OptimizationPassResult> passResults;

  /// Total optimizations applied
  final int totalOptimizations;

  /// Optimization metrics
  final OptimizationMetrics metrics;

  /// Any errors during optimization
  final List<CompilerError> errors;

  /// Any warnings during optimization
  final List<CompilerError> warnings;

  const OptimizationResult({
    required this.success,
    this.optimizedAST,
    this.passResults = const [],
    this.totalOptimizations = 0,
    required this.metrics,
    this.errors = const [],
    this.warnings = const [],
  });

  /// Check if any optimizations were applied
  bool get hasOptimizations => totalOptimizations > 0;
}

/// Metrics from the optimization phase
class OptimizationMetrics {
  /// Original AST node count
  final int originalNodeCount;

  /// Optimized AST node count
  final int optimizedNodeCount;

  /// Number of constant expressions folded
  final int constantsFolded;

  /// Number of dead code blocks removed
  final int deadCodeRemoved;

  /// Number of expressions simplified
  final int expressionsSimplified;

  /// Number of control flow optimizations
  final int controlFlowOptimized;

  /// Estimated code size reduction percentage
  final double sizeReductionPercent;

  /// Total optimization time in milliseconds
  final int totalTimeMs;

  const OptimizationMetrics({
    this.originalNodeCount = 0,
    this.optimizedNodeCount = 0,
    this.constantsFolded = 0,
    this.deadCodeRemoved = 0,
    this.expressionsSimplified = 0,
    this.controlFlowOptimized = 0,
    this.sizeReductionPercent = 0.0,
    this.totalTimeMs = 0,
  });

  /// Calculate the improvement ratio
  double get improvementRatio {
    if (originalNodeCount == 0) return 0.0;
    return (originalNodeCount - optimizedNodeCount) / originalNodeCount;
  }
}

// ============================================
// OPTIMIZATION LEVELS
// ============================================

/// Optimization level configuration
enum OptimizationLevel {
  /// No optimizations
  none,

  /// Basic optimizations (constant folding, simple dead code)
  basic,

  /// Standard optimizations (all basic + expression simplification)
  standard,

  /// Aggressive optimizations (all + control flow optimization)
  aggressive,
}

/// Configuration for the optimizer
class OptimizerConfig {
  /// Optimization level
  final OptimizationLevel level;

  /// Enable constant folding
  final bool constantFolding;

  /// Enable dead code elimination
  final bool deadCodeElimination;

  /// Enable expression simplification
  final bool expressionSimplification;

  /// Enable control flow optimization
  final bool controlFlowOptimization;

  /// Enable redundant code elimination
  final bool redundantCodeElimination;

  /// Maximum number of optimization passes
  final int maxPasses;

  const OptimizerConfig({
    this.level = OptimizationLevel.standard,
    this.constantFolding = true,
    this.deadCodeElimination = true,
    this.expressionSimplification = true,
    this.controlFlowOptimization = true,
    this.redundantCodeElimination = true,
    this.maxPasses = 3,
  });

  /// Create config from optimization level
  factory OptimizerConfig.fromLevel(OptimizationLevel level) {
    switch (level) {
      case OptimizationLevel.none:
        return const OptimizerConfig(
          level: OptimizationLevel.none,
          constantFolding: false,
          deadCodeElimination: false,
          expressionSimplification: false,
          controlFlowOptimization: false,
          redundantCodeElimination: false,
          maxPasses: 0,
        );
      case OptimizationLevel.basic:
        return const OptimizerConfig(
          level: OptimizationLevel.basic,
          constantFolding: true,
          deadCodeElimination: true,
          expressionSimplification: false,
          controlFlowOptimization: false,
          redundantCodeElimination: false,
          maxPasses: 1,
        );
      case OptimizationLevel.standard:
        return const OptimizerConfig(
          level: OptimizationLevel.standard,
          constantFolding: true,
          deadCodeElimination: true,
          expressionSimplification: true,
          controlFlowOptimization: false,
          redundantCodeElimination: true,
          maxPasses: 2,
        );
      case OptimizationLevel.aggressive:
        return const OptimizerConfig(
          level: OptimizationLevel.aggressive,
          constantFolding: true,
          deadCodeElimination: true,
          expressionSimplification: true,
          controlFlowOptimization: true,
          redundantCodeElimination: true,
          maxPasses: 3,
        );
    }
  }

  /// Default configuration
  static const OptimizerConfig defaults = OptimizerConfig();
}
