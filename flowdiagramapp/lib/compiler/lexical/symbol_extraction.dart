part of '../lexical_analyzer.dart';

/// Índice de la coma o el ";" que cierra la variable que empieza en [start], o
/// el final. No cuenta las comas de "{1, 2}", "f(a, b)" ni de los índices.
int endOfDeclarator(List<Token> tokens, int start) {
  const opening = {
    TokenType.leftParen,
    TokenType.leftBracket,
    TokenType.leftBrace,
  };
  const closing = {
    TokenType.rightParen,
    TokenType.rightBracket,
    TokenType.rightBrace,
  };
  var depth = 0;
  for (var i = start; i < tokens.length; i++) {
    final type = tokens[i].type;
    if (opening.contains(type)) depth++;
    if (closing.contains(type)) depth--;
    if (depth <= 0 &&
        (type == TokenType.comma || type == TokenType.semicolon)) {
      return i;
    }
  }
  return tokens.length;
}

/// Extracción de símbolos (variables y tipos) a partir de los tokens.
extension _LexerSymbolExtraction on DiagramLexicalAnalyzer {
  /// Extract symbols from lexical result and add to symbol table
  /// Supports multiple variable declarations: int a, b, c
  void _extractSymbols(NodeLexicalResult result, DiagramNode node) {
    final tokens = result.significantTokens;

    // Pattern: type identifier [= value] [, identifier [= value]]*
    // Examples: "int a", "int a, b, c", "int x = 5", "int a = 1, b = 2"
    for (int i = 0; i < tokens.length; i++) {
      final token = tokens[i];

      // Check for type keywords
      if (_isTypeKeyword(token.type)) {
        final dataType = _tokenTypeToDataType(token.type);
        int j = i + 1;

        // Parse all variable names after the type (comma-separated)
        while (j < tokens.length) {
          // Expect identifier
          if (tokens[j].type != TokenType.identifier) break;

          final nameToken = tokens[j];
          j++;

          // Check for array brackets: name[size] or name[rows][columns]
          final dimensions = <int>[];
          while (j < tokens.length && tokens[j].type == TokenType.leftBracket) {
            j++; // skip [
            final hasSize =
                j < tokens.length && tokens[j].type == TokenType.integerLiteral;
            dimensions.add(hasSize
                ? (tokens[j].value as int?) ??
                    int.tryParse(tokens[j].lexeme) ??
                    0
                : 0);
            // Skip any remaining tokens until ]
            while (
                j < tokens.length && tokens[j].type != TokenType.rightBracket) {
              j++;
            }
            if (j < tokens.length) j++; // skip ]
          }

          // Check if it's an initialization
          bool isInitialized = false;
          dynamic initialValue;

          if (j < tokens.length && tokens[j].type == TokenType.opAssign) {
            isInitialized = true;
            j++; // Skip =

            // Get the value (could be a literal, identifier, or expression)
            if (j < tokens.length) {
              initialValue = tokens[j].value ?? tokens[j].lexeme;
              // Skip to next comma or end
              j = endOfDeclarator(tokens, j);
            }
          }

          if (dimensions.isNotEmpty) {
            // Register as an array with its dimensions
            _symbolTable.declareSymbol(
              name: nameToken.lexeme,
              dataType: dataType,
              category: SymbolCategory.array,
              nodeId: node.id,
              line: nameToken.line,
              column: nameToken.column,
              isInitialized: isInitialized,
              initialValue: initialValue,
              arrayDimensions: dimensions,
            );
          } else {
            // Regular scalar variable
            _symbolTable.declareSymbol(
              name: nameToken.lexeme,
              dataType: dataType,
              nodeId: node.id,
              line: nameToken.line,
              column: nameToken.column,
              isInitialized: isInitialized,
              initialValue: initialValue,
            );
          }

          // Check for comma (more variables follow)
          if (j < tokens.length && tokens[j].type == TokenType.comma) {
            j++; // Skip comma and continue to next variable
          } else {
            break; // End of declaration
          }
        }

        // Move main index past the processed declaration
        i = j - 1;
        continue;
      }

      // Also check for assignments without explicit type (type inference)
      if (token.type == TokenType.identifier) {
        if (i + 1 < tokens.length && tokens[i + 1].type == TokenType.opAssign) {
          // If variable doesn't exist, infer type from value
          if (!_symbolTable.symbolExists(token.lexeme)) {
            DataType inferredType = DataType.integer; // Default

            if (i + 2 < tokens.length) {
              final valueToken = tokens[i + 2];
              inferredType = _inferTypeFromToken(valueToken);
            }

            _symbolTable.declareSymbol(
              name: token.lexeme,
              dataType: inferredType,
              nodeId: node.id,
              line: token.line,
              column: token.column,
              isInitialized: true,
            );
          } else {
            // Mark as initialized if already declared
            _symbolTable.markAsInitialized(token.lexeme);
          }
        } else {
          // Just using the variable, mark as used
          _symbolTable.markAsUsed(token.lexeme);
        }
      }
    }
  }

  bool _isTypeKeyword(TokenType type) {
    return type == TokenType.kwInt ||
        type == TokenType.kwFloat ||
        type == TokenType.kwDouble ||
        type == TokenType.kwChar ||
        type == TokenType.kwBool ||
        type == TokenType.kwVoid ||
        type == TokenType.kwEntero ||
        type == TokenType.kwReal ||
        type == TokenType.kwCaracter ||
        type == TokenType.kwCadena ||
        type == TokenType.kwBooleano;
  }

  DataType _tokenTypeToDataType(TokenType type) {
    switch (type) {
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
        return DataType.unknown;
    }
  }

  DataType _inferTypeFromToken(Token token) {
    switch (token.type) {
      case TokenType.integerLiteral:
        return DataType.integer;
      case TokenType.floatLiteral:
        return DataType.float;
      case TokenType.stringLiteral:
        return DataType.string;
      case TokenType.charLiteral:
        return DataType.char;
      case TokenType.booleanLiteral:
        return DataType.boolean;
      default:
        return DataType.unknown;
    }
  }
}
