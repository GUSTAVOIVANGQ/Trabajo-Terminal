part of '../code_optimizer.dart';

/// Simplificación algebraica de expresiones.
extension _OptimizerSimplification on DiagramCodeOptimizer {
  // ============================================
  // EXPRESSION SIMPLIFICATION
  // ============================================

  /// Apply algebraic simplification to expressions
  ProgramNode _applyExpressionSimplification(ProgramNode ast) {
    final optimizedNodes = ast.diagramNodes.map((node) {
      final optimizedStatements = node.statements.map((stmt) {
        return _simplifyExpressionsInStatement(stmt);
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

  /// Simplify expressions in a statement
  StatementNode _simplifyExpressionsInStatement(StatementNode stmt) {
    if (stmt is ExpressionStatementNode) {
      return ExpressionStatementNode(
        expression: _simplifyExpression(stmt.expression),
        position: stmt.position,
        nodeId: stmt.nodeId,
      );
    } else if (stmt is DeclarationStatementNode && stmt.initializer != null) {
      return DeclarationStatementNode(
        dataType: stmt.dataType,
        variableName: stmt.variableName,
        initializer: _simplifyExpression(stmt.initializer!),
        isArray: stmt.isArray,
        arraySize: stmt.arraySize,
        innerDimensions: stmt.innerDimensions,
        sizeExpressions: stmt.sizeExpressions,
        position: stmt.position,
        nodeId: stmt.nodeId,
      );
    } else if (stmt is IfStatementNode) {
      return IfStatementNode(
        condition: _simplifyExpression(stmt.condition),
        thenBranch: _simplifyExpressionsInStatement(stmt.thenBranch),
        elseBranch: stmt.elseBranch != null
            ? _simplifyExpressionsInStatement(stmt.elseBranch!)
            : null,
        position: stmt.position,
        nodeId: stmt.nodeId,
      );
    } else if (stmt is WhileStatementNode) {
      return WhileStatementNode(
        condition: _simplifyExpression(stmt.condition),
        body: _simplifyExpressionsInStatement(stmt.body),
        position: stmt.position,
        nodeId: stmt.nodeId,
      );
    } else if (stmt is ForStatementNode) {
      return ForStatementNode(
        initializer: stmt.initializer != null
            ? _simplifyExpression(stmt.initializer!)
            : null,
        condition: stmt.condition != null
            ? _simplifyExpression(stmt.condition!)
            : null,
        update: stmt.update != null ? _simplifyExpression(stmt.update!) : null,
        body: _simplifyExpressionsInStatement(stmt.body),
        position: stmt.position,
        nodeId: stmt.nodeId,
      );
    } else if (stmt is BlockStatementNode) {
      return BlockStatementNode(
        statements:
            stmt.statements.map(_simplifyExpressionsInStatement).toList(),
        position: stmt.position,
        nodeId: stmt.nodeId,
      );
    }
    return stmt;
  }

  /// Simplify an expression using algebraic identities
  ASTNode _simplifyExpression(ASTNode expr) {
    if (expr is BinaryExpressionNode) {
      final left = _simplifyExpression(expr.left);
      final right = _simplifyExpression(expr.right);

      // Try algebraic simplifications
      final simplified = _applyAlgebraicSimplification(
          left, expr.operator, right, expr.position);
      if (simplified != null) {
        _expressionsSimplified++;
        _changes.add(tr('Simplificado: {0} → {1}',
            [_nodeToString(expr), _nodeToString(simplified)]));
        return simplified;
      }

      if (left != expr.left || right != expr.right) {
        return BinaryExpressionNode(
          left: left,
          operator: expr.operator,
          right: right,
          position: expr.position,
          nodeId: expr.nodeId,
        );
      }
    } else if (expr is UnaryExpressionNode) {
      final operand = _simplifyExpression(expr.operand);

      // Double negation: --x → x
      if (expr.operator == UnaryOperator.negate &&
          operand is UnaryExpressionNode &&
          operand.operator == UnaryOperator.negate) {
        _expressionsSimplified++;
        _changes.add(tr('Simplificado: doble negación'));
        return operand.operand;
      }

      // Double not: !!x → x
      if (expr.operator == UnaryOperator.not &&
          operand is UnaryExpressionNode &&
          operand.operator == UnaryOperator.not) {
        _expressionsSimplified++;
        _changes.add(tr('Simplificado: doble negación lógica'));
        return operand.operand;
      }

      if (operand != expr.operand) {
        return UnaryExpressionNode(
          operator: expr.operator,
          operand: operand,
          position: expr.position,
          nodeId: expr.nodeId,
        );
      }
    } else if (expr is AssignmentExpressionNode) {
      final value = _simplifyExpression(expr.value);
      if (value != expr.value) {
        return AssignmentExpressionNode(
          target: expr.target,
          operator: expr.operator,
          value: value,
          position: expr.position,
          nodeId: expr.nodeId,
        );
      }
    }
    return expr;
  }

  /// Apply algebraic simplification rules
  ASTNode? _applyAlgebraicSimplification(
    ASTNode left,
    BinaryOperator op,
    ASTNode right,
    SourcePosition pos,
  ) {
    // x + 0 = x, 0 + x = x
    if (op == BinaryOperator.add) {
      if (_isZero(right)) return left;
      if (_isZero(left)) return right;
    }

    // x - 0 = x
    if (op == BinaryOperator.subtract) {
      if (_isZero(right)) return left;
      // x - x = 0 (when both are the same identifier)
      if (_areEqualIdentifiers(left, right)) {
        return IntegerLiteralNode(value: 0, position: pos);
      }
    }

    // x * 1 = x, 1 * x = x
    if (op == BinaryOperator.multiply) {
      if (_isOne(right)) return left;
      if (_isOne(left)) return right;
      // x * 0 = 0, 0 * x = 0
      if (_isZero(right) || _isZero(left)) {
        return IntegerLiteralNode(value: 0, position: pos);
      }
      // x * 2 = x + x (sometimes more efficient, but keep it simple)
    }

    // x / 1 = x
    if (op == BinaryOperator.divide) {
      if (_isOne(right)) return left;
      // x / x = 1 (when both are the same identifier, and not zero)
      if (_areEqualIdentifiers(left, right)) {
        return IntegerLiteralNode(value: 1, position: pos);
      }
    }

    // x % 1 = 0
    if (op == BinaryOperator.modulo && _isOne(right)) {
      return IntegerLiteralNode(value: 0, position: pos);
    }

    // x && true = x, true && x = x
    if (op == BinaryOperator.and) {
      if (_isTrue(right)) return left;
      if (_isTrue(left)) return right;
      // x && false = false, false && x = false
      if (_isFalse(right) || _isFalse(left)) {
        return BooleanLiteralNode(value: false, position: pos);
      }
    }

    // x || false = x, false || x = x
    if (op == BinaryOperator.or) {
      if (_isFalse(right)) return left;
      if (_isFalse(left)) return right;
      // x || true = true, true || x = true
      if (_isTrue(right) || _isTrue(left)) {
        return BooleanLiteralNode(value: true, position: pos);
      }
    }

    // x == x = true (for identifiers)
    if (op == BinaryOperator.equal && _areEqualIdentifiers(left, right)) {
      return BooleanLiteralNode(value: true, position: pos);
    }

    // x != x = false (for identifiers)
    if (op == BinaryOperator.notEqual && _areEqualIdentifiers(left, right)) {
      return BooleanLiteralNode(value: false, position: pos);
    }

    return null;
  }

  /// Check if node is zero
  bool _isZero(ASTNode node) {
    if (node is IntegerLiteralNode) return node.value == 0;
    if (node is FloatLiteralNode) return node.value == 0.0;
    return false;
  }

  /// Check if node is one
  bool _isOne(ASTNode node) {
    if (node is IntegerLiteralNode) return node.value == 1;
    if (node is FloatLiteralNode) return node.value == 1.0;
    return false;
  }

  /// Check if node is true
  bool _isTrue(ASTNode node) {
    return node is BooleanLiteralNode && node.value == true;
  }

  /// Check if node is false
  bool _isFalse(ASTNode node) {
    return node is BooleanLiteralNode && node.value == false;
  }

  /// Check if two nodes are equal identifiers
  bool _areEqualIdentifiers(ASTNode a, ASTNode b) {
    return a is IdentifierNode && b is IdentifierNode && a.name == b.name;
  }
}
