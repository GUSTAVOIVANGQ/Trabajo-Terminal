part of '../semantic_analyzer.dart';

/// Segunda pasada: análisis semántico por tipo de nodo, sentencia y expresión.
extension _SemanticNodeAnalysis on DiagramSemanticAnalyzer {
  // ============================================
  // NODE ANALYSIS
  // ============================================

  /// Analyze a single diagram node
  void _analyzeNode(DiagramNode node) {
    final nodeErrors = <CompilerError>[];
    final nodeWarnings = <CompilerError>[];
    final usedVars = <String>{};
    final declaredVars = <String>{};
    final modifiedVars = <String>{};

    switch (node.type) {
      case NodeType.terminal:
        // Start/End nodes - no semantic analysis needed
        break;

      case NodeType.process:
        _analyzeProcessNode(
            node, nodeErrors, nodeWarnings, usedVars, modifiedVars);
        break;

      case NodeType.decision:
        _analyzeDecisionNode(node, nodeErrors, nodeWarnings, usedVars);
        break;

      case NodeType.preparation:
        _analyzePreparationNode(
            node, nodeErrors, nodeWarnings, declaredVars, usedVars);
        break;

      case NodeType.data:
        _analyzeDataNode(
            node, nodeErrors, nodeWarnings, usedVars, modifiedVars);
        break;

      case NodeType.predefinedProcess:
        _analyzeSubprocessNode(node, nodeErrors, nodeWarnings, usedVars);
        break;

      case NodeType.loopLimit:
        _analyzeLoopNode(
            node, nodeErrors, nodeWarnings, usedVars, modifiedVars);
        break;

      default:
        // Other node types - no semantic analysis
        break;
    }

    _errors.addAll(nodeErrors);
    _warnings.addAll(nodeWarnings);

    _nodeResults[node.id] = NodeSemanticResult(
      nodeId: node.id,
      isValid: nodeErrors.isEmpty,
      errors: nodeErrors,
      warnings: nodeWarnings,
      variablesUsed: usedVars,
      variablesDeclared: declaredVars,
      variablesModified: modifiedVars,
    );
  }

  /// Analyze an AST node
  void _analyzeASTNode(DiagramASTNode node) {
    for (final stmt in node.statements) {
      _analyzeStatement(stmt, node.diagramNodeId);
    }
  }

  /// Analyze a statement
  void _analyzeStatement(StatementNode stmt, String nodeId) {
    if (stmt is DeclarationStatementNode) {
      // Already handled in first pass
      for (final size in stmt.sizeExpressions) {
        _analyzeExpression(size, nodeId);
      }
      if (stmt.initializer != null) {
        _analyzeExpression(stmt.initializer!, nodeId);
      }
    } else if (stmt is ExpressionStatementNode) {
      _analyzeExpression(stmt.expression, nodeId);
    } else if (stmt is InputStatementNode) {
      for (final varNode in stmt.variables) {
        _checkVariableDeclared(varNode.name, nodeId);
        _symbolTable.markAsInitialized(varNode.name);
      }
    } else if (stmt is OutputStatementNode) {
      for (final expr in stmt.expressions) {
        _analyzeExpression(expr, nodeId);
      }
    } else if (stmt is ReturnStatementNode) {
      // Analyze return statement - check the return value
      if (stmt.value != null) {
        _analyzeExpression(stmt.value!, nodeId);
      }
    } else if (stmt is IfStatementNode) {
      _analyzeExpression(stmt.condition, nodeId);
      _analyzeStatement(stmt.thenBranch, nodeId);
      if (stmt.elseBranch != null) {
        _analyzeStatement(stmt.elseBranch!, nodeId);
      }
    } else if (stmt is WhileStatementNode) {
      _analyzeExpression(stmt.condition, nodeId);
      _analyzeStatement(stmt.body, nodeId);
    } else if (stmt is ForStatementNode) {
      if (stmt.initializer != null) {
        _analyzeExpression(stmt.initializer!, nodeId);
      }
      if (stmt.condition != null) {
        _analyzeExpression(stmt.condition!, nodeId);
      }
      if (stmt.update != null) {
        _analyzeExpression(stmt.update!, nodeId);
      }
      _analyzeStatement(stmt.body, nodeId);
    } else if (stmt is BlockStatementNode) {
      for (final s in stmt.statements) {
        _analyzeStatement(s, nodeId);
      }
    }
  }

  /// Analyze an expression
  void _analyzeExpression(ASTNode expr, String nodeId) {
    if (expr is IdentifierNode) {
      _checkVariableDeclared(expr.name, nodeId);
      _symbolTable.markAsUsed(expr.name);
    } else if (expr is BinaryExpressionNode) {
      _analyzeExpression(expr.left, nodeId);
      _analyzeExpression(expr.right, nodeId);
      _checkBinaryOperation(expr, nodeId);
    } else if (expr is UnaryExpressionNode) {
      _analyzeExpression(expr.operand, nodeId);
    } else if (expr is AssignmentExpressionNode) {
      _analyzeExpression(expr.value, nodeId);
      if (expr.target is IdentifierNode) {
        final name = (expr.target as IdentifierNode).name;
        _checkVariableDeclared(name, nodeId);
        _symbolTable.markAsInitialized(name);
        _checkAssignmentTypes(expr, nodeId);
      }
    } else if (expr is FunctionCallNode) {
      for (final arg in expr.arguments) {
        _analyzeExpression(arg, nodeId);
      }
    } else if (expr is ArrayAccessNode) {
      _analyzeExpression(expr.array, nodeId);
      _analyzeExpression(expr.index, nodeId);
      _checkArrayIndex(expr.index, nodeId);
    } else if (expr is ConditionalExpressionNode) {
      _analyzeExpression(expr.condition, nodeId);
      _analyzeExpression(expr.trueExpression, nodeId);
      _analyzeExpression(expr.falseExpression, nodeId);
    }
  }

  // ============================================
  // NODE-SPECIFIC ANALYSIS
  // ============================================

  /// Analyze process node (assignments, operations)
  void _analyzeProcessNode(
    DiagramNode node,
    List<CompilerError> errors,
    List<CompilerError> warnings,
    Set<String> usedVars,
    Set<String> modifiedVars,
  ) {
    final text = node.text.trim();
    if (text.isEmpty) return;

    final tokens = _lexer.tokenize(text, nodeId: node.id);

    // Extract variables used and modified
    final identifiers = _extractIdentifiers(tokens);

    for (final ident in identifiers) {
      // Check if declared
      if (!_symbolTable.symbolExists(ident)) {
        errors.add(SemanticError.undeclaredVariable(ident, nodeId: node.id));
      } else {
        usedVars.add(ident);
        _symbolTable.markAsUsed(ident);
      }
    }

    // Check for assignments
    for (int i = 0; i < tokens.length; i++) {
      if (tokens[i].type == TokenType.opAssign && i > 0) {
        final targetToken = tokens[i - 1];
        if (targetToken.type == TokenType.identifier) {
          modifiedVars.add(targetToken.lexeme);
          _symbolTable.markAsInitialized(targetToken.lexeme);
        }
      }
    }

    // Check for division by zero
    _checkDivisionByZero(tokens, node.id, errors);

    // Type checking for operations
    _checkOperationTypes(tokens, node.id, warnings);
  }

  /// Analyze decision node (conditions)
  void _analyzeDecisionNode(
    DiagramNode node,
    List<CompilerError> errors,
    List<CompilerError> warnings,
    Set<String> usedVars,
  ) {
    // Normalizar el texto del nodo de decisión (quitar signos de interrogación)
    final text = conditionText(node.text);

    if (text.isEmpty) return;

    final tokens = _lexer.tokenize(text, nodeId: node.id);

    // Extract and check variables
    final identifiers = _extractIdentifiers(tokens);

    for (final ident in identifiers) {
      if (!_symbolTable.symbolExists(ident)) {
        errors.add(SemanticError.undeclaredVariable(ident, nodeId: node.id));
      } else {
        usedVars.add(ident);
        _symbolTable.markAsUsed(ident);

        // Check if initialized
        final symbol = _symbolTable.lookup(ident);
        if (symbol != null && !symbol.isInitialized) {
          warnings
              .add(SemanticError.uninitializedVariable(ident, nodeId: node.id));
        }
      }
    }
  }

  /// Analyze preparation node (declarations)
  void _analyzePreparationNode(
    DiagramNode node,
    List<CompilerError> errors,
    List<CompilerError> warnings,
    Set<String> declaredVars,
    Set<String> usedVars,
  ) {
    final text = node.text.trim();
    if (text.isEmpty) return;

    final tokens = _lexer.tokenize(text, nodeId: node.id);

    // Find declared variables
    DataType? currentType;
    for (int i = 0; i < tokens.length; i++) {
      final token = tokens[i];

      // Check for type keyword
      final dataType = _tokenToDataType(token.type);
      if (dataType != null) {
        currentType = dataType;
        continue;
      }

      // Check for variable name after type
      if (token.type == TokenType.identifier && currentType != null) {
        declaredVars.add(token.lexeme);

        // Check for initialization expression
        if (i + 2 < tokens.length && tokens[i + 1].type == TokenType.opAssign) {
          // Analyze initialization expression for used variables
          for (int j = i + 2; j < tokens.length; j++) {
            if (tokens[j].type == TokenType.comma ||
                tokens[j].type == TokenType.semicolon) {
              break;
            }
            if (tokens[j].type == TokenType.identifier) {
              final initVar = tokens[j].lexeme;
              if (!_symbolTable.symbolExists(initVar) &&
                  initVar != token.lexeme) {
                errors.add(
                    SemanticError.undeclaredVariable(initVar, nodeId: node.id));
              } else if (initVar != token.lexeme) {
                usedVars.add(initVar);
                _symbolTable.markAsUsed(initVar);
              }
            }
          }
        }
      }
    }
  }

  /// Analyze data node (input/output/return)
  void _analyzeDataNode(
    DiagramNode node,
    List<CompilerError> errors,
    List<CompilerError> warnings,
    Set<String> usedVars,
    Set<String> modifiedVars,
  ) {
    final text = node.text.trim();
    if (text.isEmpty) return;

    final action = dataActionOf(node);
    final isReturn = action == DataVerb.returns;
    final isInput = action == DataVerb.read;

    final tokens = _lexer.tokenizeNode(node);

    if (isReturn) {
      // For return statements, analyze all identifiers after 'return' keyword
      bool afterReturn = false;
      for (final token in tokens) {
        if (token.type == TokenType.kwReturn ||
            token.type == TokenType.kwRetornar) {
          afterReturn = true;
          continue;
        }

        if (afterReturn && token.type == TokenType.identifier) {
          final varName = token.lexeme;
          if (!_symbolTable.symbolExists(varName)) {
            errors.add(
                SemanticError.undeclaredVariable(varName, nodeId: node.id));
          } else {
            usedVars.add(varName);
            _symbolTable.markAsUsed(varName);

            // Check if variable is initialized for return
            final symbol = _symbolTable.lookup(varName);
            if (symbol != null && !symbol.isInitialized) {
              warnings.add(SemanticError.uninitializedVariable(varName,
                  nodeId: node.id));
            }
          }
        }
      }
      return;
    }

    // El índice de "Leer v[i]" se usa, no se lee.
    final indexes = isInput ? _indexTokens(tokens) : const <Token>{};
    for (final varName in indexes.map((token) => token.lexeme).toSet()) {
      if (!_symbolTable.symbolExists(varName)) {
        errors.add(SemanticError.undeclaredVariable(varName, nodeId: node.id));
      } else {
        usedVars.add(varName);
        _symbolTable.markAsUsed(varName);
      }
    }

    // Extract variables
    List<String> extractedVars = [];

    // Check if it's a format with parentheses like scanf("%d", &x)
    bool hasParens = tokens.any((t) => t.type == TokenType.leftParen);

    if (hasParens) {
      bool inParens = false;
      for (final token in tokens) {
        if (token.type == TokenType.leftParen) {
          inParens = true;
          continue;
        }
        if (token.type == TokenType.rightParen) {
          inParens = false;
          continue;
        }

        if (inParens &&
            token.type == TokenType.identifier &&
            !indexes.contains(token)) {
          extractedVars.add(token.lexeme);
        }
      }
    } else {
      // For simple format like "Leer nombre" or "Mostrar nombre"
      for (int i = 0; i < tokens.length; i++) {
        // Skip keywords
        if (tokens[i].type == TokenType.identifier &&
            !indexes.contains(tokens[i])) {
          extractedVars.add(tokens[i].lexeme);
        }
      }
    }

    for (final varName in extractedVars) {
      if (isInput) {
        // Auto-declare if it doesn't exist (implicit declaration for inputs)
        if (!_symbolTable.symbolExists(varName)) {
          DataType explicitType = DataType.integer;
          final inputTypeStr = node.metadata['inputType'];
          if (inputTypeStr == 'int')
            explicitType = DataType.integer;
          else if (inputTypeStr == 'float')
            explicitType = DataType.float;
          else if (inputTypeStr == 'char')
            explicitType = DataType.char;
          else if (inputTypeStr == 'string')
            explicitType = DataType.string;
          else if (inputTypeStr == 'bool') explicitType = DataType.boolean;

          _symbolTable.declareSymbol(
            name: varName,
            // We use the explicit type from metadata, or integer as fallback.
            dataType: explicitType,
            nodeId: node.id,
            isInitialized: true,
          );
          _variableTypes[varName] = explicitType;
        }
        modifiedVars.add(varName);
        _symbolTable.markAsInitialized(varName);
      } else {
        if (!_symbolTable.symbolExists(varName)) {
          errors
              .add(SemanticError.undeclaredVariable(varName, nodeId: node.id));
        } else {
          usedVars.add(varName);
          _symbolTable.markAsUsed(varName);

          // Check if variable is initialized for output
          final symbol = _symbolTable.lookup(varName);
          if (symbol != null && !symbol.isInitialized) {
            warnings.add(
                SemanticError.uninitializedVariable(varName, nodeId: node.id));
          }
        }
      }
    }
  }

  /// Analyze loop node (condition checking)
  void _analyzeLoopNode(
    DiagramNode node,
    List<CompilerError> errors,
    List<CompilerError> warnings,
    Set<String> usedVars,
    Set<String> modifiedVars,
  ) {
    final text = node.text.trim();
    if (text.isEmpty) return;

    final tokens = _lexer.tokenize(text, nodeId: node.id);

    final identifiers = _extractIdentifiers(tokens);

    for (final ident in identifiers) {
      if (!_symbolTable.symbolExists(ident)) {
        errors.add(SemanticError.undeclaredVariable(ident, nodeId: node.id));
      } else {
        usedVars.add(ident);
        _symbolTable.markAsUsed(ident);
      }
    }
  }

  /// Analyze subprocess node (function calls)
  void _analyzeSubprocessNode(
    DiagramNode node,
    List<CompilerError> errors,
    List<CompilerError> warnings,
    Set<String> usedVars,
  ) {
    final text = node.text.trim();
    if (text.isEmpty) return;

    final tokens = _lexer.tokenize(text, nodeId: node.id);

    // Check for function call pattern
    if (tokens.isNotEmpty && tokens.first.type == TokenType.identifier) {
      final funcName = tokens.first.lexeme;

      // Check if it's a known function
      if (!_functionReturnTypes.containsKey(funcName) &&
          !_symbolTable.symbolExists(funcName)) {
        warnings.add(CompilerError.semantic(
          code: CompilerErrorCode.unknownFunction,
          message: tr('Función no reconocida: {0}', [funcName]),
          location: SourceLocation(nodeId: node.id),
        ));
      }
    }

    // Check arguments
    bool inParens = false;
    for (final token in tokens) {
      if (token.type == TokenType.leftParen) {
        inParens = true;
        continue;
      }
      if (token.type == TokenType.rightParen) {
        inParens = false;
        continue;
      }

      if (inParens && token.type == TokenType.identifier) {
        final varName = token.lexeme;
        if (!_symbolTable.symbolExists(varName)) {
          errors
              .add(SemanticError.undeclaredVariable(varName, nodeId: node.id));
        } else {
          usedVars.add(varName);
          _symbolTable.markAsUsed(varName);
        }
      }
    }
  }
}
