part of '../semantic_analyzer.dart';

/// Primera pasada del análisis semántico: recolección de declaraciones de
/// variables, funciones y parámetros para poblar la tabla de símbolos.
extension _SemanticDeclarations on DiagramSemanticAnalyzer {
  // ============================================
  // DECLARATION GATHERING (FIRST PASS)
  // ============================================

  /// Gather all variable declarations from nodes
  void _gatherDeclarationsFromNodes(List<DiagramNode> nodes) {
    for (final node in nodes) {
      // Check for function definitions in terminal nodes (e.g., "Inicio Suma(x, y)")
      if (node.type == NodeType.terminal) {
        _extractFunctionParameters(node.text, node.id);
      }
      // Check for declarations in preparation nodes
      else if (node.type == NodeType.preparation) {
        _extractDeclaration(node.text, node.id);
      }
      // Check for declarations in process nodes (e.g., "int retorno")
      else if (node.type == NodeType.process) {
        _extractDeclarationFromProcess(node.text, node.id);
      }
      // Check for implicit declarations in data input nodes
      else if (node.type == NodeType.data) {
        if (dataActionOf(node) == DataVerb.read) {
          _extractImplicitDeclarationsFromData(node);
        }
      }
    }
  }

  /// Registra la función que define un nodo terminal y sus parámetros,
  /// por ejemplo "Inicio Suma(x, y)" o "Start Swap(int *x, int *y)".
  void _extractFunctionParameters(String text, String nodeId) {
    final info = TerminalInfo.parse(text);
    if (!info.isStart || !info.isFunction) return;

    _functionReturnTypes.putIfAbsent(
        info.functionName!, () => DataType.integer);

    for (final parameter in FlowParameter.parseAll(info.parameters)) {
      if (_symbolTable.symbolExists(parameter.name)) continue;
      if (parameter.isArray) {
        _symbolTable.declareSymbol(
          name: parameter.name,
          dataType: parameter.type,
          category: SymbolCategory.array,
          nodeId: nodeId,
          isInitialized: true,
        );
        _variableTypes[parameter.name] = parameter.type;
        _arrayElementTypes[parameter.name] = parameter.type;
      } else {
        _registerDeclaration(parameter.name, parameter.type, true, nodeId);
      }
    }
  }

  /// Extract declarations from process nodes
  /// Handles patterns like "int x", "int retorno", "float resultado", "int arr[5]"
  void _extractDeclarationFromProcess(String text, String nodeId) {
    // First, check for array declaration pattern: "tipo nombre[N]" or "tipo nombre[N], ..."
    final baseType = _getBaseTypeFromText(text);
    if (baseType != null) {
      // Check each comma-separated part for array syntax
      final typeMatch = RegExp(r'^(?:int|float|double|char|bool)\s+(.+)$',
              caseSensitive: false)
          .firstMatch(text.trim());
      if (typeMatch != null) {
        final varsPart = typeMatch.group(1)!.trim();
        for (final rawPart in varsPart.split(',')) {
          final part = rawPart.trim();
          // Detect array declaration: name[size]
          final arrayMatch =
              RegExp(r'^([a-zA-Z_][a-zA-Z0-9_]*)\s*\[\s*(\d+)\s*\]$')
                  .firstMatch(part);
          if (arrayMatch != null) {
            final arrName = arrayMatch.group(1)!;
            final arrSize = int.tryParse(arrayMatch.group(2)!) ?? 0;
            if (!_symbolTable.symbolExists(arrName)) {
              _symbolTable.declareSymbol(
                name: arrName,
                dataType: baseType,
                category: SymbolCategory.array,
                nodeId: nodeId,
                isInitialized: false,
                arrayDimensions: [arrSize],
              );
              _variableTypes[arrName] = baseType;
              _arrayElementTypes[arrName] = baseType;
            }
          }
        }
      }
    }

    // Then handle regular (non-array) variables via token-based extraction
    final tokens = _lexer.tokenize(text, nodeId: nodeId);

    if (tokens.isEmpty) return;

    // Check if starts with a type keyword
    final firstToken = tokens.first;
    final dataType = _tokenToDataType(firstToken.type);

    if (dataType == null) return;

    // It's a declaration, extract variable names
    for (int i = 1; i < tokens.length; i++) {
      final token = tokens[i];
      if (token.type == TokenType.identifier) {
        final varName = token.lexeme;

        // Skip array size specifiers (number inside brackets)
        if (i > 1 && tokens[i - 1].type == TokenType.leftBracket) {
          continue;
        }

        // Skip if the next token is '[' → this is an array name already handled above
        final nextIdx = i + 1;
        if (nextIdx < tokens.length &&
            tokens[nextIdx].type == TokenType.leftBracket) {
          // Move past the closing bracket
          while (i < tokens.length &&
              tokens[i].type != TokenType.rightBracket &&
              tokens[i].type != TokenType.comma) {
            i++;
          }
          continue;
        }

        // Check if it's not already declared
        if (!_symbolTable.symbolExists(varName)) {
          // Check if initialized
          bool isInitialized = false;
          for (int j = i + 1; j < tokens.length; j++) {
            if (tokens[j].type == TokenType.opAssign) {
              isInitialized = true;
              break;
            }
            if (tokens[j].type == TokenType.comma ||
                tokens[j].type == TokenType.semicolon) {
              break;
            }
          }

          _registerDeclaration(varName, dataType, isInitialized, nodeId);
        } else {
          _errors.add(CompilerError(
            code: CompilerErrorCode.duplicateDeclaration,
            message: tr('La variable \'{0}\' ya ha sido declarada.', [varName]),
            phase: CompilerPhase.semantic,
            severity: CompilerSeverity.error,
            location: SourceLocation(nodeId: nodeId),
          ));
        }

        // Move to next variable (after comma)
        while (i < tokens.length && tokens[i].type != TokenType.comma) {
          i++;
        }
      }
    }
  }

  /// Get the base DataType from a declaration text like "int arr[5]" → DataType.integer
  DataType? _getBaseTypeFromText(String text) {
    final m = RegExp(r'^(int|float|double|char|bool)\b', caseSensitive: false)
        .firstMatch(text.trim());
    if (m == null) return null;
    return dataTypeFromName(m.group(1)!);
  }

  /// Extract implicit declarations from data input nodes
  void _extractImplicitDeclarationsFromData(DiagramNode node) {
    final nodeId = node.id;
    final tokens = _lexer.tokenizeNode(node);
    if (tokens.isEmpty) return;

    for (int i = 0; i < tokens.length; i++) {
      // Skip the first keyword if it's an action keyword
      if (i == 0 &&
          (tokens[i].type == TokenType.kwLeer ||
              tokens[i].type == TokenType.kwIngresar ||
              tokens[i].type == TokenType.kwScanf)) {
        continue;
      }
      if (tokens[i].type == TokenType.identifier) {
        final varName = tokens[i].lexeme;
        if (!_symbolTable.symbolExists(varName)) {
          _registerDeclaration(varName, DataType.integer, true, nodeId);
        }
      }
    }
  }

  /// Gather declarations from AST
  void _gatherDeclarationsFromAST(ProgramNode ast) {
    // Process node-level declarations and function parameters
    for (final diagNode in ast.diagramNodes) {
      // Check for function parameters in terminal nodes
      // e.g., "Inicio Suma(x, y)" or "Inicio Factorial(n)"
      if (diagNode.nodeType == 'terminal' && diagNode.label != null) {
        _extractFunctionParameters(diagNode.label!, diagNode.diagramNodeId);
      }

      // Process statement-level declarations
      for (final stmt in diagNode.statements) {
        _gatherDeclarationsFromStatement(stmt, diagNode.diagramNodeId);
      }
    }
  }

  /// Gather declarations from a single statement recursively
  void _gatherDeclarationsFromStatement(StatementNode stmt, String nodeId) {
    if (stmt is DeclarationStatementNode) {
      if (stmt.isArray) {
        // Register as array if not already declared
        if (!_symbolTable.symbolExists(stmt.variableName)) {
          _symbolTable.declareSymbol(
            name: stmt.variableName,
            dataType: stmt.dataType,
            category: SymbolCategory.array,
            nodeId: nodeId,
            isInitialized: stmt.initializer != null,
            arrayDimensions: stmt.arraySize != null ? [stmt.arraySize!] : null,
          );
          _variableTypes[stmt.variableName] = stmt.dataType;
          _arrayElementTypes[stmt.variableName] = stmt.dataType;
        }
      } else {
        _registerDeclaration(
          stmt.variableName,
          stmt.dataType,
          stmt.initializer != null,
          nodeId,
        );
      }
    } else if (stmt is InputStatementNode) {
      for (final varNode in stmt.variables) {
        if (!_symbolTable.symbolExists(varNode.name)) {
          _registerDeclaration(
            varNode.name,
            _inputTypes[nodeId] ?? DataType.integer,
            true,
            nodeId,
          );
        }
      }
    } else if (stmt is ForStatementNode) {
      if (stmt.initializer is DeclarationStatementNode) {
        _gatherDeclarationsFromStatement(
            stmt.initializer as StatementNode, nodeId);
      }
      _gatherDeclarationsFromStatement(stmt.body, nodeId);
    } else if (stmt is WhileStatementNode) {
      _gatherDeclarationsFromStatement(stmt.body, nodeId);
    } else if (stmt is DoWhileStatementNode) {
      _gatherDeclarationsFromStatement(stmt.body, nodeId);
    } else if (stmt is IfStatementNode) {
      _gatherDeclarationsFromStatement(stmt.thenBranch, nodeId);
      if (stmt.elseBranch != null) {
        _gatherDeclarationsFromStatement(stmt.elseBranch!, nodeId);
      }
    } else if (stmt is BlockStatementNode) {
      for (final s in stmt.statements) {
        _gatherDeclarationsFromStatement(s, nodeId);
      }
    }
  }

  /// Extract declaration from node text
  void _extractDeclaration(String text, String nodeId) {
    final tokens = _lexer.tokenize(text, nodeId: nodeId);

    if (tokens.isEmpty) return;

    // Check for type keyword
    final firstToken = tokens.first;
    final dataType = _tokenToDataType(firstToken.type);

    if (dataType == null) return;

    // Look for variable name
    for (int i = 1; i < tokens.length; i++) {
      final token = tokens[i];
      if (token.type == TokenType.identifier) {
        final varName = token.lexeme;

        // Check for duplicate
        if (_symbolTable.symbolExists(varName)) {
          _errors
              .add(SemanticError.duplicateDeclaration(varName, nodeId: nodeId));
        } else {
          // Check if initialized (has '=')
          bool isInitialized = false;
          for (int j = i + 1; j < tokens.length; j++) {
            if (tokens[j].type == TokenType.opAssign) {
              isInitialized = true;
              break;
            }
            if (tokens[j].type == TokenType.comma ||
                tokens[j].type == TokenType.semicolon) {
              break;
            }
          }

          _registerDeclaration(varName, dataType, isInitialized, nodeId);
        }

        // Move to next variable (after comma)
        while (i < tokens.length && tokens[i].type != TokenType.comma) {
          i++;
        }
      }
    }
  }

  /// Register a declaration in the symbol table
  void _registerDeclaration(
    String name,
    DataType type,
    bool isInitialized,
    String? nodeId,
  ) {
    bool success = _symbolTable.declareSymbol(
      name: name,
      dataType: type,
      nodeId: nodeId,
      isInitialized: isInitialized,
    );

    if (!success) {
      _errors.add(CompilerError(
        code: CompilerErrorCode.duplicateDeclaration,
        message: tr('La variable \'{0}\' ya ha sido declarada.', [name]),
        phase: CompilerPhase.semantic,
        severity: CompilerSeverity.error,
        location: nodeId != null ? SourceLocation(nodeId: nodeId) : null,
      ));
    } else {
      _variableTypes[name] = type;
    }
  }

  /// Convert token type to data type
  DataType? _tokenToDataType(TokenType tokenType) {
    switch (tokenType) {
      case TokenType.kwInt:
      case TokenType.kwEntero:
        return DataType.integer;
      case TokenType.kwFloat:
      case TokenType.kwReal:
        return DataType.float;
      case TokenType.kwDouble:
        return DataType.double_;
      case TokenType.kwChar:
      case TokenType.kwCaracter:
        return DataType.char;
      case TokenType.kwBool:
      case TokenType.kwBooleano:
        return DataType.boolean;
      case TokenType.kwCadena:
        return DataType.string;
      case TokenType.kwVoid:
        return DataType.void_;
      default:
        return null;
    }
  }
}
