/// Syntax Analyzer for FlowCode Diagram Compiler
/// Implements Recursive Descent Parser for expression and statement parsing
///
/// This is part of the source-to-source compiler that transforms
/// flowchart diagrams into C code through proper compilation phases.

import '../models/diagram_node.dart';
import '../models/flow_keywords.dart';
import 'program_flow.dart';
import 'token.dart';
import 'symbol_table.dart';
import 'ast_nodes.dart';
import 'compiler_errors.dart';
import 'lexical_analyzer.dart';
import '../l10n/app_text.dart';

part 'syntax/node_parsing.dart';
part 'syntax/statement_parsing.dart';
part 'syntax/expression_parsing.dart';
part 'syntax/token_navigation.dart';

/// Result of syntactic analysis for a single node
class NodeSyntaxResult {
  final String nodeId;
  final String nodeType;
  final List<StatementNode> statements;
  final List<CompilerError> errors;
  final bool isValid;

  const NodeSyntaxResult({
    required this.nodeId,
    required this.nodeType,
    required this.statements,
    required this.errors,
    required this.isValid,
  });
}

/// Result of syntactic analysis for the entire diagram
class SyntaxAnalysisResult {
  final ProgramNode? ast;
  final List<NodeSyntaxResult> nodeResults;
  final List<CompilerError> errors;
  final bool isValid;
  final Duration analysisTime;

  const SyntaxAnalysisResult({
    this.ast,
    required this.nodeResults,
    required this.errors,
    required this.isValid,
    required this.analysisTime,
  });

  /// Get total statement count
  int get totalStatements =>
      nodeResults.fold(0, (sum, r) => sum + r.statements.length);

  /// Get error count by severity
  int getErrorCount(CompilerSeverity severity) =>
      errors.where((e) => e.severity == severity).length;
}

/// Syntactic Analyzer using Recursive Descent Parsing
class DiagramSyntaxAnalyzer {
  late List<Token> _tokens;
  int _current = 0;
  final List<CompilerError> _errors = [];
  String? _currentNodeId;
  final DiagramLexicalAnalyzer _lexicalAnalyzer;

  DiagramSyntaxAnalyzer() : _lexicalAnalyzer = DiagramLexicalAnalyzer();

  /// Analyze a complete diagram
  SyntaxAnalysisResult analyzeDiagram(
    List<DiagramNode> nodes,
    List<Connection> connections,
  ) {
    final stopwatch = Stopwatch()..start();
    _errors.clear();

    final nodeResults = <NodeSyntaxResult>[];
    final diagramASTNodes = <DiagramASTNode>[];
    final globalDeclarations = <DeclarationStatementNode>[];

    for (final node in nodes) {
      final result = analyzeNode(node);
      nodeResults.add(result);

      if (result.isValid) {
        diagramASTNodes.add(DiagramASTNode(
          diagramNodeId: node.id,
          nodeType: node.type.name,
          statements: result.statements,
          label: node.text,
          position: const SourcePosition(line: 1, column: 1),
        ));

        // Collect global declarations from process nodes
        for (final stmt in result.statements) {
          if (stmt is DeclarationStatementNode) {
            globalDeclarations.add(stmt);
          }
        }
      }
    }

    stopwatch.stop();

    final allErrors = [
      ..._errors,
      ...nodeResults.expand((r) => r.errors),
    ];

    final hasErrors = allErrors.any((e) =>
        e.severity == CompilerSeverity.error ||
        e.severity == CompilerSeverity.fatal);

    ProgramNode? ast;
    if (!hasErrors) {
      ast = ProgramNode(
        diagramNodes: diagramASTNodes,
        globalDeclarations: globalDeclarations,
        position: const SourcePosition(line: 1, column: 1),
      );
    }

    return SyntaxAnalysisResult(
      ast: ast,
      nodeResults: nodeResults,
      errors: allErrors,
      isValid: !hasErrors,
      analysisTime: stopwatch.elapsed,
    );
  }

  /// Analyze a single diagram node
  NodeSyntaxResult analyzeNode(DiagramNode node) {
    _currentNodeId = node.id;
    _errors.clear();

    // Skip empty nodes or terminal nodes
    if (node.text.trim().isEmpty || node.type == NodeType.terminal) {
      return NodeSyntaxResult(
        nodeId: node.id,
        nodeType: node.type.name,
        statements: [],
        errors: [],
        isValid: true,
      );
    }

    // Tokenize the node content (with automatic normalization for decision nodes)
    final tokens = _lexicalAnalyzer.tokenizeNode(node);
    final significantTokens =
        joinStructTokens(tokens.where((t) => t.isSignificant).toList());

    if (significantTokens.isEmpty) {
      return NodeSyntaxResult(
        nodeId: node.id,
        nodeType: node.type.name,
        statements: [],
        errors: [],
        isValid: true,
      );
    }

    // Parse based on node type
    final statements = _parseNodeContent(node, significantTokens);

    return NodeSyntaxResult(
      nodeId: node.id,
      nodeType: node.type.name,
      statements: statements,
      errors: List.from(_errors),
      isValid: _errors.every((e) =>
          e.severity != CompilerSeverity.error &&
          e.severity != CompilerSeverity.fatal),
    );
  }

  // ============================================
  // PUBLIC API - EXPRESSION PARSING
  // ============================================

  /// Parse a single expression string
  ASTNode? parseExpression(String expression, {String? nodeId}) {
    _currentNodeId = nodeId;
    _errors.clear();

    final tokens = _lexicalAnalyzer.tokenize(expression, nodeId: nodeId);
    _tokens = tokens.where((t) => t.isSignificant).toList();
    _current = 0;

    if (_tokens.isEmpty) return null;

    return _parseExpression();
  }

  /// Parse a list of tokens directly
  ASTNode? parseTokens(List<Token> tokens, {String? nodeId}) {
    _currentNodeId = nodeId;
    _errors.clear();

    _tokens = tokens.where((t) => t.isSignificant).toList();
    _current = 0;

    if (_tokens.isEmpty) return null;

    return _parseExpression();
  }

  /// Get parsing errors
  List<CompilerError> get errors => List.unmodifiable(_errors);

  /// Check if expression is valid
  bool validateExpression(String expression) {
    final result = parseExpression(expression);
    return result != null && _errors.isEmpty;
  }

  /// Check if parentheses are balanced
  bool checkBalancedParentheses(String expression) {
    int count = 0;
    for (final char in expression.runes) {
      if (String.fromCharCode(char) == '(') count++;
      if (String.fromCharCode(char) == ')') count--;
      if (count < 0) return false;
    }
    return count == 0;
  }

  /// Check if brackets are balanced
  bool checkBalancedBrackets(String expression) {
    int count = 0;
    for (final char in expression.runes) {
      if (String.fromCharCode(char) == '[') count++;
      if (String.fromCharCode(char) == ']') count--;
      if (count < 0) return false;
    }
    return count == 0;
  }

  /// Check if braces are balanced
  bool checkBalancedBraces(String expression) {
    int count = 0;
    for (final char in expression.runes) {
      if (String.fromCharCode(char) == '{') count++;
      if (String.fromCharCode(char) == '}') count--;
      if (count < 0) return false;
    }
    return count == 0;
  }

  /// Generate analysis report
  String generateReport(SyntaxAnalysisResult result) {
    final buffer = StringBuffer();

    buffer.writeln(
        '╔════════════════════════════════════════════════════════════╗');
    buffer.writeln(
        tr('║           REPORTE DE ANÁLISIS SINTÁCTICO                    ║'));
    buffer.writeln(
        '╠════════════════════════════════════════════════════════════╣');
    buffer.writeln(tr('║ Estado: {0}',
        [result.isValid ? tr('✅ VÁLIDO') : tr('❌ CON ERRORES')]));
    buffer.writeln(tr('║ Tiempo: {0}ms', [result.analysisTime.inMilliseconds]));
    buffer.writeln(tr('║ Nodos analizados: {0}', [result.nodeResults.length]));
    buffer.writeln(tr('║ Statements generados: {0}', [result.totalStatements]));
    buffer.writeln(
        '╠════════════════════════════════════════════════════════════╣');

    if (result.errors.isNotEmpty) {
      buffer.writeln(tr('║ ERRORES:'));
      for (final error in result.errors) {
        buffer.writeln('║   ${error.severity.emoji} ${error.message}');
        if (error.location != null) {
          buffer.writeln(tr('║      Línea {0}, Col {1}',
              [error.location!.line, error.location!.column]));
        }
      }
    }

    buffer.writeln(
        '╠════════════════════════════════════════════════════════════╣');
    buffer.writeln(tr('║ AST GENERADO:'));
    if (result.ast != null) {
      for (final line in result.ast!.toTreeString().split('\n')) {
        buffer.writeln('║   $line');
      }
    } else {
      buffer.writeln(tr('║   No se generó AST debido a errores'));
    }

    buffer.writeln(
        '╚════════════════════════════════════════════════════════════╝');

    return buffer.toString();
  }
}
