/// Code Optimizer for FlowCode Diagram Compiler
/// Performs basic optimizations on the AST and generated code
///
/// This is part of Phase 4 of the source-to-source compiler that transforms
/// flowchart diagrams into C code through proper compilation phases.
///
/// Optimizations implemented:
/// - Constant folding (evaluate constant expressions at compile time)
/// - Dead code elimination (remove unreachable code)
/// - Expression simplification (algebraic simplifications)
/// - Control flow optimization (simplify conditions)
/// - Redundant code elimination

import 'ast_nodes.dart';
import 'symbol_table.dart';
import 'compiler_errors.dart';

part 'optimizer/optimizer_config.dart';
part 'optimizer/constant_folding.dart';
part 'optimizer/dead_code_and_control_flow.dart';
part 'optimizer/expression_simplification.dart';

// ============================================
// MAIN CODE OPTIMIZER
// ============================================

/// Main code optimizer for the FlowCode compiler
///
/// Performs various optimizations on the AST:
/// - Constant folding
/// - Dead code elimination
/// - Expression simplification
/// - Control flow optimization
class DiagramCodeOptimizer {
  /// Configuration
  final OptimizerConfig config;

  /// Optimization statistics
  int _constantsFolded = 0;
  int _deadCodeRemoved = 0;
  int _expressionsSimplified = 0;
  int _controlFlowOptimized = 0;

  /// Changes log
  final List<String> _changes = [];

  /// Errors
  final List<CompilerError> _errors = [];

  /// Warnings
  final List<CompilerError> _warnings = [];

  DiagramCodeOptimizer({this.config = OptimizerConfig.defaults});

  /// Reset optimizer state
  void _reset() {
    _constantsFolded = 0;
    _deadCodeRemoved = 0;
    _expressionsSimplified = 0;
    _controlFlowOptimized = 0;
    _changes.clear();
    _errors.clear();
    _warnings.clear();
  }

  /// Main optimization entry point
  OptimizationResult optimize(ProgramNode ast, {SymbolTable? symbolTable}) {
    _reset();

    if (config.level == OptimizationLevel.none) {
      return OptimizationResult(
        success: true,
        optimizedAST: ast,
        totalOptimizations: 0,
        metrics: const OptimizationMetrics(),
      );
    }

    final stopwatch = Stopwatch()..start();
    final passResults = <OptimizationPassResult>[];
    final originalNodeCount = _countNodes(ast);

    ProgramNode currentAST = ast;

    // Run optimization passes
    for (int pass = 0; pass < config.maxPasses; pass++) {
      final passStopwatch = Stopwatch()..start();
      int passOptimizations = 0;
      final passChanges = <String>[];

      // Constant folding
      if (config.constantFolding) {
        final before = _constantsFolded;
        currentAST = _applyConstantFolding(currentAST);
        final folded = _constantsFolded - before;
        passOptimizations += folded;
        if (folded > 0) {
          passChanges.add('Plegado de constantes: $folded expresiones');
        }
      }

      // Dead code elimination
      if (config.deadCodeElimination) {
        final before = _deadCodeRemoved;
        currentAST = _applyDeadCodeElimination(currentAST);
        final removed = _deadCodeRemoved - before;
        passOptimizations += removed;
        if (removed > 0) {
          passChanges.add('Código muerto eliminado: $removed bloques');
        }
      }

      // Expression simplification
      if (config.expressionSimplification) {
        final before = _expressionsSimplified;
        currentAST = _applyExpressionSimplification(currentAST);
        final simplified = _expressionsSimplified - before;
        passOptimizations += simplified;
        if (simplified > 0) {
          passChanges.add('Expresiones simplificadas: $simplified');
        }
      }

      // Control flow optimization
      if (config.controlFlowOptimization) {
        final before = _controlFlowOptimized;
        currentAST = _applyControlFlowOptimization(currentAST);
        final optimized = _controlFlowOptimized - before;
        passOptimizations += optimized;
        if (optimized > 0) {
          passChanges.add('Flujo de control optimizado: $optimized');
        }
      }

      passStopwatch.stop();

      passResults.add(OptimizationPassResult(
        passName: 'Pasada ${pass + 1}',
        optimizationsApplied: passOptimizations,
        changes: passChanges,
        timeMs: passStopwatch.elapsedMilliseconds,
      ));

      // Stop if no optimizations were applied in this pass
      if (passOptimizations == 0) break;
    }

    stopwatch.stop();
    final optimizedNodeCount = _countNodes(currentAST);
    final totalOptimizations = _constantsFolded +
        _deadCodeRemoved +
        _expressionsSimplified +
        _controlFlowOptimized;

    final sizeReduction = originalNodeCount > 0
        ? ((originalNodeCount - optimizedNodeCount) / originalNodeCount) * 100
        : 0.0;

    return OptimizationResult(
      success: _errors.isEmpty,
      optimizedAST: currentAST,
      passResults: passResults,
      totalOptimizations: totalOptimizations,
      metrics: OptimizationMetrics(
        originalNodeCount: originalNodeCount,
        optimizedNodeCount: optimizedNodeCount,
        constantsFolded: _constantsFolded,
        deadCodeRemoved: _deadCodeRemoved,
        expressionsSimplified: _expressionsSimplified,
        controlFlowOptimized: _controlFlowOptimized,
        sizeReductionPercent: sizeReduction,
        totalTimeMs: stopwatch.elapsedMilliseconds,
      ),
      errors: List.from(_errors),
      warnings: List.from(_warnings),
    );
  }

  // ============================================
  // UTILITY METHODS
  // ============================================

  /// Count total nodes in AST
  int _countNodes(ProgramNode ast) {
    int count = 1; // ProgramNode itself

    for (final decl in ast.globalDeclarations) {
      count += _countNodesInStatement(decl);
    }

    for (final node in ast.diagramNodes) {
      count++; // DiagramASTNode
      for (final stmt in node.statements) {
        count += _countNodesInStatement(stmt);
      }
    }

    return count;
  }

  /// Count nodes in a statement
  int _countNodesInStatement(StatementNode stmt) {
    int count = 1;

    for (final child in stmt.children) {
      if (child is StatementNode) {
        count += _countNodesInStatement(child);
      } else {
        count += _countNodesInExpression(child);
      }
    }

    return count;
  }

  /// Count nodes in an expression
  int _countNodesInExpression(ASTNode expr) {
    int count = 1;
    for (final child in expr.children) {
      count += _countNodesInExpression(child);
    }
    return count;
  }

  /// Convert AST node to string representation
  String _nodeToString(ASTNode node) {
    if (node is IntegerLiteralNode) return '${node.value}';
    if (node is FloatLiteralNode) return '${node.value}';
    if (node is BooleanLiteralNode) return '${node.value}';
    if (node is StringLiteralNode) return '"${node.value}"';
    if (node is IdentifierNode) return node.name;
    if (node is BinaryExpressionNode) {
      return '(${_nodeToString(node.left)} ${node.operator.symbol} ${_nodeToString(node.right)})';
    }
    if (node is UnaryExpressionNode) {
      if (node.operator.isPrefix) {
        return '${node.operator.symbol}${_nodeToString(node.operand)}';
      } else {
        return '${_nodeToString(node.operand)}${node.operator.symbol}';
      }
    }
    return node.toString();
  }

  /// Check if two lists are equal
  bool _listEquals<T>(List<T> a, List<T> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  // ============================================
  // REPORT GENERATION
  // ============================================

  /// Generate optimization report
  String generateReport(OptimizationResult result) {
    final buffer = StringBuffer();

    buffer
        .writeln('═══════════════════════════════════════════════════════════');
    buffer.writeln('              REPORTE DE OPTIMIZACIÓN');
    buffer
        .writeln('═══════════════════════════════════════════════════════════');
    buffer.writeln();

    // Summary
    buffer.writeln('📊 RESUMEN:');
    buffer.writeln(
        '   Estado: ${result.success ? "✅ EXITOSO" : "❌ CON ERRORES"}');
    buffer.writeln('   Optimizaciones aplicadas: ${result.totalOptimizations}');
    buffer.writeln('   Tiempo total: ${result.metrics.totalTimeMs}ms');
    buffer.writeln();

    // Metrics
    buffer.writeln('📈 MÉTRICAS:');
    buffer
        .writeln('   • Nodos originales: ${result.metrics.originalNodeCount}');
    buffer.writeln(
        '   • Nodos optimizados: ${result.metrics.optimizedNodeCount}');
    buffer.writeln(
        '   • Reducción: ${result.metrics.sizeReductionPercent.toStringAsFixed(1)}%');
    buffer
        .writeln('   • Constantes plegadas: ${result.metrics.constantsFolded}');
    buffer.writeln(
        '   • Código muerto eliminado: ${result.metrics.deadCodeRemoved}');
    buffer.writeln(
        '   • Expresiones simplificadas: ${result.metrics.expressionsSimplified}');
    buffer.writeln(
        '   • Flujo de control optimizado: ${result.metrics.controlFlowOptimized}');
    buffer.writeln();

    // Pass details
    if (result.passResults.isNotEmpty) {
      buffer.writeln('🔄 PASADAS DE OPTIMIZACIÓN:');
      for (final pass in result.passResults) {
        buffer.writeln('   ${pass.passName} (${pass.timeMs}ms):');
        buffer.writeln('      Optimizaciones: ${pass.optimizationsApplied}');
        for (final change in pass.changes) {
          buffer.writeln('      • $change');
        }
      }
      buffer.writeln();
    }

    // Errors
    if (result.errors.isNotEmpty) {
      buffer.writeln('❌ ERRORES:');
      for (final error in result.errors) {
        buffer.writeln('   • ${error.message}');
      }
      buffer.writeln();
    }

    // Warnings
    if (result.warnings.isNotEmpty) {
      buffer.writeln('⚠️ ADVERTENCIAS:');
      for (final warning in result.warnings) {
        buffer.writeln('   • ${warning.message}');
      }
      buffer.writeln();
    }

    buffer
        .writeln('═══════════════════════════════════════════════════════════');

    return buffer.toString();
  }
}

// ============================================
// EXTENSION FOR EASY ACCESS
// ============================================

/// Extension to provide optimization from ProgramNode
extension ProgramNodeOptimization on ProgramNode {
  /// Optimize this AST
  OptimizationResult optimize({
    OptimizerConfig config = OptimizerConfig.defaults,
    SymbolTable? symbolTable,
  }) {
    final optimizer = DiagramCodeOptimizer(config: config);
    return optimizer.optimize(this, symbolTable: symbolTable);
  }
}
