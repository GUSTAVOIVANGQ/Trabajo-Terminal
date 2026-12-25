part of '../syntax_analyzer.dart';

/// Análisis de expresiones por descenso recursivo, de menor a mayor precedencia.
extension _SyntaxExpressionParsing on DiagramSyntaxAnalyzer {
  // ============================================
  // EXPRESSION PARSING (Recursive Descent)
  // ============================================

  /// Parse an expression
  ASTNode? _parseExpression() {
    return _parseAssignment();
  }

  /// Parse assignment expression
  ASTNode? _parseAssignment() {
    final expr = _parseConditional();

    if (_checkAssignment()) {
      final op = AssignmentOperatorExtension.fromTokenType(_advance().type);
      final value = _parseAssignment();

      if (op != null && value != null && expr != null) {
        return AssignmentExpressionNode(
          target: expr,
          operator: op,
          value: value,
          position: _getPosition(),
          nodeId: _currentNodeId,
        );
      }
    }

    return expr;
  }

  bool _checkAssignment() {
    return _check(TokenType.opAssign) ||
        _check(TokenType.opPlusAssign) ||
        _check(TokenType.opMinusAssign) ||
        _check(TokenType.opMultiplyAssign) ||
        _check(TokenType.opDivideAssign) ||
        _check(TokenType.opModuloAssign);
  }

  /// Parse conditional (ternary) expression
  ASTNode? _parseConditional() {
    var expr = _parseOr();

    if (_match([TokenType.questionMark])) {
      final trueExpr = _parseExpression();
      if (!_match([TokenType.colon])) {
        _addError(
          CompilerErrorCode.missingToken,
          tr('Se esperaba ":"'),
          _getPosition(),
        );
      }
      final falseExpr = _parseConditional();

      if (expr != null && trueExpr != null && falseExpr != null) {
        expr = ConditionalExpressionNode(
          condition: expr,
          trueExpression: trueExpr,
          falseExpression: falseExpr,
          position: _getPosition(),
          nodeId: _currentNodeId,
        );
      }
    }

    return expr;
  }

  /// Parse logical OR expression
  ASTNode? _parseOr() {
    var expr = _parseAnd();

    while (_match([TokenType.opOr])) {
      final right = _parseAnd();
      if (right == null) {
        _addError(
          CompilerErrorCode.invalidExpression,
          tr('Falta el operando derecho'),
          _getPosition(),
        );
      } else if (expr != null) {
        expr = BinaryExpressionNode(
          left: expr,
          operator: BinaryOperator.or,
          right: right,
          position: _getPosition(),
          nodeId: _currentNodeId,
        );
      }
    }

    return expr;
  }

  /// Parse logical AND expression
  ASTNode? _parseAnd() {
    var expr = _parseBitOr();

    while (_match([TokenType.opAnd])) {
      final right = _parseBitOr();
      if (right == null) {
        _addError(
          CompilerErrorCode.invalidExpression,
          tr('Falta el operando derecho'),
          _getPosition(),
        );
      } else if (expr != null) {
        expr = BinaryExpressionNode(
          left: expr,
          operator: BinaryOperator.and,
          right: right,
          position: _getPosition(),
          nodeId: _currentNodeId,
        );
      }
    }

    return expr;
  }

  /// Parse bitwise OR expression
  ASTNode? _parseBitOr() {
    var expr = _parseBitXor();

    while (_match([TokenType.opBitOr])) {
      final right = _parseBitXor();
      if (right == null) {
        _addError(
          CompilerErrorCode.invalidExpression,
          tr('Falta el operando derecho'),
          _getPosition(),
        );
      } else if (expr != null) {
        expr = BinaryExpressionNode(
          left: expr,
          operator: BinaryOperator.bitOr,
          right: right,
          position: _getPosition(),
          nodeId: _currentNodeId,
        );
      }
    }

    return expr;
  }

  /// Parse bitwise XOR expression
  ASTNode? _parseBitXor() {
    var expr = _parseBitAnd();

    while (_match([TokenType.opBitXor])) {
      final right = _parseBitAnd();
      if (right == null) {
        _addError(
          CompilerErrorCode.invalidExpression,
          tr('Falta el operando derecho'),
          _getPosition(),
        );
      } else if (expr != null) {
        expr = BinaryExpressionNode(
          left: expr,
          operator: BinaryOperator.bitXor,
          right: right,
          position: _getPosition(),
          nodeId: _currentNodeId,
        );
      }
    }

    return expr;
  }

  /// Parse bitwise AND expression
  ASTNode? _parseBitAnd() {
    var expr = _parseEquality();

    while (_match([TokenType.opBitAnd])) {
      final right = _parseEquality();
      if (right == null) {
        _addError(
          CompilerErrorCode.invalidExpression,
          tr('Falta el operando derecho'),
          _getPosition(),
        );
      } else if (expr != null) {
        expr = BinaryExpressionNode(
          left: expr,
          operator: BinaryOperator.bitAnd,
          right: right,
          position: _getPosition(),
          nodeId: _currentNodeId,
        );
      }
    }

    return expr;
  }

  /// Parse equality expression
  ASTNode? _parseEquality() {
    var expr = _parseComparison();

    while (_match([TokenType.opEqual, TokenType.opNotEqual])) {
      final op = _previous().type == TokenType.opEqual
          ? BinaryOperator.equal
          : BinaryOperator.notEqual;
      final right = _parseComparison();
      if (right == null) {
        _addError(
          CompilerErrorCode.invalidExpression,
          tr('Falta el operando derecho'),
          _getPosition(),
        );
      } else if (expr != null) {
        expr = BinaryExpressionNode(
          left: expr,
          operator: op,
          right: right,
          position: _getPosition(),
          nodeId: _currentNodeId,
        );
      }
    }

    return expr;
  }

  /// Parse comparison expression
  ASTNode? _parseComparison() {
    var expr = _parseShift();

    while (_match([
      TokenType.opLess,
      TokenType.opLessEqual,
      TokenType.opGreater,
      TokenType.opGreaterEqual,
    ])) {
      final opType = _previous().type;
      BinaryOperator op;
      switch (opType) {
        case TokenType.opLess:
          op = BinaryOperator.less;
          break;
        case TokenType.opLessEqual:
          op = BinaryOperator.lessEqual;
          break;
        case TokenType.opGreater:
          op = BinaryOperator.greater;
          break;
        case TokenType.opGreaterEqual:
          op = BinaryOperator.greaterEqual;
          break;
        default:
          op = BinaryOperator.less;
      }
      final right = _parseShift();
      if (right == null) {
        _addError(
          CompilerErrorCode.invalidExpression,
          tr('Falta el operando derecho'),
          _getPosition(),
        );
      } else if (expr != null) {
        expr = BinaryExpressionNode(
          left: expr,
          operator: op,
          right: right,
          position: _getPosition(),
          nodeId: _currentNodeId,
        );
      }
    }

    return expr;
  }

  /// Parse shift expression
  ASTNode? _parseShift() {
    var expr = _parseAdditive();

    while (_match([TokenType.opShiftLeft, TokenType.opShiftRight])) {
      final op = _previous().type == TokenType.opShiftLeft
          ? BinaryOperator.shiftLeft
          : BinaryOperator.shiftRight;
      final right = _parseAdditive();
      if (right == null) {
        _addError(
          CompilerErrorCode.invalidExpression,
          tr('Falta el operando derecho'),
          _getPosition(),
        );
      } else if (expr != null) {
        expr = BinaryExpressionNode(
          left: expr,
          operator: op,
          right: right,
          position: _getPosition(),
          nodeId: _currentNodeId,
        );
      }
    }

    return expr;
  }

  /// Parse additive expression
  ASTNode? _parseAdditive() {
    var expr = _parseMultiplicative();

    while (_match([TokenType.opPlus, TokenType.opMinus])) {
      final op = _previous().type == TokenType.opPlus
          ? BinaryOperator.add
          : BinaryOperator.subtract;
      final right = _parseMultiplicative();
      if (right == null) {
        _addError(
          CompilerErrorCode.invalidExpression,
          tr('Falta el operando derecho'),
          _getPosition(),
        );
      } else if (expr != null) {
        expr = BinaryExpressionNode(
          left: expr,
          operator: op,
          right: right,
          position: _getPosition(),
          nodeId: _currentNodeId,
        );
      }
    }

    return expr;
  }

  /// Parse multiplicative expression
  ASTNode? _parseMultiplicative() {
    var expr = _parseUnary();

    while (_match([
      TokenType.opMultiply,
      TokenType.opDivide,
      TokenType.opModulo,
    ])) {
      final opType = _previous().type;
      BinaryOperator op;
      switch (opType) {
        case TokenType.opMultiply:
          op = BinaryOperator.multiply;
          break;
        case TokenType.opDivide:
          op = BinaryOperator.divide;
          break;
        case TokenType.opModulo:
          op = BinaryOperator.modulo;
          break;
        default:
          op = BinaryOperator.multiply;
      }
      final right = _parseUnary();
      if (right == null) {
        _addError(
          CompilerErrorCode.invalidExpression,
          tr('Falta el operando derecho'),
          _getPosition(),
        );
      } else if (expr != null) {
        expr = BinaryExpressionNode(
          left: expr,
          operator: op,
          right: right,
          position: _getPosition(),
          nodeId: _currentNodeId,
        );
      }
    }

    return expr;
  }

  /// Parse unary expression
  ASTNode? _parseUnary() {
    // Prefix operators (including pointer operators & and *)
    if (_match([
      TokenType.opNot,
      TokenType.opBitNot,
      TokenType.opMinus,
      TokenType.opIncrement,
      TokenType.opDecrement,
      TokenType.opBitAnd, // & (address-of operator)
      TokenType.opMultiply, // * (dereference operator)
    ])) {
      final opType = _previous().type;
      final operand = _parseUnary();

      if (operand != null) {
        UnaryOperator op;
        switch (opType) {
          case TokenType.opNot:
            op = UnaryOperator.not;
            break;
          case TokenType.opBitNot:
            op = UnaryOperator.bitNot;
            break;
          case TokenType.opMinus:
            op = UnaryOperator.negate;
            break;
          case TokenType.opIncrement:
            op = UnaryOperator.preIncrement;
            break;
          case TokenType.opDecrement:
            op = UnaryOperator.preDecrement;
            break;
          case TokenType.opBitAnd:
            op = UnaryOperator.addressOf;
            break;
          case TokenType.opMultiply:
            op = UnaryOperator.dereference;
            break;
          default:
            op = UnaryOperator.negate;
        }

        return UnaryExpressionNode(
          operator: op,
          operand: operand,
          position: _getPosition(),
          nodeId: _currentNodeId,
        );
      }
    }

    return _parsePostfix();
  }

  /// Parse postfix expression
  ASTNode? _parsePostfix() {
    var expr = _parsePrimary();

    while (true) {
      if (_match([TokenType.opIncrement])) {
        if (expr != null) {
          expr = UnaryExpressionNode(
            operator: UnaryOperator.postIncrement,
            operand: expr,
            position: _getPosition(),
            nodeId: _currentNodeId,
          );
        }
      } else if (_match([TokenType.opDecrement])) {
        if (expr != null) {
          expr = UnaryExpressionNode(
            operator: UnaryOperator.postDecrement,
            operand: expr,
            position: _getPosition(),
            nodeId: _currentNodeId,
          );
        }
      } else if (_match([TokenType.leftBracket])) {
        // Array access
        final index = _parseExpression();
        if (!_match([TokenType.rightBracket])) {
          _addError(
            CompilerErrorCode.unbalancedBrackets,
            tr('Se esperaba \']\''),
            _getPosition(),
          );
        }
        if (expr != null && index != null) {
          expr = ArrayAccessNode(
            array: expr,
            index: index,
            position: _getPosition(),
            nodeId: _currentNodeId,
          );
        }
      } else if (_match([TokenType.leftParen])) {
        // Function call (if expr is identifier)
        if (expr is IdentifierNode) {
          final args = _parseArgumentList();
          expr = FunctionCallNode(
            functionName: expr.name,
            arguments: args,
            position: _getPosition(),
            nodeId: _currentNodeId,
          );
        } else {
          _addError(
            CompilerErrorCode.invalidExpression,
            tr('Solo se pueden llamar funciones con identificadores'),
            _getPosition(),
          );
        }
      } else {
        break;
      }
    }

    return expr;
  }

  /// Parse primary expression
  ASTNode? _parsePrimary() {
    final position = _getPosition();

    // Literals
    if (_match([TokenType.integerLiteral])) {
      final value = int.tryParse(_previous().lexeme) ?? 0;
      return IntegerLiteralNode(
        value: value,
        position: position,
        nodeId: _currentNodeId,
      );
    }

    if (_match([TokenType.floatLiteral])) {
      final value = double.tryParse(_previous().lexeme) ?? 0.0;
      return FloatLiteralNode(
        value: value,
        position: position,
        nodeId: _currentNodeId,
      );
    }

    if (_match([TokenType.stringLiteral])) {
      final value = _previous().value as String? ?? _previous().lexeme;
      return StringLiteralNode(
        value: value,
        position: position,
        nodeId: _currentNodeId,
      );
    }

    if (_match([TokenType.charLiteral])) {
      final value = _previous().value as String? ?? _previous().lexeme;
      return CharLiteralNode(
        value: value,
        position: position,
        nodeId: _currentNodeId,
      );
    }

    if (_match(
        [TokenType.booleanLiteral, TokenType.kwVerdadero, TokenType.kwFalso])) {
      final lexeme = _previous().lexeme.toLowerCase();
      final value = lexeme == 'true' || lexeme == 'verdadero';
      return BooleanLiteralNode(
        value: value,
        position: position,
        nodeId: _currentNodeId,
      );
    }

    // Identifier or function call
    if (_match([TokenType.identifier])) {
      final name = _previous().lexeme;

      // Check if it's a function call
      if (_check(TokenType.leftParen)) {
        _advance(); // consume '('
        final args = _parseArgumentList();
        return FunctionCallNode(
          functionName: name,
          arguments: args,
          position: position,
          nodeId: _currentNodeId,
        );
      }

      return IdentifierNode(
        name: name,
        position: position,
        nodeId: _currentNodeId,
      );
    }

    // Parenthesized expression
    if (_match([TokenType.leftParen])) {
      final expr = _parseExpression();
      if (!_match([TokenType.rightParen])) {
        _addError(
          CompilerErrorCode.unbalancedParentheses,
          tr('Se esperaba \')\''),
          _getPosition(),
        );
      }
      return expr;
    }

    // Array initializer: {1, 2, 3, 4, 5}
    if (_match([TokenType.leftBrace])) {
      return _parseArrayInitializer(position);
    }

    // Unknown token
    if (!_isAtEnd()) {
      _addError(
        CompilerErrorCode.unexpectedToken,
        tr('Token inesperado: {0}', [_peek().lexeme]),
        position,
      );
    }

    return null;
  }

  /// Parse array initializer: {expr, expr, ...}
  ArrayInitializerNode _parseArrayInitializer(SourcePosition position) {
    final elements = <ASTNode>[];

    // Parse elements until we hit '}'
    if (!_check(TokenType.rightBrace)) {
      do {
        final element = _parseExpression();
        if (element != null) {
          elements.add(element);
        }
      } while (_match([TokenType.comma]));
    }

    if (!_match([TokenType.rightBrace])) {
      _addError(
        CompilerErrorCode.missingToken,
        tr('Se esperaba \'}\''),
        _getPosition(),
      );
    }

    return ArrayInitializerNode(
      elements: elements,
      position: position,
      nodeId: _currentNodeId,
    );
  }

  /// Parse function call (when identifier is already consumed)
  FunctionCallNode? _parseFunctionCall() {
    if (!_check(TokenType.identifier)) return null;

    final nameToken = _advance();
    final position = SourcePosition.fromToken(nameToken);

    if (!_match([TokenType.leftParen])) {
      return null;
    }

    final args = _parseArgumentList();

    return FunctionCallNode(
      functionName: nameToken.lexeme,
      arguments: args,
      position: position,
      nodeId: _currentNodeId,
    );
  }

  /// Parse argument list
  List<ASTNode> _parseArgumentList() {
    final args = <ASTNode>[];

    if (!_check(TokenType.rightParen)) {
      do {
        final arg = _parseExpression();
        if (arg != null) {
          args.add(arg);
        }
      } while (_match([TokenType.comma]));
    }

    if (!_match([TokenType.rightParen])) {
      _addError(
        CompilerErrorCode.unbalancedParentheses,
        tr('Se esperaba \')\''),
        _getPosition(),
      );
    }

    return args;
  }
}
