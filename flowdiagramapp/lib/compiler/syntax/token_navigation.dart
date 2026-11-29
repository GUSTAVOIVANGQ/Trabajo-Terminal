part of '../syntax_analyzer.dart';

/// Navegación sobre la lista de tokens, registro de errores y recuperación.
extension _SyntaxTokenNavigation on DiagramSyntaxAnalyzer {
  // ============================================
  // HELPER METHODS
  // ============================================

  /// Check if at end of tokens
  bool _isAtEnd() => _current >= _tokens.length;

  /// Get current token
  Token _peek() => _isAtEnd()
      ? const Token(
          type: TokenType.endOfInput,
          lexeme: '',
          line: 0,
          column: 0,
        )
      : _tokens[_current];

  /// Get previous token
  Token _previous() => _tokens[_current - 1];

  /// Check if current token matches type
  bool _check(TokenType type) => !_isAtEnd() && _peek().type == type;

  /// Check if next token matches type
  bool _checkNext(TokenType type) {
    if (_current + 1 >= _tokens.length) return false;
    return _tokens[_current + 1].type == type;
  }

  /// Advance to next token
  Token _advance() {
    if (!_isAtEnd()) _current++;
    return _previous();
  }

  /// Match and consume any of the given token types
  bool _match(List<TokenType> types) {
    for (final type in types) {
      if (_check(type)) {
        _advance();
        return true;
      }
    }
    return false;
  }

  /// Get current source position
  SourcePosition _getPosition() {
    if (_isAtEnd()) {
      return _tokens.isNotEmpty
          ? SourcePosition.fromToken(_tokens.last)
          : const SourcePosition(line: 1, column: 1);
    }
    return SourcePosition.fromToken(_peek());
  }

  /// Add a syntax error
  void _addError(
      CompilerErrorCode code, String message, SourcePosition position) {
    _errors.add(SyntaxError(
      code: code,
      message: message,
      location: SourceLocation(
        line: position.line,
        column: position.column,
        nodeId: _currentNodeId,
      ),
    ));
  }

  /// Synchronize after error (skip to next statement)
  void _synchronize() {
    _advance();

    while (!_isAtEnd()) {
      if (_previous().type == TokenType.semicolon) return;

      switch (_peek().type) {
        case TokenType.kwInt:
        case TokenType.kwFloat:
        case TokenType.kwDouble:
        case TokenType.kwChar:
        case TokenType.kwBool:
        case TokenType.kwIf:
        case TokenType.kwWhile:
        case TokenType.kwFor:
        case TokenType.kwReturn:
        case TokenType.kwLeer:
        case TokenType.kwMostrar:
        case TokenType.kwEntero:
        case TokenType.kwReal:
        case TokenType.kwSi:
        case TokenType.kwMientras:
        case TokenType.kwPara:
        case TokenType.kwRetornar:
          return;
        default:
          _advance();
      }
    }
  }
}
