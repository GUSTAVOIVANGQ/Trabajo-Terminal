/// Advanced Code Generator for FlowCode Diagram Compiler
/// Phase 5: Generates optimized C code from the AST and Symbol Table
///
/// This generator uses the full compilation pipeline's semantic information
/// to produce type-correct and optimized C code.

import '../models/diagram_node.dart';
import 'symbol_table.dart';
import 'ast_nodes.dart';
import 'compiler_errors.dart';

part 'code_generation/codegen_options.dart';
part 'code_generation/flow_analysis.dart';
part 'code_generation/node_code.dart';
part 'code_generation/control_flow_code.dart';
part 'code_generation/loop_code.dart';

/// Advanced code generator that uses the symbol table for type information
class AdvancedCodeGenerator {
  final CodeGenOptions options;
  final List<CompilerError> _errors = [];
  final Set<String> _emittedNodeIds = <String>{};
  // IDs de nodos que forman parte del cuerpo de un ciclo while/do-while
  // y que NO deben emitirse como nodos independientes en el flujo principal.
  final Set<String> _loopOwnedNodeIds = <String>{};
  // IDs de nodos detectados automáticamente como body de do-while por estructura del grafo
  final Set<String> _autoDetectedDoWhileBodyIds = <String>{};
  // Mapa de body-node-id → condition-node-id para do-while detectados por grafo
  final Map<String, String> _autoDetectedDoWhileConditionMap =
      <String, String>{};
  // Variable names that have array initializers (e.g., int arr[5] = {1,2,3})
  // and should NOT be declared in the symbol table header.
  final Set<String> _arrayInitVarNames = <String>{};

  AdvancedCodeGenerator({this.options = CodeGenOptions.defaults});

  /// Normalizes node text by collapsing visual newlines (from text wrapping
  /// in diagram nodes) into single spaces. This prevents broken C code when
  /// node text like "int a,\nb, c" is used directly in code generation.
  String _normalizeNodeText(String text) {
    return text
        .replaceAll('\r\n', ' ')
        .replaceAll('\n', ' ')
        .replaceAll('\r', ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  /// Generate C code from diagram nodes using semantic information
  CodeGenerationResult generate({
    required List<DiagramNode> nodes,
    required List<Connection> connections,
    required SymbolTable symbolTable,
    ProgramNode? ast,
  }) {
    final stopwatch = Stopwatch()..start();
    _errors.clear();
    _emittedNodeIds.clear();
    _loopOwnedNodeIds.clear();
    _autoDetectedDoWhileBodyIds.clear();
    _autoDetectedDoWhileConditionMap.clear();
    _arrayInitVarNames.clear();

    // Pre-scan process nodes for array initializations (e.g., int arr[5] = {1,2,3}).
    // These must be declared inline with their initializer in C, so we exclude
    // them from the symbol table header declarations.
    _preCollectArrayInitVars(nodes);

    final buffer = StringBuffer();

    // Generate header
    _generateHeader(buffer);

    // Generate includes
    _generateIncludes(buffer);

    // Generate main function
    buffer.writeln('int main() {');

    // Generate variable declarations from symbol table
    // (excluding arrays that have brace-initializers — those are emitted inline)
    final declarations = symbolTable.generateCDeclarations(
        excludeVars: _arrayInitVarNames.isNotEmpty ? _arrayInitVarNames : null);
    if (declarations.isNotEmpty) {
      final indentedDecls = declarations
          .split('\n')
          .where((line) => line.trim().isNotEmpty)
          .map((line) => '${options.indentation}$line')
          .join('\n');
      buffer.writeln(indentedDecls);
      buffer.writeln('');
    }

    // Sort nodes by execution order (start from terminal start)
    final orderedNodes = _getNodesInExecutionOrder(nodes, connections);

    // Generate code for each node
    for (final node in orderedNodes) {
      _generateNodeCode(node, nodes, connections, symbolTable, buffer);
    }

    // Generate return statement
    buffer.writeln('');
    buffer.writeln('${options.indentation}return 0;');
    buffer.writeln('}');

    stopwatch.stop();

    final code = buffer.toString();

    return CodeGenerationResult(
      success: _errors.isEmpty,
      code: code,
      errors: List.from(_errors),
      metrics: CodeGenMetrics(
        linesOfCode: code.split('\n').length,
        functionsGenerated: 1,
        variablesUsed: symbolTable.symbolCount,
        generationTimeMs: stopwatch.elapsedMilliseconds,
      ),
    );
  }

  /// Generate the header comment
  void _generateHeader(StringBuffer buffer) {
    buffer.writeln(
        '// Código C generado automáticamente a partir del diagrama de flujo');
    if (options.includeTimestamp) {
      buffer.writeln('// Generado el ${DateTime.now()}');
    }
    buffer.writeln('');
  }

  /// Generate #include statements
  void _generateIncludes(StringBuffer buffer) {
    buffer.writeln('#include <stdio.h>');
    buffer.writeln('#include <stdlib.h>');
    buffer.writeln('#include <stdbool.h>');
    buffer.writeln('');
  }
}
