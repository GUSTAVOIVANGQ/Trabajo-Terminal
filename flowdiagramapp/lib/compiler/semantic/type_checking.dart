part of '../semantic_analyzer.dart';

/// Verificaciones semánticas: variables declaradas, división entre cero,
/// compatibilidad de tipos, índices de arreglos y variables sin usar.
extension _SemanticTypeChecking on DiagramSemanticAnalyzer {
  // ============================================
  // VALIDATION HELPERS
  // ============================================

  /// Extract identifier names from tokens
  List<String> _extractIdentifiers(List<Token> tokens) {
    return tokens
        .where((t) => t.type == TokenType.identifier)
        .map((t) => t.lexeme)
        .toList();
  }

  /// Check if variable is declared
  void _checkVariableDeclared(String name, String nodeId) {
    if (!_symbolTable.symbolExists(name)) {
      _errors.add(SemanticError.undeclaredVariable(SymbolTable.variableOf(name),
          nodeId: nodeId));
    }
  }

  /// Check for division by zero
  void _checkDivisionByZero(
    List<Token> tokens,
    String nodeId,
    List<CompilerError> errors,
  ) {
    for (int i = 0; i < tokens.length - 1; i++) {
      if (tokens[i].type == TokenType.opDivide ||
          tokens[i].type == TokenType.opModulo) {
        // Look for the operand, skipping over parentheses
        int j = i + 1;
        while (j < tokens.length && tokens[j].type == TokenType.leftParen) {
          j++;
        }
        if (j < tokens.length) {
          final nextToken = tokens[j];
          if (nextToken.type == TokenType.integerLiteral ||
              nextToken.type == TokenType.floatLiteral) {
            final value = num.tryParse(nextToken.lexeme);
            if (value != null && value == 0) {
              errors.add(SemanticError.divisionByZero(nodeId: nodeId));
            }
          }
        }
      }
    }
  }

  /// Check operation types
  void _checkOperationTypes(
    List<Token> tokens,
    String nodeId,
    List<CompilerError> warnings,
  ) {
    // Find assignment
    int assignIdx = -1;
    for (int i = 0; i < tokens.length; i++) {
      if (tokens[i].type == TokenType.opAssign) {
        assignIdx = i;
        break;
      }
    }

    if (assignIdx > 0 && assignIdx < tokens.length - 1) {
      final targetToken = tokens[assignIdx - 1];
      if (targetToken.type == TokenType.identifier) {
        final targetType = _variableTypes[targetToken.lexeme];
        if (targetType != null) {
          // Infer expression type
          final exprType = _inferExpressionType(tokens.sublist(assignIdx + 1));

          if (exprType != null && !_areTypesCompatible(targetType, exprType)) {
            warnings.add(SemanticError.typeMismatch(
              expected: targetType,
              actual: exprType,
              nodeId: nodeId,
            ));
          }
        }
      }
    }
  }

  /// Check binary operation types
  void _checkBinaryOperation(BinaryExpressionNode expr, String nodeId) {
    final leftType = _getExpressionType(expr.left);
    final rightType = _getExpressionType(expr.right);

    if (leftType == null || rightType == null) return;

    // Check operator compatibility
    final op = expr.operator;

    // Check for division by zero
    if (op == BinaryOperator.divide || op == BinaryOperator.modulo) {
      if (expr.right is IntegerLiteralNode) {
        if ((expr.right as IntegerLiteralNode).value == 0) {
          _errors.add(SemanticError.divisionByZero(nodeId: nodeId));
        }
      } else if (expr.right is FloatLiteralNode) {
        if ((expr.right as FloatLiteralNode).value == 0.0) {
          _errors.add(SemanticError.divisionByZero(nodeId: nodeId));
        }
      }
    }

    // Arithmetic operators need numeric types
    if (_isArithmeticOperator(op)) {
      if (!leftType.isArithmetic || !rightType.isArithmetic) {
        _warnings.add(SemanticError.invalidOperation(
          op.symbol,
          leftType,
          rightType,
          nodeId: nodeId,
        ));
      }
    }

    // Logical operators need boolean types
    if (_isLogicalOperator(op)) {
      if (leftType != DataType.boolean || rightType != DataType.boolean) {
        _warnings.add(SemanticError.invalidOperation(
          op.symbol,
          leftType,
          rightType,
          nodeId: nodeId,
        ));
      }
    }
  }

  /// Check assignment types
  void _checkAssignmentTypes(AssignmentExpressionNode expr, String nodeId) {
    if (expr.target is! IdentifierNode) return;

    final targetName = (expr.target as IdentifierNode).name;
    final targetType = _variableTypes[targetName];
    final valueType = _getExpressionType(expr.value);

    if (targetType != null && valueType != null) {
      if (!_areTypesCompatible(targetType, valueType)) {
        _warnings.add(SemanticError.typeMismatch(
          expected: targetType,
          actual: valueType,
          nodeId: nodeId,
        ));
      }
    }
  }

  /// Check array index
  void _checkArrayIndex(ASTNode indexExpr, String nodeId) {
    final indexType = _getExpressionType(indexExpr);
    if (indexType != null && indexType != DataType.integer) {
      _warnings.add(CompilerError.semantic(
        code: CompilerErrorCode.invalidArrayIndex,
        message: tr(
            'El índice del arreglo debe ser de tipo entero, pero es {0}',
            [indexType.cRepresentation]),
        location: SourceLocation(nodeId: nodeId),
      ));
    }
  }

  /// Check unused variables
  void _checkUnusedVariables() {
    for (final symbol in _symbolTable.allSymbols) {
      if (!symbol.isUsed && symbol.category == SymbolCategory.variable) {
        _warnings.add(SemanticError.unusedVariable(
          symbol.name,
          nodeId: symbol.declaringNodeId,
        ));
      }
    }
  }

  // ============================================
  // TYPE INFERENCE
  // ============================================

  /// Get the type of an expression, or null if it is not known here.
  ///
  /// Los campos de las estructuras se comprueban al generar el código.
  DataType? _getExpressionType(ASTNode expr) {
    final type = _typeOfExpression(expr);
    return type == DataType.struct_ ? null : type;
  }

  DataType? _typeOfExpression(ASTNode expr) {
    if (expr is IntegerLiteralNode) {
      return DataType.integer;
    } else if (expr is FloatLiteralNode) {
      return DataType.float;
    } else if (expr is StringLiteralNode) {
      return DataType.string;
    } else if (expr is CharLiteralNode) {
      return DataType.char;
    } else if (expr is BooleanLiteralNode) {
      return DataType.boolean;
    } else if (expr is IdentifierNode) {
      return _variableTypes[expr.name];
    } else if (expr is BinaryExpressionNode) {
      return _getBinaryExpressionType(expr);
    } else if (expr is UnaryExpressionNode) {
      return _getExpressionType(expr.operand);
    } else if (expr is FunctionCallNode) {
      return _functionReturnTypes[expr.functionName];
    } else if (expr is ArrayAccessNode) {
      // m[i][j] es el acceso [j] a la fila m[i]
      ASTNode array = expr.array;
      while (array is ArrayAccessNode) {
        array = array.array;
      }
      if (array is IdentifierNode) {
        final arrayName = array.name;
        return _arrayElementTypes[arrayName] ?? _variableTypes[arrayName];
      }
    }
    return null;
  }

  /// Get type of binary expression
  DataType? _getBinaryExpressionType(BinaryExpressionNode expr) {
    final leftType = _getExpressionType(expr.left);
    final rightType = _getExpressionType(expr.right);

    if (leftType == null || rightType == null) return null;

    // Comparison operators return boolean
    if (_isComparisonOperator(expr.operator)) {
      return DataType.boolean;
    }

    // Logical operators return boolean
    if (_isLogicalOperator(expr.operator)) {
      return DataType.boolean;
    }

    // Arithmetic operators - type promotion
    if (_isArithmeticOperator(expr.operator)) {
      return _promoteTypes(leftType, rightType);
    }

    return leftType;
  }

  /// Infer expression type from tokens
  DataType? _inferExpressionType(List<Token> tokens) {
    if (tokens.isEmpty) return null;

    // Look for the dominant type
    bool hasFloat = false;
    bool hasString = false;
    DataType? identifierType;

    for (final token in tokens) {
      switch (token.type) {
        case TokenType.floatLiteral:
          hasFloat = true;
          break;
        case TokenType.stringLiteral:
          hasString = true;
          break;
        case TokenType.identifier:
          identifierType = _variableTypes[token.lexeme];
          if (identifierType == DataType.float ||
              identifierType == DataType.double_) {
            hasFloat = true;
          }
          break;
        default:
          break;
      }
    }

    if (hasString) return DataType.string;
    if (hasFloat) return DataType.float;
    if (identifierType != null) return identifierType;
    return DataType.integer;
  }

  /// Check if types are compatible
  bool _areTypesCompatible(DataType target, DataType source) {
    if (target == source) return true;

    // Numeric promotions
    if (target.isNumeric && source.isNumeric) {
      return true;
    }

    // Char can be assigned to int
    if (target == DataType.integer && source == DataType.char) {
      return true;
    }

    return false;
  }

  /// Promote types for arithmetic operations
  DataType _promoteTypes(DataType left, DataType right) {
    if (left == DataType.double_ || right == DataType.double_) {
      return DataType.double_;
    }
    if (left == DataType.float || right == DataType.float) {
      return DataType.float;
    }
    return DataType.integer;
  }

  /// Check if operator is arithmetic
  bool _isArithmeticOperator(BinaryOperator op) {
    return op == BinaryOperator.add ||
        op == BinaryOperator.subtract ||
        op == BinaryOperator.multiply ||
        op == BinaryOperator.divide ||
        op == BinaryOperator.modulo;
  }

  /// Check if operator is comparison
  bool _isComparisonOperator(BinaryOperator op) {
    return op == BinaryOperator.equal ||
        op == BinaryOperator.notEqual ||
        op == BinaryOperator.less ||
        op == BinaryOperator.lessEqual ||
        op == BinaryOperator.greater ||
        op == BinaryOperator.greaterEqual;
  }

  /// Check if operator is logical
  bool _isLogicalOperator(BinaryOperator op) {
    return op == BinaryOperator.and || op == BinaryOperator.or;
  }
}
