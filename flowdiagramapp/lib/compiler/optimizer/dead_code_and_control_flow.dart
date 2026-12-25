part of '../code_optimizer.dart';

/// Eliminación de código muerto y optimización del flujo de control.
extension _OptimizerDeadCode on DiagramCodeOptimizer {
  // ============================================
  // DEAD CODE ELIMINATION
  // ============================================

  /// Apply dead code elimination
  ProgramNode _applyDeadCodeElimination(ProgramNode ast) {
    final optimizedNodes = ast.diagramNodes.map((node) {
      final optimizedStatements = <StatementNode>[];

      for (final stmt in node.statements) {
        final optimized = _eliminateDeadCodeInStatement(stmt);
        if (optimized != null) {
          optimizedStatements.add(optimized);
        }
      }

      return DiagramASTNode(
        diagramNodeId: node.diagramNodeId,
        nodeType: node.nodeType,
        statements: optimizedStatements,
        position: node.position,
      );
    }).toList();

    return ProgramNode(
      diagramNodes: optimizedNodes,
      globalDeclarations: ast.globalDeclarations,
      position: ast.position,
    );
  }

  /// Eliminate dead code in a statement
  /// Returns null if the entire statement should be removed
  StatementNode? _eliminateDeadCodeInStatement(StatementNode stmt) {
    if (stmt is IfStatementNode) {
      // If condition is always true, keep only then branch
      if (stmt.condition is BooleanLiteralNode) {
        final boolCondition = stmt.condition as BooleanLiteralNode;
        _deadCodeRemoved++;
        _changes.add(tr('Eliminado: if con condición constante {0}',
            [boolCondition.value]));

        if (boolCondition.value) {
          return _eliminateDeadCodeInStatement(stmt.thenBranch);
        } else {
          if (stmt.elseBranch != null) {
            return _eliminateDeadCodeInStatement(stmt.elseBranch!);
          }
          return null; // Remove entire if statement
        }
      }

      // Recursively optimize branches
      final optimizedThen = _eliminateDeadCodeInStatement(stmt.thenBranch);
      final optimizedElse = stmt.elseBranch != null
          ? _eliminateDeadCodeInStatement(stmt.elseBranch!)
          : null;

      if (optimizedThen == null && optimizedElse == null) {
        _deadCodeRemoved++;
        return null;
      }

      return IfStatementNode(
        condition: stmt.condition,
        thenBranch: optimizedThen ?? _createEmptyBlock(stmt.position),
        elseBranch: optimizedElse,
        position: stmt.position,
        nodeId: stmt.nodeId,
      );
    } else if (stmt is WhileStatementNode) {
      // If condition is always false, remove the loop
      if (stmt.condition is BooleanLiteralNode) {
        final boolCondition = stmt.condition as BooleanLiteralNode;
        if (!boolCondition.value) {
          _deadCodeRemoved++;
          _changes.add(tr('Eliminado: while con condición siempre falsa'));
          return null;
        }
      }

      final optimizedBody = _eliminateDeadCodeInStatement(stmt.body);
      if (optimizedBody == null) {
        return WhileStatementNode(
          condition: stmt.condition,
          body: _createEmptyBlock(stmt.position),
          position: stmt.position,
          nodeId: stmt.nodeId,
        );
      }

      return WhileStatementNode(
        condition: stmt.condition,
        body: optimizedBody,
        position: stmt.position,
        nodeId: stmt.nodeId,
      );
    } else if (stmt is ForStatementNode) {
      // If condition is always false, remove the loop
      if (stmt.condition is BooleanLiteralNode) {
        final boolCondition = stmt.condition as BooleanLiteralNode;
        if (!boolCondition.value) {
          _deadCodeRemoved++;
          _changes.add(tr('Eliminado: for con condición siempre falsa'));
          // Still execute initializer if it has side effects
          if (stmt.initializer != null) {
            return ExpressionStatementNode(
              expression: stmt.initializer!,
              position: stmt.position,
              nodeId: stmt.nodeId,
            );
          }
          return null;
        }
      }

      final optimizedBody = _eliminateDeadCodeInStatement(stmt.body);
      return ForStatementNode(
        initializer: stmt.initializer,
        condition: stmt.condition,
        update: stmt.update,
        body: optimizedBody ?? _createEmptyBlock(stmt.position),
        position: stmt.position,
        nodeId: stmt.nodeId,
      );
    } else if (stmt is BlockStatementNode) {
      final optimizedStatements = <StatementNode>[];
      bool foundReturn = false;

      for (final s in stmt.statements) {
        if (foundReturn) {
          _deadCodeRemoved++;
          _changes.add(tr('Eliminado: código después de return'));
          continue;
        }

        final optimized = _eliminateDeadCodeInStatement(s);
        if (optimized != null) {
          optimizedStatements.add(optimized);
        }

        if (s is ReturnStatementNode ||
            s is BreakStatementNode ||
            s is ContinueStatementNode) {
          foundReturn = true;
        }
      }

      if (optimizedStatements.isEmpty) {
        return null;
      }

      return BlockStatementNode(
        statements: optimizedStatements,
        position: stmt.position,
        nodeId: stmt.nodeId,
      );
    }

    return stmt;
  }

  /// Create an empty block statement
  BlockStatementNode _createEmptyBlock(SourcePosition pos) {
    return BlockStatementNode(statements: const [], position: pos);
  }

  // ============================================
  // CONTROL FLOW OPTIMIZATION
  // ============================================

  /// Apply control flow optimization
  ProgramNode _applyControlFlowOptimization(ProgramNode ast) {
    final optimizedNodes = ast.diagramNodes.map((node) {
      final optimizedStatements = node.statements.map((stmt) {
        return _optimizeControlFlowInStatement(stmt);
      }).toList();

      return DiagramASTNode(
        diagramNodeId: node.diagramNodeId,
        nodeType: node.nodeType,
        statements: optimizedStatements,
        position: node.position,
      );
    }).toList();

    return ProgramNode(
      diagramNodes: optimizedNodes,
      globalDeclarations: ast.globalDeclarations,
      position: ast.position,
    );
  }

  /// Optimize control flow in a statement
  StatementNode _optimizeControlFlowInStatement(StatementNode stmt) {
    if (stmt is IfStatementNode) {
      // Optimize nested if-else into else-if chain when appropriate
      if (stmt.elseBranch is IfStatementNode) {
        // Already an if-else chain, recursively optimize
        final optimizedThen = _optimizeControlFlowInStatement(stmt.thenBranch);
        final optimizedElse = _optimizeControlFlowInStatement(stmt.elseBranch!);

        return IfStatementNode(
          condition: stmt.condition,
          thenBranch: optimizedThen,
          elseBranch: optimizedElse,
          position: stmt.position,
          nodeId: stmt.nodeId,
        );
      }

      // Remove empty else branch
      if (stmt.elseBranch is BlockStatementNode) {
        final elseBlock = stmt.elseBranch as BlockStatementNode;
        if (elseBlock.statements.isEmpty) {
          _controlFlowOptimized++;
          _changes.add(tr('Eliminado: else vacío'));
          return IfStatementNode(
            condition: stmt.condition,
            thenBranch: _optimizeControlFlowInStatement(stmt.thenBranch),
            elseBranch: null,
            position: stmt.position,
            nodeId: stmt.nodeId,
          );
        }
      }

      return IfStatementNode(
        condition: stmt.condition,
        thenBranch: _optimizeControlFlowInStatement(stmt.thenBranch),
        elseBranch: stmt.elseBranch != null
            ? _optimizeControlFlowInStatement(stmt.elseBranch!)
            : null,
        position: stmt.position,
        nodeId: stmt.nodeId,
      );
    } else if (stmt is WhileStatementNode) {
      return WhileStatementNode(
        condition: stmt.condition,
        body: _optimizeControlFlowInStatement(stmt.body),
        position: stmt.position,
        nodeId: stmt.nodeId,
      );
    } else if (stmt is ForStatementNode) {
      return ForStatementNode(
        initializer: stmt.initializer,
        condition: stmt.condition,
        update: stmt.update,
        body: _optimizeControlFlowInStatement(stmt.body),
        position: stmt.position,
        nodeId: stmt.nodeId,
      );
    } else if (stmt is BlockStatementNode) {
      // Flatten single-statement blocks
      final optimizedStatements =
          stmt.statements.map(_optimizeControlFlowInStatement).toList();

      // Remove empty statements and flatten nested single-statement blocks
      final flattened = <StatementNode>[];
      for (final s in optimizedStatements) {
        if (s is BlockStatementNode && s.statements.length == 1) {
          flattened.add(s.statements.first);
          _controlFlowOptimized++;
        } else if (s is BlockStatementNode && s.statements.isEmpty) {
          _controlFlowOptimized++;
          // Skip empty blocks
        } else {
          flattened.add(s);
        }
      }

      return BlockStatementNode(
        statements: flattened,
        position: stmt.position,
        nodeId: stmt.nodeId,
      );
    }

    return stmt;
  }
}
