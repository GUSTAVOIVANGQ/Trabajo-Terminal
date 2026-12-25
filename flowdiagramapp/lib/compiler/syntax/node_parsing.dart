part of '../syntax_analyzer.dart';

/// Análisis sintáctico según el tipo de nodo del diagrama.
extension _SyntaxNodeParsing on DiagramSyntaxAnalyzer {
  /// Parse node content based on node type
  List<StatementNode> _parseNodeContent(
    DiagramNode node,
    List<Token> tokens,
  ) {
    _tokens = tokens;
    _current = 0;

    switch (node.type) {
      case NodeType.process:
        return _parseProcessNode();
      case NodeType.data:
        return _parseDataNode(node);
      case NodeType.decision:
        return _parseDecisionNode();
      case NodeType.preparation:
        return _parsePreparationNode();
      case NodeType.predefinedProcess:
        return _parsePredefinedProcessNode();
      case NodeType.terminal:
        return [];
      default:
        return _parseGenericStatements();
    }
  }

  /// Parse a process node (assignments, expressions, declarations)
  /// Supports multiple variable declarations: int a, b, c
  List<StatementNode> _parseProcessNode() {
    // "switch(opcion)": lo que hay que comprobar es la expresión.
    if (_check(TokenType.kwSwitch)) return _parseDecisionNode();

    final statements = <StatementNode>[];

    while (!_isAtEnd()) {
      try {
        // Check if it's a declaration (may contain multiple variables)
        if (_isDeclaration()) {
          final declarations = _parseDeclarations();
          statements.addAll(declarations);
        } else {
          final stmt = _parseStatement();
          if (stmt != null) {
            statements.add(stmt);
          }
        }
      } catch (e) {
        // Synchronize on error
        _synchronize();
      }
    }

    return statements;
  }

  /// Parse a data node (input/output operations or return statements)
  List<StatementNode> _parseDataNode(DiagramNode node) {
    // Check for return statement first (metadata or keyword)
    if (node.metadata['isReturn'] == true || _hasReturnKeyword()) {
      final stmt = _parseReturnStatement();
      return [stmt];
    }

    if (dataActionOf(node) == DataVerb.read) {
      return _parseInputStatement();
    } else {
      return _parseOutputStatement();
    }
  }

  /// Check if current tokens contain a return keyword
  bool _hasReturnKeyword() {
    final savedPosition = _current;
    while (!_isAtEnd()) {
      if (_check(TokenType.kwReturn) || _check(TokenType.kwRetornar)) {
        _current = savedPosition;
        return true;
      }
      _advance();
    }
    _current = savedPosition;
    return false;
  }

  /// Parse a decision node (condition)
  List<StatementNode> _parseDecisionNode() {
    // Decision nodes contain just a condition expression, optionally written
    // with the C keyword: "while (i < 3)", "switch(op)", "case 1"
    if (_match([TokenType.kwDefault])) return [];
    _match([
      TokenType.kwIf,
      TokenType.kwSi,
      TokenType.kwWhile,
      TokenType.kwMientras,
      TokenType.kwSwitch,
      TokenType.kwCase,
    ]);
    try {
      final expr = _parseExpression();
      if (expr != null) {
        return [
          ExpressionStatementNode(
            expression: expr,
            position: _getPosition(),
            nodeId: _currentNodeId,
          )
        ];
      }
    } catch (e) {
      _addError(
        CompilerErrorCode.invalidExpression,
        tr('Expresión de condición inválida'),
        _getPosition(),
      );
    }
    return [];
  }

  /// Parse a preparation node (declarations, initializations)
  List<StatementNode> _parsePreparationNode() {
    final statements = <StatementNode>[];

    while (!_isAtEnd()) {
      try {
        // Try to parse as declaration first (supports multiple vars: int a, b, c)
        if (_isDeclaration()) {
          final declarations = _parseDeclarations();
          statements.addAll(declarations);
        } else {
          // Otherwise parse as regular statement
          final stmt = _parseStatement();
          if (stmt != null) {
            statements.add(stmt);
          }
        }
      } catch (e) {
        _synchronize();
      }
    }

    return statements;
  }

  /// Parse a predefined process node (function calls, including with pointer operators)
  List<StatementNode> _parsePredefinedProcessNode() {
    final statements = <StatementNode>[];

    while (!_isAtEnd()) {
      try {
        // Check for assignment: result = FunctionCall(...)
        if (_check(TokenType.identifier) && _checkNext(TokenType.opAssign)) {
          final stmt = _parseStatement();
          if (stmt != null) {
            statements.add(stmt);
          }
        } else if (_check(TokenType.identifier) &&
            _checkNext(TokenType.leftParen)) {
          final call = _parseFunctionCall();
          if (call != null) {
            statements.add(ExpressionStatementNode(
              expression: call,
              position: _getPosition(),
              nodeId: _currentNodeId,
            ));
          }
        } else {
          final stmt = _parseStatement();
          if (stmt != null) {
            statements.add(stmt);
          }
        }
      } catch (e) {
        _synchronize();
      }
    }

    return statements;
  }

  /// Parse generic statements
  List<StatementNode> _parseGenericStatements() {
    final statements = <StatementNode>[];

    while (!_isAtEnd()) {
      try {
        final stmt = _parseStatement();
        if (stmt != null) {
          statements.add(stmt);
        }
      } catch (e) {
        _synchronize();
      }
    }

    return statements;
  }
}
