part of '../syntax_analyzer.dart';

/// Análisis de sentencias: declaraciones, control de flujo y entrada/salida.
extension _SyntaxStatementParsing on DiagramSyntaxAnalyzer {
  // ============================================
  // STATEMENT PARSING
  // ============================================

  /// Parse a statement
  StatementNode? _parseStatement() {
    // Skip semicolons
    while (_match([TokenType.semicolon])) {}

    if (_isAtEnd()) return null;

    // Check for declaration
    if (_isDeclaration()) {
      return _parseDeclaration();
    }

    // Check for control flow keywords
    if (_match([TokenType.kwIf, TokenType.kwSi])) {
      return _parseIfStatement();
    }

    if (_match([TokenType.kwWhile, TokenType.kwMientras])) {
      return _parseWhileStatement();
    }

    if (_match([TokenType.kwFor, TokenType.kwPara])) {
      return _parseForStatement();
    }

    if (_match([TokenType.kwDo, TokenType.kwHacer])) {
      return _parseDoWhileStatement();
    }

    if (_match([TokenType.kwReturn, TokenType.kwRetornar])) {
      return _parseReturnStatement();
    }

    if (_match([TokenType.kwBreak])) {
      return BreakStatementNode(
        position: _getPosition(),
        nodeId: _currentNodeId,
      );
    }

    if (_match([TokenType.kwContinue])) {
      return ContinueStatementNode(
        position: _getPosition(),
        nodeId: _currentNodeId,
      );
    }

    // Check for input/output keywords
    if (_isInputKeyword()) {
      final stmts = _parseInputStatement();
      return stmts.isNotEmpty ? stmts.first : null;
    }

    if (_isOutputKeyword()) {
      final stmts = _parseOutputStatement();
      return stmts.isNotEmpty ? stmts.first : null;
    }

    // Parse as expression statement
    return _parseExpressionStatement();
  }

  /// Check if current position starts a declaration
  bool _isDeclaration() {
    return _check(TokenType.kwInt) ||
        _check(TokenType.kwFloat) ||
        _check(TokenType.kwDouble) ||
        _check(TokenType.kwChar) ||
        _check(TokenType.kwBool) ||
        _check(TokenType.kwVoid) ||
        _check(TokenType.kwConst) ||
        _check(TokenType.kwStruct) ||
        _check(TokenType.kwEntero) ||
        _check(TokenType.kwReal) ||
        _check(TokenType.kwCaracter) ||
        _check(TokenType.kwCadena) ||
        _check(TokenType.kwBooleano);
  }

  /// Parse a declaration statement (supports multiple variables: int a, b, c)
  /// Returns a single DeclarationStatementNode for single variable
  /// or wraps multiple declarations - caller should use _parseDeclarations() for multi-var support
  DeclarationStatementNode? _parseDeclaration() {
    final declarations = _parseDeclarations();
    return declarations.isNotEmpty ? declarations.first : null;
  }

  /// Parse declarations that may contain multiple variables of the same type
  /// Example: "int a, b, c" returns [DeclarationStatementNode(a), DeclarationStatementNode(b), DeclarationStatementNode(c)]
  /// Example: "int x = 5" returns [DeclarationStatementNode(x, initializer: 5)]
  /// Example: "int *ptr = arr" returns [DeclarationStatementNode(ptr, isPointer: true)]
  List<DeclarationStatementNode> _parseDeclarations() {
    final position = _getPosition();
    final declarations = <DeclarationStatementNode>[];

    // Parse type
    final dataType = _parseDataType();
    if (dataType == null) {
      _addError(
        CompilerErrorCode.invalidDeclaration,
        tr('Se esperaba un tipo de dato'),
        position,
      );
      return declarations;
    }

    // Check for pointer declaration immediately after type (asterisk after type)
    // Handles: "int *ptr", "int* ptr", "int * ptr"
    bool isPointerType = _match([TokenType.opMultiply]);

    // Parse first variable (required) - check after possibly consuming pointer asterisk
    if (!_check(TokenType.identifier)) {
      _addError(
        CompilerErrorCode.invalidDeclaration,
        tr('Se esperaba un identificador'),
        _getPosition(),
      );
      return declarations;
    }

    // Track if we're in the first iteration (where isPointerType applies)
    bool firstVariable = true;

    // Parse all variable names (comma-separated)
    do {
      final varPosition = _getPosition();

      // For first variable, use isPointerType. For subsequent variables, check for individual asterisk.
      bool isPointer;
      if (firstVariable) {
        isPointer = isPointerType;
        firstVariable = false;
      } else {
        // Check for pointer on this specific variable (e.g., "int a, *b, c")
        isPointer = _match([TokenType.opMultiply]);
      }

      if (!_check(TokenType.identifier)) {
        _addError(
          CompilerErrorCode.invalidDeclaration,
          tr('Se esperaba un identificador después de la coma'),
          _getPosition(),
        );
        break;
      }

      final nameToken = _advance();
      final variableName = nameToken.lexeme;

      // Check for array declaration
      bool isArray = false;
      int? arraySize;
      final innerDimensions = <int>[];
      final sizeExpressions = <ASTNode>[];

      while (_match([TokenType.leftBracket])) {
        int? size;
        if (!_check(TokenType.rightBracket)) {
          final expression = _parseExpression();
          if (expression is IntegerLiteralNode) {
            size = expression.value;
          } else if (expression != null) {
            sizeExpressions.add(expression);
          }
        }
        if (isArray) {
          innerDimensions.add(size ?? 0);
        } else {
          isArray = true;
          arraySize = size;
        }
        if (!_match([TokenType.rightBracket])) {
          _addError(
            CompilerErrorCode.unbalancedBrackets,
            tr('Se esperaba \']\''),
            _getPosition(),
          );
          break;
        }
      }

      // "cadena dias[3]" es "char dias[3][100]" (ver FlowDeclarator)
      final isTextList = isArray && dataType == DataType.string;
      if (isTextList) innerDimensions.add(textBufferSize);

      // Check for initializer (only for last variable or single variable)
      ASTNode? initializer;
      if (_match([TokenType.opAssign])) {
        initializer = _parseExpression();
      }

      declarations.add(DeclarationStatementNode(
        dataType: isTextList ? DataType.char : dataType,
        variableName: variableName,
        initializer: initializer,
        isArray: isArray,
        arraySize: arraySize,
        innerDimensions: innerDimensions,
        sizeExpressions: sizeExpressions,
        isPointer: isPointer,
        position: varPosition,
        nodeId: _currentNodeId,
      ));
    } while (_match([TokenType.comma]));

    // Consume optional semicolon
    _match([TokenType.semicolon]);

    return declarations;
  }

  /// Parse a data type keyword
  DataType? _parseDataType() {
    if (_match([TokenType.kwInt, TokenType.kwEntero])) {
      return DataType.integer;
    }
    if (_match([TokenType.kwFloat, TokenType.kwReal])) {
      return DataType.float;
    }
    if (_match([TokenType.kwDouble])) {
      return DataType.double_;
    }
    if (_match([TokenType.kwChar, TokenType.kwCaracter])) {
      return DataType.char;
    }
    if (_match([TokenType.kwBool, TokenType.kwBooleano])) {
      return DataType.boolean;
    }
    if (_match([TokenType.kwCadena])) {
      return DataType.string;
    }
    if (_match([TokenType.kwVoid])) {
      return DataType.void_;
    }
    if (_match([TokenType.kwStruct])) {
      return DataType.struct_;
    }
    if (_match([TokenType.kwConst])) {
      // const followed by another type
      return _parseDataType();
    }
    return null;
  }

  /// Parse if statement
  IfStatementNode _parseIfStatement() {
    final position = _getPosition();

    // Parse condition
    _match([TokenType.leftParen]);
    final condition = _parseExpression();
    _match([TokenType.rightParen]);

    if (condition == null) {
      _addError(
        CompilerErrorCode.invalidExpression,
        tr('Se esperaba una condición'),
        position,
      );
      return IfStatementNode(
        condition: BooleanLiteralNode(
          value: true,
          position: position,
        ),
        thenBranch: BlockStatementNode(
          statements: [],
          position: position,
        ),
        position: position,
        nodeId: _currentNodeId,
      );
    }

    // Parse then branch
    final thenBranch = _parseBlock();

    // Check for else branch
    StatementNode? elseBranch;
    if (_match([TokenType.kwElse, TokenType.kwSino])) {
      if (_check(TokenType.kwIf) || _check(TokenType.kwSi)) {
        _advance();
        elseBranch = _parseIfStatement();
      } else {
        elseBranch = _parseBlock();
      }
    }

    return IfStatementNode(
      condition: condition,
      thenBranch: thenBranch,
      elseBranch: elseBranch,
      position: position,
      nodeId: _currentNodeId,
    );
  }

  /// Parse while statement
  WhileStatementNode _parseWhileStatement() {
    final position = _getPosition();

    _match([TokenType.leftParen]);
    final condition = _parseExpression();
    _match([TokenType.rightParen]);

    if (condition == null) {
      _addError(
        CompilerErrorCode.invalidExpression,
        tr('Se esperaba una condición'),
        position,
      );
      return WhileStatementNode(
        condition: BooleanLiteralNode(value: true, position: position),
        body: BlockStatementNode(statements: [], position: position),
        position: position,
        nodeId: _currentNodeId,
      );
    }

    final body = _parseBlock();

    return WhileStatementNode(
      condition: condition,
      body: body,
      position: position,
      nodeId: _currentNodeId,
    );
  }

  /// Parse for statement
  ForStatementNode _parseForStatement() {
    final position = _getPosition();

    _match([TokenType.leftParen]);

    // Parse initializer
    ASTNode? initializer;
    if (!_check(TokenType.semicolon)) {
      if (_isDeclaration()) {
        initializer = _parseDeclaration();
      } else {
        initializer = _parseExpression();
      }
    }
    _match([TokenType.semicolon]);

    // Parse condition
    ASTNode? condition;
    if (!_check(TokenType.semicolon)) {
      condition = _parseExpression();
    }
    _match([TokenType.semicolon]);

    // Parse update
    ASTNode? update;
    if (!_check(TokenType.rightParen)) {
      update = _parseExpression();
    }
    _match([TokenType.rightParen]);

    final body = _parseBlock();

    return ForStatementNode(
      initializer: initializer,
      condition: condition,
      update: update,
      body: body,
      position: position,
      nodeId: _currentNodeId,
    );
  }

  /// Parse do-while statement
  DoWhileStatementNode _parseDoWhileStatement() {
    final position = _getPosition();

    final body = _parseBlock();

    if (!_match([TokenType.kwWhile, TokenType.kwMientras])) {
      _addError(
        CompilerErrorCode.missingToken,
        tr('Se esperaba "while" o "mientras"'),
        _getPosition(),
      );
    }

    _match([TokenType.leftParen]);
    final condition = _parseExpression();
    _match([TokenType.rightParen]);
    _match([TokenType.semicolon]);

    if (condition == null) {
      return DoWhileStatementNode(
        body: body,
        condition: BooleanLiteralNode(value: true, position: position),
        position: position,
        nodeId: _currentNodeId,
      );
    }

    return DoWhileStatementNode(
      body: body,
      condition: condition,
      position: position,
      nodeId: _currentNodeId,
    );
  }

  /// Parse return statement
  ReturnStatementNode _parseReturnStatement() {
    final position = _getPosition();

    // Consume return keyword if present
    _match([TokenType.kwReturn, TokenType.kwRetornar]);

    ASTNode? value;
    if (!_check(TokenType.semicolon) && !_isAtEnd()) {
      value = _parseExpression();
    }
    _match([TokenType.semicolon]);

    return ReturnStatementNode(
      value: value,
      position: position,
      nodeId: _currentNodeId,
    );
  }

  /// Parse a block of statements
  BlockStatementNode _parseBlock() {
    final position = _getPosition();
    final statements = <StatementNode>[];

    if (_match([TokenType.leftBrace])) {
      while (!_check(TokenType.rightBrace) && !_isAtEnd()) {
        final stmt = _parseStatement();
        if (stmt != null) {
          statements.add(stmt);
        }
      }
      _match([TokenType.rightBrace]);
    } else {
      // Single statement
      final stmt = _parseStatement();
      if (stmt != null) {
        statements.add(stmt);
      }
    }

    return BlockStatementNode(
      statements: statements,
      position: position,
      nodeId: _currentNodeId,
    );
  }

  /// Parse expression statement
  ExpressionStatementNode? _parseExpressionStatement() {
    final position = _getPosition();
    final expr = _parseExpression();

    if (expr == null) {
      // Skip unknown token
      if (!_isAtEnd()) {
        _advance();
      }
      return null;
    }

    _match([TokenType.semicolon]);

    return ExpressionStatementNode(
      expression: expr,
      position: position,
      nodeId: _currentNodeId,
    );
  }

  // ============================================
  // INPUT/OUTPUT PARSING
  // ============================================

  bool _isInputKeyword() {
    return _isInputTokenType(_peek().type);
  }

  bool _isInputTokenType(TokenType type) {
    return type == TokenType.kwLeer ||
        type == TokenType.kwIngresar ||
        type == TokenType.kwScanf;
  }

  bool _isOutputKeyword() {
    return _isOutputTokenType(_peek().type);
  }

  bool _isOutputTokenType(TokenType type) {
    return type == TokenType.kwMostrar ||
        type == TokenType.kwEscribir ||
        type == TokenType.kwImprimir ||
        type == TokenType.kwPrintf;
  }

  /// Parse input statement: Leer(x), scanf("%d", &x), or Leer x
  List<StatementNode> _parseInputStatement() {
    final position = _getPosition();
    final variables = <IdentifierNode>[];
    String? formatString;

    // Consume input keyword
    if (_isInputKeyword()) {
      _advance();
    }

    // Parse arguments
    final hasParens = _match([TokenType.leftParen]);

    // Check for format string first (scanf style)
    if (_check(TokenType.stringLiteral)) {
      final token = _advance();
      formatString = token.value as String?;
      _match([TokenType.comma]);
    }

    // Parse variable list
    while (!_isAtEnd()) {
      if (hasParens && _check(TokenType.rightParen)) break;
      if (!hasParens && _check(TokenType.semicolon)) break;

      // Skip & for scanf
      _match([TokenType.opBitAnd]);

      if (_check(TokenType.identifier)) {
        final token = _advance();
        variables.add(IdentifierNode(
          name: token.lexeme,
          position: SourcePosition.fromToken(token),
          nodeId: _currentNodeId,
        ));
      }

      if (!_match([TokenType.comma])) break;
    }

    if (hasParens) {
      _match([TokenType.rightParen]);
    }
    _match([TokenType.semicolon]);

    return [
      InputStatementNode(
        variables: variables,
        formatString: formatString,
        position: position,
        nodeId: _currentNodeId,
      )
    ];
  }

  /// Parse output statement: Mostrar(x), printf("%d", x), or Mostrar x
  List<StatementNode> _parseOutputStatement() {
    final position = _getPosition();
    final expressions = <ASTNode>[];
    String? formatString;

    // Consume output keyword
    if (_isOutputKeyword()) {
      _advance();
    }

    // Parse arguments
    final hasParens = _match([TokenType.leftParen]);

    // Check for format string first (printf style)
    if (_check(TokenType.stringLiteral)) {
      final token = _advance();
      formatString = token.value as String?;

      if (_match([TokenType.comma])) {
        // Parse remaining expressions
        while (!_isAtEnd()) {
          if (hasParens && _check(TokenType.rightParen)) break;
          if (!hasParens && _check(TokenType.semicolon)) break;

          final expr = _parseExpression();
          if (expr != null) {
            expressions.add(expr);
          }
          if (!_match([TokenType.comma])) break;
        }
      }
    } else {
      // Spanish style: Mostrar(x, y, z) or Mostrar x
      while (!_isAtEnd()) {
        if (hasParens && _check(TokenType.rightParen)) break;
        if (!hasParens && _check(TokenType.semicolon)) break;

        final expr = _parseExpression();
        if (expr != null) {
          expressions.add(expr);
        }
        if (!_match([TokenType.comma])) break;
      }
    }

    if (hasParens) {
      _match([TokenType.rightParen]);
    }
    _match([TokenType.semicolon]);

    return [
      OutputStatementNode(
        expressions: formatString != null && expressions.isEmpty
            ? [
                StringLiteralNode(
                  value: formatString,
                  position: position,
                )
              ]
            : expressions,
        formatString: formatString,
        position: position,
        nodeId: _currentNodeId,
      )
    ];
  }
}
