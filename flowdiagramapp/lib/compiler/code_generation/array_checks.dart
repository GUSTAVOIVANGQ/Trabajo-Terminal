part of '../code_generator_advanced.dart';

/// Un nombre dentro de una sentencia, con los índices que lo siguen.
class _NameUse {
  final String name;
  final int indexes;

  /// Si está entre paréntesis o detrás de "*" o "&", donde C sí admite un
  /// arreglo completo: "Suma(v)", "*(v + i)", "&v".
  final bool canBeWhole;

  const _NameUse(this.name, this.indexes, {required this.canBeWhole});

  static final RegExp _name = RegExp(r'(?<![\w.])[A-Za-z_]\w*');
  static final RegExp _unaryBefore = RegExp(r'(^|[-+*/%=<>!&|,(\[{])\s*[*&]$');

  /// Nombres que usa [statement], sin contar los que están entre comillas.
  static List<_NameUse> allIn(String statement) {
    final code = statement.replaceAllMapped(
        RegExp('"(?:\\\\.|[^"\\\\])*"|\'(?:\\\\.|[^\'\\\\])*\''),
        (match) => ' ' * match.group(0)!.length);
    return [
      for (final match in _name.allMatches(code))
        _NameUse(
          match.group(0)!,
          _indexesAfter(code, match.end),
          canBeWhole: _isInsideParentheses(code, match.start) ||
              _unaryBefore.hasMatch(code.substring(0, match.start).trimRight()),
        ),
    ];
  }

  static bool _isInsideParentheses(String code, int end) {
    final before = code.substring(0, end);
    return '('.allMatches(before).length > ')'.allMatches(before).length;
  }

  /// Cuántos índices hay desde [start]: 2 en "[i][v[j]] + 1".
  static int _indexesAfter(String code, int start) {
    var depth = 0;
    var count = 0;
    for (var i = start; i < code.length; i++) {
      final char = code[i];
      if (char == '[') {
        if (depth++ == 0) count++;
      } else if (char == ']') {
        depth--;
      } else if (depth == 0 && char != ' ') {
        break;
      }
    }
    return count;
  }
}

/// Comprueba que los arreglos y matrices se usen con los índices que tienen.
///
/// Sin esto, "m[0] = 3" en una matriz generaría C que no compila.
extension _ArrayChecks on AdvancedCodeGenerator {
  static final RegExp _change = RegExp(
      r'^([A-Za-z_]\w*(?:\s*\[.*?\])*)\s*(?:([-+*/%]?=)(?!=)\s*(.*)|\+\+|--)$');
  static final RegExp _addressOf = RegExp(r'(?<!&)&(?!&)');

  void _checkArrays(_FunctionScope scope) {
    for (final node in scope.flow.nodes) {
      switch (node.type) {
        case NodeType.process ||
              NodeType.preparation ||
              NodeType.predefinedProcess:
          for (final statement in splitStatements(node.text)) {
            if (statement.startsWith('//') || statement.startsWith('/*')) {
              continue;
            }
            _checkStatement(scope, node, statement);
          }
        case NodeType.decision:
          final condition = _formatCondition(node.text);
          _checkIndexCount(scope, node, condition);
          _checkValue(scope, node, condition);
        case NodeType.data:
          _checkIndexCount(scope, node, node.text);
          _checkReadTargets(scope, node);
        default:
          break;
      }
    }
  }

  void _checkStatement(
      _FunctionScope scope, DiagramNode node, String statement) {
    final declarators = FlowDeclarator.parse(statement);
    if (declarators != null) {
      for (final declarator in declarators) {
        final value = declarator.initializer;
        if (value == null) continue;
        _checkIndexCount(scope, node, value);
        if (!declarator.isPointer && !declarator.isArray) {
          _checkValue(scope, node, value);
        }
      }
      return;
    }

    _checkIndexCount(scope, node, statement);
    final change = _change.firstMatch(statement);
    if (change == null) return;
    final target = _NameUse.allIn(change.group(1)!).first;
    if (scope.types.pointers.containsKey(target.name)) return;
    final isTextCopy = change.group(2) == '=' && _isText(scope, target);
    if (_missesIndexes(scope, target) && !isTextCopy) {
      _reportIndexes(scope, node, target.name);
    } else if (!isTextCopy && change.group(3) != null) {
      _checkValue(scope, node, change.group(3)!);
    }
  }

  /// Los datos se guardan en un elemento, no en el arreglo completo.
  void _checkReadTargets(_FunctionScope scope, DiagramNode node) {
    final text = _normalizeNodeText(node.text);
    if (dataActionOf(node) != DataVerb.read || CIoCall.isWrittenInC(text)) {
      return;
    }
    for (final part in splitTopLevel(_dataContent(text), ',')) {
      final target = _NameUse.allIn(part).firstOrNull;
      if (target == null || part.startsWith(RegExp(r'["*]'))) continue;
      if (_missesIndexes(scope, target) && !_isText(scope, target)) {
        _reportIndexes(scope, node, target.name);
      }
    }
  }

  /// Busca índices de más, o en una variable que no es un arreglo.
  void _checkIndexCount(_FunctionScope scope, DiagramNode node, String code) {
    for (final use in _NameUse.allIn(code)) {
      if (use.indexes == 0 || scope.types.pointers.containsKey(use.name)) {
        continue;
      }
      final symbol = scope.symbols.lookup(use.name);
      final dimensions = _dimensionsOf(scope, use.name);
      if (dimensions != null) {
        if (use.indexes > dimensions) _reportIndexes(scope, node, use.name);
      } else if (symbol?.category == SymbolCategory.variable &&
          symbol!.dataType != DataType.string &&
          symbol.dataType != DataType.pointer) {
        _reportError(
          node,
          tr(
              '"{0}" no es un arreglo, pero "{1}" lo usa con corchetes. '
              'Decláralo con su tamaño, por ejemplo: {2} {0}[5].',
              [
                use.name,
                _normalizeNodeText(node.text),
                symbol.dataType.cRepresentation,
              ]),
        );
      }
    }
  }

  /// Busca en un cálculo o comparación arreglos a los que les falta un índice.
  void _checkValue(_FunctionScope scope, DiagramNode node, String value) {
    final uses = _NameUse.allIn(value);
    // Con punteros, una fila o un arreglo completo sí es un valor válido.
    if (_addressOf.hasMatch(value) ||
        uses.any((use) =>
            use.name == 'NULL' || scope.types.pointers.containsKey(use.name))) {
      return;
    }
    for (final use in uses) {
      if (!use.canBeWhole && _missesIndexes(scope, use)) {
        _reportIndexes(scope, node, use.name);
      }
    }
  }

  /// Número de dimensiones de un arreglo, o null si [name] no lo es.
  int? _dimensionsOf(_FunctionScope scope, String name) {
    if (scope.types.pointers.containsKey(name)) return null;
    final symbol = scope.symbols.lookup(name);
    return symbol?.category == SymbolCategory.array
        ? symbol!.arrayDimensions?.length
        : null;
  }

  bool _missesIndexes(_FunctionScope scope, _NameUse use) =>
      use.indexes < (_dimensionsOf(scope, use.name) ?? 0);

  /// Si es un texto completo, como nombres[0] en "char nombres[3][20]".
  bool _isText(_FunctionScope scope, _NameUse use) =>
      _dimensionsOf(scope, use.name) == use.indexes + 1 &&
      scope.symbols.lookup(use.name)!.dataType == DataType.char;

  void _reportIndexes(_FunctionScope scope, DiagramNode node, String name) {
    final text = _normalizeNodeText(node.text);
    final dimensions = _dimensionsOf(scope, name)!;
    final isText = scope.symbols.lookup(name)!.dataType == DataType.char;
    final values = [name, text];
    _reportError(
      node,
      switch (dimensions) {
        1 => tr('"{0}" es un arreglo: en "{1}" usa {0}[posición].', values),
        2 when isText => tr(
            '"{0}" es una lista de textos: en "{1}" usa {0}[posición].',
            values),
        2 =>
          tr('"{0}" es una matriz: en "{1}" usa {0}[fila][columna].', values),
        _ => tr('"{0}" tiene {2} dimensiones: en "{1}" usa {2} índices.',
            [...values, dimensions]),
      },
    );
  }
}
