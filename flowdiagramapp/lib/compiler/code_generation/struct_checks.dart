part of '../code_generator_advanced.dart';

/// Comprueba que las estructuras existan y que se usen por sus campos.
///
/// Sin esto, "a = 5" o "Mostrar a" con una estructura generarían C que no
/// compila.
extension _StructChecks on AdvancedCodeGenerator {
  static final RegExp _change = RegExp(
      r'^(\*?\s*[A-Za-z_]\w*(?:\s*\[[^=]+\]|\s*(?:\.|->)\s*[A-Za-z_]\w*)*)'
      r'\s*=(?!=)\s*(.+)$',
      dotAll: true);

  /// Palabras con paréntesis que no reciben una estructura completa.
  static const Set<String> _notCalls = {
    'printf', 'scanf', 'if', 'while', 'for', 'switch', 'return', //
  };

  void _checkStructs(_FunctionScope scope) {
    for (final parameter in scope.flow.parameters) {
      _checkStructExists(scope.flow.start!, parameter.structName);
    }
    if (scope.returnType == DataType.struct_ &&
        _returnedStruct(scope) == null) {
      _reportError(
        scope.flow.start!,
        tr(
            'No se sabe qué estructura devuelve la función "{0}". Guárdala '
            'en una variable y devuelve esa variable.',
            [scope.flow.functionName]),
      );
    }
    for (final node in scope.flow.nodes) {
      switch (node.type) {
        case NodeType.process ||
              NodeType.preparation ||
              NodeType.predefinedProcess:
          for (final statement in splitStatements(node.text)) {
            if (statement.startsWith('//') || statement.startsWith('/*')) {
              continue;
            }
            _checkStructStatement(scope, node, statement);
          }
        case NodeType.decision:
          _checkAccesses(scope, node, _formatCondition(node.text));
        case NodeType.data:
          final text = _normalizeNodeText(node.text);
          final isReturn = dataActionOf(node) == DataVerb.returns;
          _checkAccesses(
            scope,
            node,
            CIoCall.isWrittenInC(text) ? text : _dataContent(text),
            canBeAlone: isReturn && scope.flow.returnType == null,
          );
        default:
          break;
      }
    }
  }

  void _checkStructExists(DiagramNode node, String? name) {
    if (name != null && !_structs.contains(name)) {
      _reportError(node, StructTable.unknownStruct(name));
    }
  }

  void _checkStructStatement(
      _FunctionScope scope, DiagramNode node, String statement) {
    final declarators = FlowDeclarator.parse(statement);
    if (declarators != null) {
      for (final declarator in declarators) {
        _checkStructExists(node, declarator.structName);
        final value = declarator.initializer;
        if (value == null) continue;
        if (declarator.isArray || declarator.isPointer) {
          _checkAccesses(scope, node, value);
        } else {
          _checkStructCopy(scope, node, declarator.name, value);
        }
      }
      return;
    }
    // Una estructura mal declarada ya tiene su propio error.
    if (StructStatement.parse(statement) != null) return;
    if (FlowKeywords.dataVerb(statement) == DataVerb.returns) {
      _checkAccesses(scope, node, FlowKeywords.withoutDataVerb(statement),
          canBeAlone: scope.flow.returnType == null);
      return;
    }
    final change = _change.firstMatch(statement);
    if (change == null) {
      _checkAccesses(scope, node, statement);
    } else {
      _checkAccesses(scope, node, change.group(1)!, canBeAlone: true);
      _checkStructCopy(scope, node, change.group(1)!, change.group(2)!);
    }
  }

  /// Una estructura completa solo se copia en otra igual.
  void _checkStructCopy(
      _FunctionScope scope, DiagramNode node, String target, String value) {
    final isTarget = _isWholeStruct(scope, target);
    final isValue = value.startsWith('{') || _isWholeStruct(scope, value);
    _checkAccesses(scope, node, value, canBeAlone: isTarget);
    if (!isTarget) return;
    if (!isValue) {
      _reportWholeStruct(scope, node, target);
      return;
    }
    final to = scope.types.shapeOf(target)?.structName;
    final from = scope.types.shapeOf(value)?.structName;
    if (to != null && from != null && to != from) {
      _reportError(
        node,
        tr('"{0}" y "{1}" son estructuras distintas: no se pueden copiar.',
            [target, value]),
      );
    }
  }

  static bool _isWholeStruct(_FunctionScope scope, String code) =>
      AccessPath.parse(code) == null
          ? scope.types.typeOf(code) == DataType.struct_
          : scope.types.shapeOf(code)?.isWholeStruct ?? false;

  /// Revisa los campos que usa [code] y que no se use una estructura completa
  /// donde hace falta un valor. [canBeAlone] admite que sea todo el código.
  void _checkAccesses(_FunctionScope scope, DiagramNode node, String code,
      {bool canBeAlone = false}) {
    final prepared = AccessPath.prepare(code);
    for (final path in AccessPath.allIn(prepared)) {
      final (shape, problem) = scope.types.follow(path);
      if (problem != null) {
        if (path.hasFields) _reportAccess(scope, node, prepared, path, problem);
        continue;
      }
      if (shape == null) continue;
      final text = prepared.substring(path.start, path.end);
      final isAlone = canBeAlone && text == prepared.trim();
      if (isAlone || _canBeWhole(prepared, path)) continue;
      if (shape.isWholeStruct) {
        _reportWholeStruct(scope, node, text);
      } else if (path.hasFields && shape.dimensions > 0 && !shape.isText) {
        _reportError(
          node,
          tr('"{0}" es un arreglo: en "{1}" usa {0}[posición].',
              [text, _normalizeNodeText(node.text)]),
        );
      }
    }
  }

  /// Si está detrás de "&", en una lista de valores o en una llamada.
  static bool _canBeWhole(String code, AccessPath path) {
    final before = code.substring(0, path.start).trimRight();
    final after = code.substring(path.end).trimLeft();
    if (RegExp(r'(^|[^&])&$').hasMatch(before)) return true;
    if (!RegExp(r'[({,]$').hasMatch(before) ||
        !after.startsWith(RegExp('[)},]'))) {
      return false;
    }
    var depth = 0;
    for (var i = before.length - 1; i >= 0; i--) {
      final char = before[i];
      if (')}]'.contains(char)) depth++;
      if (!'({['.contains(char) || depth-- > 0) continue;
      if (char == '{') return true;
      final name = RegExp(r'([A-Za-z_]\w*)\s*$')
          .firstMatch(before.substring(0, i))
          ?.group(1);
      return char == '(' && name != null && !_notCalls.contains(name);
    }
    return false;
  }

  void _reportWholeStruct(
      _FunctionScope scope, DiagramNode node, String target) {
    final name = scope.types.shapeOf(target)?.structName;
    _reportError(
      node,
      tr(
          '"{0}" es una estructura: en "{1}" usa uno de sus campos, por '
          'ejemplo {0}.{2}.',
          [
            target,
            _normalizeNodeText(node.text),
            _structs[name]?.fields.keys.firstOrNull ?? 'x',
          ]),
    );
  }

  void _reportAccess(_FunctionScope scope, DiagramNode node, String code,
      AccessPath path, AccessProblem problem) {
    // Si falta la estructura, ese es el error que hay que mostrar.
    final struct = problem.owner?.structName;
    if (struct != null && !_structs.contains(struct)) return;

    final owner = code.substring(path.start, problem.step.start).trim();
    final values = [owner, _normalizeNodeText(node.text), problem.step.field];
    final shape = problem.owner;
    _reportError(
      node,
      problem.step.field == null
          ? tr('"{0}" no es un arreglo, pero "{1}" lo usa con corchetes.',
              values)
          : struct == null
              ? tr('"{0}" no es una estructura, pero "{1}" usa su campo "{2}".',
                  values)
              : shape!.dimensions > 0
                  ? tr('"{0}" es un arreglo: en "{1}" usa {0}[posición].',
                      values)
                  : shape.isPointer && !problem.step.isArrow
                      ? tr(
                          '"{0}" es un puntero: en "{1}" usa {0}->{2}.', values)
                      : !shape.isPointer && problem.step.isArrow
                          ? tr('"{0}" no es un puntero: en "{1}" usa {0}.{2}.',
                              values)
                          : tr(
                              '"{0}" no tiene el campo "{1}". Sus campos son: '
                              '{2}.',
                              [
                                  owner,
                                  problem.step.field,
                                  _structs[struct]!.fields.keys.join(', '),
                                ]),
    );
  }

  /// Estructura que devuelve la función, con "*" si es un puntero.
  static String? _returnedStruct(_FunctionScope scope) {
    final returned = AdvancedCodeGenerator._returnedValues(scope.flow);
    if (returned.isEmpty) return null;
    final shape = scope.types.shapeOf(returned.first.value);
    if (shape?.structName == null || shape!.dimensions > 0) return null;
    return 'struct ${shape.structName}${shape.isPointer ? '*' : ''}';
  }
}
