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
        final text = node.text.trim().toLowerCase();
        final isInput = text.startsWith('leer') ||
            text.startsWith('ingresar') ||
            text.startsWith('scanf');
        if (isInput) {
          _extractImplicitDeclarationsFromData(node.text, node.id);
        }
      }
    }
  }

  /// Extract function parameters from terminal node text
  /// Handles patterns like "Inicio Suma(x, y)" or "Inicio Factorial(n)"
  void _extractFunctionParameters(String text, String nodeId) {
    // Look for function definition pattern: "Inicio FuncName(param1, param2, ...)"
    final funcMatch =
        RegExp(r'Inicio\s+(\w+)\s*\(([^)]*)\)', caseSensitive: false)
            .firstMatch(text);
    if (funcMatch != null) {
      final funcName = funcMatch.group(1)!;
      final paramsStr = funcMatch.group(2)!;

      // Register the function in the function return types (default to int)
      _functionReturnTypes[funcName] = DataType.integer;

      // Parse parameters
      if (paramsStr.trim().isNotEmpty) {
        final params = paramsStr
            .split(',')
            .map((p) => p.trim())
            .where((p) => p.isNotEmpty);
        for (final param in params) {
          // Handle pointer parameters like "int *x", "int* x", "int * x"
          // First, normalize: remove asterisks from type and name separately
          String normalizedParam = param;

          // Check if it's a pointer parameter
          bool isPointer = param.contains('*');

          // Remove asterisks for parsing, but remember it's a pointer
          normalizedParam = param.replaceAll('*', ' ').trim();
          normalizedParam = normalizedParam.replaceAll(
              RegExp(r'\s+'), ' '); // Normalize spaces

          // Parameters can be "type name" or just "name"
          final parts = normalizedParam
              .split(RegExp(r'\s+'))
              .where((p) => p.isNotEmpty)
              .toList();

          String paramName;
          DataType paramType = DataType.integer; // Default type

          if (parts.length >= 2) {
            // Has type: "int x" (after removing asterisks)
            paramType = _stringToDataType(parts[0]) ?? DataType.integer;
            paramName = parts.last;
          } else if (parts.length == 1) {
            // Just name: "x"
            paramName = parts[0];
          } else {
            continue;
          }

          // Clean any remaining asterisks from parameter name (shouldn't happen after normalization)
          paramName = paramName.replaceAll('*', '').trim();

          // Skip empty names
          if (paramName.isEmpty) continue;

          // Register parameter as a variable (for pointers, register the dereferenced name)
          if (!_symbolTable.symbolExists(paramName)) {
            _registerDeclaration(paramName, paramType, true, nodeId);
          }

          // If it's a pointer, also note this for type checking purposes
          if (isPointer) {
            // Store pointer type information
            _variableTypes[paramName] = paramType;
          }
        }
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
            message: "La variable '\$varName' ya ha sido declarada.",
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
    return _stringToDataType(m.group(1)!);
  }

  /// Extract implicit declarations from data input nodes
  void _extractImplicitDeclarationsFromData(String text, String nodeId) {
    final tokens = _lexer.tokenize(text, nodeId: nodeId);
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

  /// Convert string type name to DataType
  DataType? _stringToDataType(String typeName) {
    switch (typeName.toLowerCase()) {
      case 'int':
      case 'entero':
        return DataType.integer;
      case 'float':
      case 'real':
        return DataType.float;
      case 'double':
        return DataType.double_;
      case 'char':
      case 'caracter':
        return DataType.char;
      case 'bool':
      case 'booleano':
        return DataType.boolean;
      case 'string':
      case 'cadena':
        return DataType.string;
      case 'void':
        return DataType.void_;
      default:
        return null;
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
            DataType.integer,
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
        message: "La variable '\$name' ya ha sido declarada.",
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
