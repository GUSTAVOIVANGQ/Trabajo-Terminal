part of '../code_optimizer.dart';

/// Plegado de constantes: evalúa expresiones constantes en tiempo de compilación.
extension _OptimizerConstantFolding on DiagramCodeOptimizer {
  // ============================================
  // CONSTANT FOLDING
  // ============================================

  /// Apply constant folding optimization
  /// Evaluates constant expressions at compile time
  ProgramNode _applyConstantFolding(ProgramNode ast) {
    final optimizedNodes = ast.diagramNodes.map((node) {
      final optimizedStatements = node.statements.map((stmt) {
        return _foldConstantsInStatement(stmt);
      }).toList();

      return DiagramASTNode(
        diagramNodeId: node.diagramNodeId,
        nodeType: node.nodeType,
        statements: optimizedStatements,
        position: node.position,
      );
    }).toList();

    final optimizedDeclarations = ast.globalDeclarations.map((decl) {
      if (decl.initializer != null) {
        final optimizedInit = _foldConstantsInExpression(decl.initializer!);
        if (optimizedInit != decl.initializer) {
          return DeclarationStatementNode(
            dataType: decl.dataType,
            variableName: decl.variableName,
            initializer: optimizedInit,
            isArray: decl.isArray,
            arraySize: decl.arraySize,
            innerDimensions: decl.innerDimensions,
            sizeExpressions: decl.sizeExpressions,
            position: decl.position,
            nodeId: decl.nodeId,
          );
        }
      }
      return decl;
    }).toList();

    return ProgramNode(
      diagramNodes: optimizedNodes,
      globalDeclarations: optimizedDeclarations,
      position: ast.position,
    );
  }

  /// Fold constants in a statement
  StatementNode _foldConstantsInStatement(StatementNode stmt) {
    if (stmt is ExpressionStatementNode) {
      return ExpressionStatementNode(
        expression: _foldConstantsInExpression(stmt.expression),
        position: stmt.position,
        nodeId: stmt.nodeId,
      );
    } else if (stmt is DeclarationStatementNode && stmt.initializer != null) {
      return DeclarationStatementNode(
        dataType: stmt.dataType,
        variableName: stmt.variableName,
        initializer: _foldConstantsInExpression(stmt.initializer!),
        isArray: stmt.isArray,
        arraySize: stmt.arraySize,
        innerDimensions: stmt.innerDimensions,
        sizeExpressions: stmt.sizeExpressions,
        position: stmt.position,
        nodeId: stmt.nodeId,
      );
    } else if (stmt is IfStatementNode) {
      return IfStatementNode(
        condition: _foldConstantsInExpression(stmt.condition),
        thenBranch: _foldConstantsInStatement(stmt.thenBranch),
        elseBranch: stmt.elseBranch != null
            ? _foldConstantsInStatement(stmt.elseBranch!)
            : null,
        position: stmt.position,
        nodeId: stmt.nodeId,
      );
    } else if (stmt is WhileStatementNode) {
      return WhileStatementNode(
        condition: _foldConstantsInExpression(stmt.condition),
        body: _foldConstantsInStatement(stmt.body),
        position: stmt.position,
        nodeId: stmt.nodeId,
      );
    } else if (stmt is ForStatementNode) {
      return ForStatementNode(
        initializer: stmt.initializer != null
            ? _foldConstantsInExpression(stmt.initializer!)
            : null,
        condition: stmt.condition != null
            ? _foldConstantsInExpression(stmt.condition!)
            : null,
        update: stmt.update != null
            ? _foldConstantsInExpression(stmt.update!)
            : null,
        body: _foldConstantsInStatement(stmt.body),
        position: stmt.position,
        nodeId: stmt.nodeId,
      );
    } else if (stmt is BlockStatementNode) {
      return BlockStatementNode(
        statements: stmt.statements.map(_foldConstantsInStatement).toList(),
        position: stmt.position,
        nodeId: stmt.nodeId,
      );
    } else if (stmt is OutputStatementNode) {
      return OutputStatementNode(
        expressions: stmt.expressions.map(_foldConstantsInExpression).toList(),
        formatString: stmt.formatString,
        position: stmt.position,
        nodeId: stmt.nodeId,
      );
    }
    return stmt;
  }

  /// Fold constants in an expression
  ASTNode _foldConstantsInExpression(ASTNode expr) {
    if (expr is BinaryExpressionNode) {
      final left = _foldConstantsInExpression(expr.left);
      final right = _foldConstantsInExpression(expr.right);

      // Try to evaluate if both operands are constants
      final result =
          _tryEvaluateBinary(left, expr.operator, right, expr.position);
      if (result != null) {
        _constantsFolded++;
        _changes.add(tr('Plegado: {0} → {1}',
            [_nodeToString(expr), _nodeToString(result)]));
        return result;
      }

      // Return potentially simplified expression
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
      final operand = _foldConstantsInExpression(expr.operand);

      // Try to evaluate if operand is constant
      final result = _tryEvaluateUnary(expr.operator, operand, expr.position);
      if (result != null) {
        _constantsFolded++;
        _changes.add(tr('Plegado: {0} → {1}',
            [_nodeToString(expr), _nodeToString(result)]));
        return result;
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
      final value = _foldConstantsInExpression(expr.value);
      if (value != expr.value) {
        return AssignmentExpressionNode(
          target: expr.target,
          operator: expr.operator,
          value: value,
          position: expr.position,
          nodeId: expr.nodeId,
        );
      }
    } else if (expr is FunctionCallNode) {
      final optimizedArgs =
          expr.arguments.map(_foldConstantsInExpression).toList();
      if (!_listEquals(optimizedArgs, expr.arguments)) {
        return FunctionCallNode(
          functionName: expr.functionName,
          arguments: optimizedArgs,
          position: expr.position,
          nodeId: expr.nodeId,
        );
      }
    } else if (expr is ConditionalExpressionNode) {
      final condition = _foldConstantsInExpression(expr.condition);
      final trueExpr = _foldConstantsInExpression(expr.trueExpression);
      final falseExpr = _foldConstantsInExpression(expr.falseExpression);

      // If condition is constant, return the appropriate branch
      if (condition is BooleanLiteralNode) {
        _constantsFolded++;
        return condition.value ? trueExpr : falseExpr;
      }

      if (condition != expr.condition ||
          trueExpr != expr.trueExpression ||
          falseExpr != expr.falseExpression) {
        return ConditionalExpressionNode(
          condition: condition,
          trueExpression: trueExpr,
          falseExpression: falseExpr,
          position: expr.position,
          nodeId: expr.nodeId,
        );
      }
    }
    return expr;
  }

  /// Try to evaluate a binary operation on constants
  ASTNode? _tryEvaluateBinary(
      ASTNode left, BinaryOperator op, ASTNode right, SourcePosition pos) {
    // Integer operations
    if (left is IntegerLiteralNode && right is IntegerLiteralNode) {
      final result = _evaluateIntBinary(left.value, op, right.value);
      if (result != null) {
        if (result is int) {
          return IntegerLiteralNode(value: result, position: pos);
        } else if (result is bool) {
          return BooleanLiteralNode(value: result, position: pos);
        }
      }
    }

    // Float operations
    if ((left is FloatLiteralNode || left is IntegerLiteralNode) &&
        (right is FloatLiteralNode || right is IntegerLiteralNode)) {
      final leftVal = left is FloatLiteralNode
          ? left.value
          : (left as IntegerLiteralNode).value.toDouble();
      final rightVal = right is FloatLiteralNode
          ? right.value
          : (right as IntegerLiteralNode).value.toDouble();

      final result = _evaluateFloatBinary(leftVal, op, rightVal);
      if (result != null) {
        if (result is double) {
          return FloatLiteralNode(value: result, position: pos);
        } else if (result is bool) {
          return BooleanLiteralNode(value: result, position: pos);
        }
      }
    }

    // Boolean operations
    if (left is BooleanLiteralNode && right is BooleanLiteralNode) {
      final result = _evaluateBoolBinary(left.value, op, right.value);
      if (result != null) {
        return BooleanLiteralNode(value: result, position: pos);
      }
    }

    // String concatenation
    if (left is StringLiteralNode &&
        right is StringLiteralNode &&
        op == BinaryOperator.add) {
      return StringLiteralNode(value: left.value + right.value, position: pos);
    }

    return null;
  }

  /// Evaluate integer binary operation
  dynamic _evaluateIntBinary(int left, BinaryOperator op, int right) {
    switch (op) {
      case BinaryOperator.add:
        return left + right;
      case BinaryOperator.subtract:
        return left - right;
      case BinaryOperator.multiply:
        return left * right;
      case BinaryOperator.divide:
        if (right == 0) return null; // Avoid division by zero
        return left ~/ right;
      case BinaryOperator.modulo:
        if (right == 0) return null;
        return left % right;
      case BinaryOperator.equal:
        return left == right;
      case BinaryOperator.notEqual:
        return left != right;
      case BinaryOperator.less:
        return left < right;
      case BinaryOperator.lessEqual:
        return left <= right;
      case BinaryOperator.greater:
        return left > right;
      case BinaryOperator.greaterEqual:
        return left >= right;
      case BinaryOperator.bitAnd:
        return left & right;
      case BinaryOperator.bitOr:
        return left | right;
      case BinaryOperator.bitXor:
        return left ^ right;
      case BinaryOperator.shiftLeft:
        return left << right;
      case BinaryOperator.shiftRight:
        return left >> right;
      default:
        return null;
    }
  }

  /// Evaluate float binary operation
  dynamic _evaluateFloatBinary(double left, BinaryOperator op, double right) {
    switch (op) {
      case BinaryOperator.add:
        return left + right;
      case BinaryOperator.subtract:
        return left - right;
      case BinaryOperator.multiply:
        return left * right;
      case BinaryOperator.divide:
        if (right == 0) return null;
        return left / right;
      case BinaryOperator.equal:
        return left == right;
      case BinaryOperator.notEqual:
        return left != right;
      case BinaryOperator.less:
        return left < right;
      case BinaryOperator.lessEqual:
        return left <= right;
      case BinaryOperator.greater:
        return left > right;
      case BinaryOperator.greaterEqual:
        return left >= right;
      default:
        return null;
    }
  }

  /// Evaluate boolean binary operation
  bool? _evaluateBoolBinary(bool left, BinaryOperator op, bool right) {
    switch (op) {
      case BinaryOperator.and:
        return left && right;
      case BinaryOperator.or:
        return left || right;
      case BinaryOperator.equal:
        return left == right;
      case BinaryOperator.notEqual:
        return left != right;
      default:
        return null;
    }
  }

  /// Try to evaluate a unary operation on a constant
  ASTNode? _tryEvaluateUnary(
      UnaryOperator op, ASTNode operand, SourcePosition pos) {
    if (operand is IntegerLiteralNode) {
      switch (op) {
        case UnaryOperator.negate:
          return IntegerLiteralNode(value: -operand.value, position: pos);
        case UnaryOperator.bitNot:
          return IntegerLiteralNode(value: ~operand.value, position: pos);
        default:
          break;
      }
    } else if (operand is FloatLiteralNode && op == UnaryOperator.negate) {
      return FloatLiteralNode(value: -operand.value, position: pos);
    } else if (operand is BooleanLiteralNode && op == UnaryOperator.not) {
      return BooleanLiteralNode(value: !operand.value, position: pos);
    }
    return null;
  }
}
