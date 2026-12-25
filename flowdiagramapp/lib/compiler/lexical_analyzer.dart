/// Lexical Analyzer for FlowCode Diagram Compiler
/// Tokenizes text content from diagram nodes
///
/// This is part of the source-to-source compiler that transforms
/// flowchart diagrams into C code through proper compilation phases.

import '../models/diagram_node.dart';
import '../models/flow_keywords.dart';
import '../l10n/app_text.dart';
import 'token.dart';
import 'symbol_table.dart';
import 'compiler_errors.dart';

part 'lexical/lexical_results.dart';
part 'lexical/symbol_extraction.dart';
part 'lexical/token_scanning.dart';

/// Main Lexical Analyzer for Flowchart Diagrams
class DiagramLexicalAnalyzer {
  /// Keywords in C
  static const Map<String, TokenType> _cKeywords = {
    'int': TokenType.kwInt,
    'float': TokenType.kwFloat,
    'double': TokenType.kwDouble,
    'char': TokenType.kwChar,
    'bool': TokenType.kwBool,
    'void': TokenType.kwVoid,
    'const': TokenType.kwConst,
    'if': TokenType.kwIf,
    'else': TokenType.kwElse,
    'while': TokenType.kwWhile,
    'for': TokenType.kwFor,
    'do': TokenType.kwDo,
    'switch': TokenType.kwSwitch,
    'case': TokenType.kwCase,
    'default': TokenType.kwDefault,
    'break': TokenType.kwBreak,
    'continue': TokenType.kwContinue,
    'return': TokenType.kwReturn,
    'printf': TokenType.kwPrintf,
    'scanf': TokenType.kwScanf,
    'true': TokenType.booleanLiteral,
    'false': TokenType.booleanLiteral,
  };

  /// Keywords in Spanish (flowchart specific)
  static const Map<String, TokenType> _spanishKeywords = {
    'leer': TokenType.kwLeer,
    'mostrar': TokenType.kwMostrar,
    'escribir': TokenType.kwEscribir,
    'imprimir': TokenType.kwImprimir,
    'ingresar': TokenType.kwIngresar,
    'entero': TokenType.kwEntero,
    'real': TokenType.kwReal,
    'caracter': TokenType.kwCaracter,
    'cadena': TokenType.kwCadena,
    'booleano': TokenType.kwBooleano,
    'verdadero': TokenType.booleanLiteral,
    'falso': TokenType.booleanLiteral,
    'si': TokenType.kwSi,
    'sino': TokenType.kwSino,
    'mientras': TokenType.kwMientras,
    'para': TokenType.kwPara,
    'hacer': TokenType.kwHacer,
    'hasta': TokenType.kwHasta,
    'retornar': TokenType.kwRetornar,
  };

  /// Two-character operators
  static const Map<String, TokenType> _twoCharOperators = {
    '++': TokenType.opIncrement,
    '--': TokenType.opDecrement,
    '+=': TokenType.opPlusAssign,
    '-=': TokenType.opMinusAssign,
    '*=': TokenType.opMultiplyAssign,
    '/=': TokenType.opDivideAssign,
    '%=': TokenType.opModuloAssign,
    '==': TokenType.opEqual,
    '!=': TokenType.opNotEqual,
    '<=': TokenType.opLessEqual,
    '>=': TokenType.opGreaterEqual,
    '&&': TokenType.opAnd,
    '||': TokenType.opOr,
    '<<': TokenType.opShiftLeft,
    '>>': TokenType.opShiftRight,
    '->': TokenType.arrow,
  };

  /// Single-character operators and delimiters
  /// Note: '%' is handled separately to distinguish modulo from format specifiers
  static const Map<String, TokenType> _singleCharTokens = {
    '+': TokenType.opPlus,
    '-': TokenType.opMinus,
    '*': TokenType.opMultiply,
    '/': TokenType.opDivide,
    // '%' handled separately - can be modulo or format specifier
    '=': TokenType.opAssign,
    '<': TokenType.opLess,
    '>': TokenType.opGreater,
    '!': TokenType.opNot,
    '&': TokenType.opBitAnd,
    '|': TokenType.opBitOr,
    '^': TokenType.opBitXor,
    '~': TokenType.opBitNot,
    '(': TokenType.leftParen,
    ')': TokenType.rightParen,
    '{': TokenType.leftBrace,
    '}': TokenType.rightBrace,
    '[': TokenType.leftBracket,
    ']': TokenType.rightBracket,
    ';': TokenType.semicolon,
    ',': TokenType.comma,
    ':': TokenType.colon,
    '.': TokenType.dot,
    '?': TokenType.questionMark,
  };

  /// The symbol table being built
  late SymbolTable _symbolTable;

  /// Current position in the text
  int _position = 0;

  /// Current line number
  int _line = 1;

  /// Current column number
  int _column = 1;

  /// The text being tokenized
  String _text = '';

  /// Current node ID
  String? _currentNodeId;

  /// Errors collected during analysis
  final List<LexicalError> _errors = [];

  DiagramLexicalAnalyzer();

  /// Analyze an entire diagram
  DiagramLexicalResult analyzeDiagram(
    List<DiagramNode> nodes,
    List<Connection> connections,
  ) {
    _symbolTable = SymbolTable();
    final nodeResults = <NodeLexicalResult>[];
    final allErrors = <LexicalError>[];

    // Analyze each node
    for (final node in nodes) {
      if (node.text.trim().isNotEmpty) {
        final result = analyzeNode(node);
        nodeResults.add(result);
        // El texto de inicio/fin no es código: "Início" no es un error.
        if (node.type != NodeType.terminal) {
          allErrors.addAll(result.errors);
        }

        // Extract variable declarations and add to symbol table
        _extractSymbols(result, node);
      }
    }

    return DiagramLexicalResult(
      nodeResults: nodeResults,
      symbolTable: _symbolTable,
      errors: allErrors,
    );
  }

  /// Analyze a single node
  NodeLexicalResult analyzeNode(DiagramNode node) {
    _currentNodeId = node.id;

    final tokens = tokenizeNode(node);

    return NodeLexicalResult(
      nodeId: node.id,
      nodeType: node.type,
      originalText: node.text,
      tokens: tokens,
      errors: List.from(_errors),
    );
  }

  /// Normaliza el texto del nodo según su tipo
  /// Para nodos de decisión, quita los signos de interrogación
  String _normalizeText(String text, NodeType nodeType) {
    if (nodeType == NodeType.decision) {
      // Quitar signos de interrogación al inicio y al final
      // Esto permite que el compilador acepte tanto "¿b > c?" como "b > c"
      return text.replaceAll('¿', '').replaceAll('?', '').trim();
    }
    return text;
  }

  /// Tokenize a diagram node (with automatic text normalization)
  List<Token> tokenizeNode(DiagramNode node) {
    final normalizedText = _normalizeText(node.text, node.type);
    final tokens = tokenize(normalizedText, nodeId: node.id);
    return node.type == NodeType.data
        ? _markDataVerb(tokens, normalizedText)
        : tokens;
  }

  /// Convierte el verbo inicial de un nodo de datos ("Read x", "Show x") en
  /// palabra clave.
  ///
  /// Solo se hace en esa posición porque fuera de ella son nombres de variable
  /// válidos: "int input" debe seguir funcionando.
  List<Token> _markDataVerb(List<Token> tokens, String text) {
    if (tokens.isEmpty || tokens.first.type != TokenType.identifier) {
      return tokens;
    }
    final TokenType type;
    switch (FlowKeywords.dataVerb(text)) {
      case DataVerb.read:
        type = TokenType.kwLeer;
        break;
      case DataVerb.write:
        type = TokenType.kwMostrar;
        break;
      case DataVerb.returns:
        type = TokenType.kwRetornar;
        break;
      case null:
        return tokens;
    }
    final verb = tokens.first;
    return [
      Token(
        type: type,
        lexeme: verb.lexeme,
        line: verb.line,
        column: verb.column,
        nodeId: verb.nodeId,
      ),
      ...tokens.skip(1),
    ];
  }

  /// Tokenize a string of text
  List<Token> tokenize(String text, {String? nodeId}) {
    _text = text;
    _position = 0;
    _line = 1;
    _column = 1;
    _currentNodeId = nodeId;
    _errors.clear();

    final tokens = <Token>[];

    while (!_isAtEnd()) {
      final token = _scanToken();
      if (token != null) {
        tokens.add(token);
      }
    }

    // Add end of input token
    tokens.add(Token(
      type: TokenType.endOfInput,
      lexeme: '',
      line: _line,
      column: _column,
      nodeId: nodeId,
    ));

    return tokens;
  }

  /// Validate that an identifier follows C naming conventions
  static bool isValidCIdentifier(String identifier) {
    if (identifier.isEmpty) return false;

    // Must start with letter or underscore
    if (!RegExp(r'^[a-zA-Z_]').hasMatch(identifier)) return false;

    // Rest must be alphanumeric or underscore
    if (!RegExp(r'^[a-zA-Z_][a-zA-Z0-9_]*$').hasMatch(identifier)) return false;

    // Cannot be a C keyword
    if (_cKeywords.containsKey(identifier.toLowerCase())) return false;

    return true;
  }

  /// Get all C keywords
  static Set<String> get cKeywords => _cKeywords.keys.toSet();

  /// Get all Spanish keywords
  static Set<String> get spanishKeywords => _spanishKeywords.keys.toSet();
}
