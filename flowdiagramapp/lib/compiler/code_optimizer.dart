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
import '../l10n/app_text.dart';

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
          passChanges
              .add(tr('Plegado de constantes: {0} expresiones', [folded]));
        }
      }

      // Dead code elimination
      if (config.deadCodeElimination) {
        final before = _deadCodeRemoved;
        currentAST = _applyDeadCodeElimination(currentAST);
        final removed = _deadCodeRemoved - before;
        passOptimizations += removed;
        if (removed > 0) {
          passChanges
              .add(tr('Código muerto eliminado: {0} bloques', [removed]));
        }
      }

      // Expression simplification
      if (config.expressionSimplification) {
        final before = _expressionsSimplified;
        currentAST = _applyExpressionSimplification(currentAST);
        final simplified = _expressionsSimplified - before;
        passOptimizations += simplified;
        if (simplified > 0) {
          passChanges.add(tr('Expresiones simplificadas: {0}', [simplified]));
        }
      }

      // Control flow optimization
      if (config.controlFlowOptimization) {
        final before = _controlFlowOptimized;
        currentAST = _applyControlFlowOptimization(currentAST);
        final optimized = _controlFlowOptimized - before;
        passOptimizations += optimized;
        if (optimized > 0) {
          passChanges.add(tr('Flujo de control optimizado: {0}', [optimized]));
        }
      }

      passStopwatch.stop();

      passResults.add(OptimizationPassResult(
        passName: tr('Pasada {0}', [pass + 1]),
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
    buffer.writeln(tr('              REPORTE DE OPTIMIZACIÓN'));
    buffer
        .writeln('═══════════════════════════════════════════════════════════');
    buffer.writeln();

    // Summary
    buffer.writeln(tr('📊 RESUMEN:'));
    buffer.writeln(tr('   Estado: {0}',
        [result.success ? tr('✅ EXITOSO') : tr('❌ CON ERRORES')]));
    buffer.writeln(
        tr('   Optimizaciones aplicadas: {0}', [result.totalOptimizations]));
    buffer.writeln(tr('   Tiempo total: {0}ms', [result.metrics.totalTimeMs]));
    buffer.writeln();

    // Metrics
    buffer.writeln(tr('📈 MÉTRICAS:'));
    buffer.writeln(
        tr('   • Nodos originales: {0}', [result.metrics.originalNodeCount]));
    buffer.writeln(
        tr('   • Nodos optimizados: {0}', [result.metrics.optimizedNodeCount]));
    buffer.writeln(tr('   • Reducción: {0}%',
        [result.metrics.sizeReductionPercent.toStringAsFixed(1)]));
    buffer.writeln(
        tr('   • Constantes plegadas: {0}', [result.metrics.constantsFolded]));
    buffer.writeln(tr(
        '   • Código muerto eliminado: {0}', [result.metrics.deadCodeRemoved]));
    buffer.writeln(tr('   • Expresiones simplificadas: {0}',
        [result.metrics.expressionsSimplified]));
    buffer.writeln(tr('   • Flujo de control optimizado: {0}',
        [result.metrics.controlFlowOptimized]));
    buffer.writeln();

    // Pass details
    if (result.passResults.isNotEmpty) {
      buffer.writeln(tr('🔄 PASADAS DE OPTIMIZACIÓN:'));
      for (final pass in result.passResults) {
        buffer.writeln('   ${pass.passName} (${pass.timeMs}ms):');
        buffer.writeln(
            tr('      Optimizaciones: {0}', [pass.optimizationsApplied]));
        for (final change in pass.changes) {
          buffer.writeln('      • $change');
        }
      }
      buffer.writeln();
    }

    // Errors
    if (result.errors.isNotEmpty) {
      buffer.writeln(tr('❌ ERRORES:'));
      for (final error in result.errors) {
        buffer.writeln('   • ${error.message}');
      }
      buffer.writeln();
    }

    // Warnings
    if (result.warnings.isNotEmpty) {
      buffer.writeln(tr('⚠️ ADVERTENCIAS:'));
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
