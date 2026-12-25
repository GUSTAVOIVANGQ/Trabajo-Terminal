part of '../code_generator_advanced.dart';

/// Comprobaciones de las funciones del diagrama: que devuelvan lo que
/// anuncian y que se las llame con los datos que piden.
///
/// Sin ellas se generaría C que no compila o que da resultados al azar.
extension _FunctionChecks on AdvancedCodeGenerator {
  void _checkFunctions(List<_FunctionScope> functions) {
    final names = <String>{};
    for (final scope in functions) {
      final name = scope.flow.functionName!;
      if (!names.add(name)) {
        _reportError(
          scope.flow.start!,
          tr('Hay dos funciones llamadas "{0}". Cambia el nombre de una.',
              [name]),
        );
      }
      _checkReturns(scope);
    }
  }

  void _checkReturns(_FunctionScope scope) {
    final declared = scope.flow.returnType;
    if (declared == null) return;
    final name = scope.flow.functionName;
    final returned = AdvancedCodeGenerator._returnedValues(scope.flow);

    if (declared == DataType.void_ && returned.isNotEmpty) {
      _reportError(
        returned.first.key,
        tr(
            'La función "{0}" no devuelve nada, pero tiene un nodo que '
            'devuelve "{1}". Elige qué tipo devuelve.',
            [name, returned.first.value]),
      );
    } else if (declared != DataType.void_ && returned.isEmpty) {
      _reportError(
        scope.flow.start!,
        tr(
            'La función "{0}" debe devolver un valor. Agrega un nodo de datos '
            'de tipo Retorno antes de su fin.',
            [name]),
      );
    }
  }

  /// Revisa las llamadas que hacen los nodos de [scope] a [functions].
  void _checkCalls(
      _FunctionScope scope, Map<String, _FunctionScope> functions) {
    if (functions.isEmpty) return;
    final callStart = RegExp('\\b(${functions.keys.join('|')})\\s*\\(');

    for (final node in scope.flow.nodes) {
      if (node.type == NodeType.terminal || node.type == NodeType.comment) {
        continue;
      }
      for (final statement in splitStatements(node.text)) {
        if (statement.startsWith('//') || statement.startsWith('/*')) continue;
        // Un subproceso puede escribirse sin paréntesis: "Saluda".
        final code = node.type == NodeType.predefinedProcess &&
                functions.containsKey(statement)
            ? '$statement()'
            : _withoutTexts(statement);
        for (final match in callStart.allMatches(code)) {
          final arguments = _argumentsAt(code, match.end);
          if (arguments == null) continue;
          _checkCall(
            node,
            functions[match.group(1)]!,
            argumentCount: splitTopLevel(arguments, ',').length,
            usesResult: match.start > 0 ||
                match.end + arguments.length + 1 < code.trimRight().length,
          );
        }
      }
    }
  }

  void _checkCall(
    DiagramNode node,
    _FunctionScope function, {
    required int argumentCount,
    required bool usesResult,
  }) {
    final name = function.flow.functionName;
    final text = _normalizeNodeText(node.text);
    final expected = function.flow.parameters.length;
    if (argumentCount != expected) {
      _reportError(
        node,
        tr(
            'La función "{0}" recibe {1}, pero "{2}" le '
            'envía {3}.',
            [name, _dataCount(expected), text, _dataCount(argumentCount)]),
      );
    }
    if (usesResult && function.returnType == DataType.void_) {
      _reportError(
        node,
        tr(
            'La función "{0}" no devuelve nada, así que no se puede usar su '
            'resultado en "{1}".',
            [name, text]),
      );
    }
  }

  static String _dataCount(int count) => switch (count) {
        0 => tr('ningún dato'),
        1 => tr('1 dato'),
        _ => tr('{0} datos', [count]),
      };

  /// Sustituye los textos entre comillas para no buscar llamadas dentro.
  static String _withoutTexts(String code) =>
      code.replaceAll(RegExp('"(?:\\\\.|[^"\\\\])*"'), '""');

  /// Texto entre el paréntesis que se abre antes de [start] y su cierre.
  static String? _argumentsAt(String code, int start) {
    var depth = 1;
    for (var i = start; i < code.length; i++) {
      if (code[i] == '(') depth++;
      if (code[i] == ')' && --depth == 0) return code.substring(start, i);
    }
    return null;
  }
}
