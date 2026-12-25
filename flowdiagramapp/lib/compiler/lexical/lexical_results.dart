part of '../lexical_analyzer.dart';

// Resultados del análisis léxico por nodo y por diagrama.

/// Result of lexical analysis for a single node
class NodeLexicalResult {
  /// The ID of the analyzed node
  final String nodeId;

  /// The type of the analyzed node
  final NodeType nodeType;

  /// The original text content
  final String originalText;

  /// The tokens extracted from the node
  final List<Token> tokens;

  /// Errors encountered during tokenization
  final List<LexicalError> errors;

  /// Whether the tokenization was successful
  bool get isSuccess => errors.isEmpty;

  /// The significant tokens (excluding whitespace and comments)
  List<Token> get significantTokens =>
      tokens.where((t) => t.isSignificant).toList();

  const NodeLexicalResult({
    required this.nodeId,
    required this.nodeType,
    required this.originalText,
    required this.tokens,
    required this.errors,
  });

  @override
  String toString() {
    return 'NodeLexicalResult(nodeId: $nodeId, tokens: ${tokens.length}, errors: ${errors.length})';
  }
}

/// Result of lexical analysis for the entire diagram
class DiagramLexicalResult {
  /// Results for each node
  final List<NodeLexicalResult> nodeResults;

  /// The symbol table built during analysis
  final SymbolTable symbolTable;

  /// All errors from all nodes
  final List<LexicalError> errors;

  /// All tokens from all nodes
  List<Token> get allTokens => nodeResults.expand((r) => r.tokens).toList();

  /// Whether the entire analysis was successful
  bool get isSuccess => errors.isEmpty;

  /// Number of tokens extracted
  int get tokenCount => allTokens.length;

  const DiagramLexicalResult({
    required this.nodeResults,
    required this.symbolTable,
    required this.errors,
  });

  @override
  String toString() {
    return 'DiagramLexicalResult(nodes: ${nodeResults.length}, tokens: $tokenCount, errors: ${errors.length})';
  }

  /// Generate a detailed report
  String generateReport() {
    final buffer = StringBuffer();

    buffer
        .writeln('═══════════════════════════════════════════════════════════');
    buffer.writeln(tr('        REPORTE DE ANÁLISIS LÉXICO'));
    buffer
        .writeln('═══════════════════════════════════════════════════════════');
    buffer.writeln('');
    buffer.writeln(tr('📊 Resumen:'));
    buffer.writeln(tr('   • Nodos analizados: {0}', [nodeResults.length]));
    buffer.writeln(tr('   • Tokens extraídos: {0}', [tokenCount]));
    buffer.writeln(tr('   • Errores encontrados: {0}', [errors.length]));
    buffer
        .writeln(tr('   • Símbolos en tabla: {0}', [symbolTable.symbolCount]));
    buffer.writeln('');

    if (errors.isNotEmpty) {
      buffer.writeln(tr('❌ Errores:'));
      for (final error in errors) {
        buffer.writeln('   ${error.toString()}');
      }
      buffer.writeln('');
    }

    buffer.writeln(tr('📝 Tokens por nodo:'));
    for (final result in nodeResults) {
      buffer.writeln('');
      buffer.writeln(
          tr('   Nodo: {0} ({1})', [result.nodeId, result.nodeType.name]));
      buffer.writeln(tr('   Texto: "{0}"', [result.originalText]));
      buffer.writeln(tr('   Tokens:'));
      for (final token in result.significantTokens) {
        buffer.writeln('      ${token.toShortString()}');
      }
    }

    buffer.writeln('');
    buffer.writeln(tr('📋 Tabla de Símbolos:'));
    buffer.writeln(symbolTable.toString());

    buffer
        .writeln('═══════════════════════════════════════════════════════════');

    return buffer.toString();
  }
}
