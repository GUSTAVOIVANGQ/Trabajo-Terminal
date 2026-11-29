part of '../lexical_analyzer.dart';

/// Escaneo carácter por carácter: cadenas, números, identificadores y operadores.
extension _LexerTokenScanning on DiagramLexicalAnalyzer {
  /// Scan the next token
  Token? _scanToken() {
    _skipWhitespace();

    if (_isAtEnd()) return null;

    final startLine = _line;
    final startColumn = _column;
    final char = _advance();

    // Check for two-character operators
    if (!_isAtEnd()) {
      final twoChar = char + _peek();
      if (DiagramLexicalAnalyzer._twoCharOperators.containsKey(twoChar)) {
        _advance();
        return Token(
          type: DiagramLexicalAnalyzer._twoCharOperators[twoChar]!,
          lexeme: twoChar,
          line: startLine,
          column: startColumn,
          nodeId: _currentNodeId,
        );
      }
    }

    // Format specifier (for printf/scanf) vs modulo operator
    // This needs careful handling because % is used for both:
    // - Format specifiers: %d, %f, %s, %+5.2f, etc.
    // - Modulo operator: a % b
    if (char == '%') {
      if (!_isAtEnd()) {
        final nextChar = _peek();
        // Format specifiers MUST start with (immediately after %):
        // - A conversion specifier: d, i, o, u, x, X, e, E, f, F, g, G, a, A, c, s, p, n, %, l, h
        // - A format flag: +, -, #, 0 (NOT space - too ambiguous with modulo)
        // - A digit for width: %5d, %10s
        // - A precision specifier: %.2f
        //
        // Space is intentionally NOT supported as a flag because:
        // "a % b" and "a % 0" should be modulo, not format specifier
        if (_isFormatConversionChar(nextChar)) {
          // Direct conversion specifier: %d, %f, %s, etc.
          return _scanFormatSpecifier(startLine, startColumn);
        } else if ('+-#0'.contains(nextChar)) {
          // Format flags (excluding space to avoid ambiguity)
          return _scanFormatSpecifier(startLine, startColumn);
        } else if (_isDigit(nextChar)) {
          // Width specifier: %5d, %10s (but nextChar must be non-zero digit to avoid %0 being confused with operand 0)
          // Actually, %0d is valid for zero-padding, so we need to check further
          // Look ahead: if digit is followed by another digit or a format char, it's a format
          if (_position + 1 < _text.length) {
            final charAfter = _text[_position + 1];
            if (_isDigit(charAfter) ||
                _isFormatConversionChar(charAfter) ||
                charAfter == '.') {
              return _scanFormatSpecifier(startLine, startColumn);
            }
          }
          // If it's just a single digit followed by non-format char, it might be modulo
          // e.g., "x % 5" where 5 is the operand
        } else if (nextChar == '.') {
          // Precision specifier: %.2f
          return _scanFormatSpecifier(startLine, startColumn);
        }
        // Space and other characters after % means it's modulo
      }
      // Otherwise it's the modulo operator
      return Token(
        type: TokenType.opModulo,
        lexeme: char,
        line: startLine,
        column: startColumn,
        nodeId: _currentNodeId,
      );
    }

    // Check for single-character tokens
    if (DiagramLexicalAnalyzer._singleCharTokens.containsKey(char)) {
      return Token(
        type: DiagramLexicalAnalyzer._singleCharTokens[char]!,
        lexeme: char,
        line: startLine,
        column: startColumn,
        nodeId: _currentNodeId,
      );
    }

    // String literals
    if (char == '"' || char == "'") {
      return _scanString(char, startLine, startColumn);
    }

    // Numbers
    if (_isDigit(char)) {
      return _scanNumber(char, startLine, startColumn);
    }

    // Identifiers and keywords
    if (_isAlpha(char)) {
      return _scanIdentifier(char, startLine, startColumn);
    }

    // Unknown character
    _errors.add(LexicalError.unexpectedCharacter(
      char,
      SourceLocation(
        line: startLine,
        column: startColumn,
        nodeId: _currentNodeId,
      ),
    ));

    return Token(
      type: TokenType.unknown,
      lexeme: char,
      line: startLine,
      column: startColumn,
      nodeId: _currentNodeId,
    );
  }

  /// Skip whitespace and track line/column
  void _skipWhitespace() {
    while (!_isAtEnd()) {
      final char = _peek();
      switch (char) {
        case ' ':
        case '\t':
        case '\r':
          _advance();
          break;
        case '\n':
          _line++;
          _column = 0;
          _advance();
          break;
        case '/':
          if (_peekNext() == '/') {
            // Single-line comment
            while (!_isAtEnd() && _peek() != '\n') {
              _advance();
            }
          } else if (_peekNext() == '*') {
            // Multi-line comment
            _advance(); // /
            _advance(); // *
            while (!_isAtEnd() && !(_peek() == '*' && _peekNext() == '/')) {
              if (_peek() == '\n') {
                _line++;
                _column = 0;
              }
              _advance();
            }
            if (!_isAtEnd()) {
              _advance(); // *
              _advance(); // /
            }
          } else {
            return;
          }
          break;
        default:
          return;
      }
    }
  }

  /// Scan a string literal
  Token _scanString(String quote, int startLine, int startColumn) {
    final buffer = StringBuffer();

    while (!_isAtEnd() && _peek() != quote) {
      if (_peek() == '\n') {
        _errors.add(LexicalError.unterminatedString(
          SourceLocation(
            line: startLine,
            column: startColumn,
            nodeId: _currentNodeId,
          ),
        ));
        break;
      }

      // Handle escape sequences
      if (_peek() == '\\' && !_isAtEnd()) {
        _advance(); // Skip backslash
        final escaped = _advance();
        switch (escaped) {
          case 'n':
            buffer.write('\n');
            break;
          case 't':
            buffer.write('\t');
            break;
          case 'r':
            buffer.write('\r');
            break;
          case '\\':
            buffer.write('\\');
            break;
          case '"':
            buffer.write('"');
            break;
          case "'":
            buffer.write("'");
            break;
          case '0':
            buffer.write('\x00');
            break;
          default:
            buffer.write(escaped);
        }
      } else {
        buffer.write(_advance());
      }
    }

    if (!_isAtEnd() && _peek() == quote) {
      _advance(); // Closing quote
    } else if (_isAtEnd()) {
      // Reached end of input without closing quote
      _errors.add(LexicalError.unterminatedString(
        SourceLocation(
          line: startLine,
          column: startColumn,
          nodeId: _currentNodeId,
        ),
      ));
    }

    final value = buffer.toString();
    final lexeme = quote + value + quote;

    // Determine if it's a char or string literal
    final type = (quote == "'" && value.length == 1)
        ? TokenType.charLiteral
        : TokenType.stringLiteral;

    return Token(
      type: type,
      lexeme: lexeme,
      line: startLine,
      column: startColumn,
      nodeId: _currentNodeId,
      value: value,
    );
  }

  /// Scan a number (integer or float)
  Token _scanNumber(String firstChar, int startLine, int startColumn) {
    final buffer = StringBuffer(firstChar);
    bool isFloat = false;

    // Consume digits
    while (!_isAtEnd() && _isDigit(_peek())) {
      buffer.write(_advance());
    }

    // Check for decimal point
    if (!_isAtEnd() && _peek() == '.' && _isDigit(_peekNext())) {
      isFloat = true;
      buffer.write(_advance()); // .

      while (!_isAtEnd() && _isDigit(_peek())) {
        buffer.write(_advance());
      }
    }

    // Check for exponent
    if (!_isAtEnd() && (_peek() == 'e' || _peek() == 'E')) {
      isFloat = true;
      buffer.write(_advance()); // e/E

      if (!_isAtEnd() && (_peek() == '+' || _peek() == '-')) {
        buffer.write(_advance());
      }

      while (!_isAtEnd() && _isDigit(_peek())) {
        buffer.write(_advance());
      }
    }

    // Check for float suffix
    if (!_isAtEnd() && (_peek() == 'f' || _peek() == 'F')) {
      isFloat = true;
      buffer.write(_advance());
    }

    final lexeme = buffer.toString();

    try {
      final value = isFloat ? double.parse(lexeme) : int.parse(lexeme);

      return Token(
        type: isFloat ? TokenType.floatLiteral : TokenType.integerLiteral,
        lexeme: lexeme,
        line: startLine,
        column: startColumn,
        nodeId: _currentNodeId,
        value: value,
      );
    } catch (e) {
      _errors.add(LexicalError.invalidNumber(
        lexeme,
        SourceLocation(
          line: startLine,
          column: startColumn,
          nodeId: _currentNodeId,
        ),
      ));

      return Token(
        type: TokenType.unknown,
        lexeme: lexeme,
        line: startLine,
        column: startColumn,
        nodeId: _currentNodeId,
      );
    }
  }

  /// Scan an identifier or keyword
  Token _scanIdentifier(String firstChar, int startLine, int startColumn) {
    final buffer = StringBuffer(firstChar);

    while (!_isAtEnd() && _isAlphaNumeric(_peek())) {
      buffer.write(_advance());
    }

    final lexeme = buffer.toString();
    final lowerLexeme = lexeme.toLowerCase();

    // Check if it's a C keyword
    if (DiagramLexicalAnalyzer._cKeywords.containsKey(lowerLexeme)) {
      return Token(
        type: DiagramLexicalAnalyzer._cKeywords[lowerLexeme]!,
        lexeme: lexeme,
        line: startLine,
        column: startColumn,
        nodeId: _currentNodeId,
        value: lowerLexeme == 'true'
            ? true
            : (lowerLexeme == 'false' ? false : null),
      );
    }

    // Check if it's a Spanish keyword
    if (DiagramLexicalAnalyzer._spanishKeywords.containsKey(lowerLexeme)) {
      return Token(
        type: DiagramLexicalAnalyzer._spanishKeywords[lowerLexeme]!,
        lexeme: lexeme,
        line: startLine,
        column: startColumn,
        nodeId: _currentNodeId,
        value: lowerLexeme == 'verdadero'
            ? true
            : (lowerLexeme == 'falso' ? false : null),
      );
    }

    // It's an identifier
    return Token(
      type: TokenType.identifier,
      lexeme: lexeme,
      line: startLine,
      column: startColumn,
      nodeId: _currentNodeId,
    );
  }

  /// Scan a format specifier (%d, %f, %s, etc.)
  Token _scanFormatSpecifier(int startLine, int startColumn) {
    final buffer = StringBuffer('%');

    // Optional flags
    while (!_isAtEnd() && '+-# 0'.contains(_peek())) {
      buffer.write(_advance());
    }

    // Optional width
    while (!_isAtEnd() && _isDigit(_peek())) {
      buffer.write(_advance());
    }

    // Optional precision
    if (!_isAtEnd() && _peek() == '.') {
      buffer.write(_advance());
      while (!_isAtEnd() && _isDigit(_peek())) {
        buffer.write(_advance());
      }
    }

    // Length modifier
    while (!_isAtEnd() && 'hlL'.contains(_peek())) {
      buffer.write(_advance());
    }

    // Conversion specifier
    if (!_isAtEnd() && 'diouxXeEfFgGaAcspn%'.contains(_peek())) {
      buffer.write(_advance());
    }

    return Token(
      type: TokenType.formatSpecifier,
      lexeme: buffer.toString(),
      line: startLine,
      column: startColumn,
      nodeId: _currentNodeId,
    );
  }

  // Helper methods

  bool _isAtEnd() => _position >= _text.length;

  String _peek() => _isAtEnd() ? '\x00' : _text[_position];

  String _peekNext() =>
      _position + 1 >= _text.length ? '\x00' : _text[_position + 1];

  String _advance() {
    final char = _text[_position++];
    _column++;
    return char;
  }

  bool _isDigit(String char) =>
      char.codeUnitAt(0) >= 48 && char.codeUnitAt(0) <= 57;

  bool _isAlpha(String char) {
    final code = char.codeUnitAt(0);
    return (code >= 65 && code <= 90) || // A-Z
        (code >= 97 && code <= 122) || // a-z
        char == '_';
  }

  bool _isAlphaNumeric(String char) => _isAlpha(char) || _isDigit(char);

  /// Check if character is a valid printf format conversion specifier
  /// Valid specifiers: d, i, o, u, x, X, e, E, f, F, g, G, a, A, c, s, p, n, %
  bool _isFormatConversionChar(String char) {
    return 'diouxXeEfFgGaAcspn%lh'.contains(char);
  }
}
