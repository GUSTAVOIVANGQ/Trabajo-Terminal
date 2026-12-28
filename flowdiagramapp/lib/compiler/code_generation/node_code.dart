part of '../code_generator_advanced.dart';

/// Código C de los nodos de proceso y de entrada/salida.
extension _CodeGenNodeCode on AdvancedCodeGenerator {
  // ── Proceso ───────────────────────────────────────────────────────────────

  /// Genera un nodo de proceso. Devuelve true si termina la función (return).
  bool _emitProcess(DiagramNode node, StringBuffer buffer, String indent) {
    final code = <String>[];
    var returns = false;
    for (final statement in splitStatements(node.text)) {
      if (statement.startsWith('//') || statement.startsWith('/*')) {
        if (options.includeComments) code.add(statement);
        continue;
      }
      if (FlowKeywords.dataVerb(statement) == DataVerb.returns) {
        code.add(_returnCode(statement));
        returns = true;
        break;
      }
      code.addAll(_statementCode(statement));
    }

    // Las declaraciones ya están al principio de la función.
    if (code.isEmpty) return false;
    final isOnlyComment = code.every((line) => line.startsWith('/'));
    if (options.includeComments && !isOnlyComment) {
      buffer.writeln(
          tr('{0}// Proceso: {1}', [indent, _normalizeNodeText(node.text)]));
    }
    for (final line in code) {
      buffer.writeln('$indent$line');
    }
    return returns;
  }

  List<String> _statementCode(String statement) {
    final declarators = FlowDeclarator.parse(statement);
    if (declarators != null) {
      return [
        for (final declarator in declarators)
          if (declarator.isArray &&
              _scope.inlineArrays.contains(declarator.name))
            declarator.initializer == null
                ? '${declarator.declaration};'
                : '${declarator.declaration} = ${_toC(declarator.initializer!)};'
          else if (declarator.initializer != null)
            _assignment(declarator.name, declarator.initializer!),
      ];
    }

    final assignment =
        RegExp(r'^([A-Za-z_]\w*(?:\s*\[[^=]+\]|\s*(?:\.|->)\s*[A-Za-z_]\w*)*)'
                r'\s*=(?!=)\s*(.+)$')
            .firstMatch(statement);
    if (assignment != null) {
      return [_assignment(assignment.group(1)!, assignment.group(2)!)];
    }
    return ['${_toC(statement)};'];
  }

  String _assignment(String name, String value) {
    if (_isTextStorage(name)) return 'strcpy($name, ${_toC(value)});';
    final shape = value.startsWith('{') ? _scope.types.shapeOf(name) : null;
    // En C, "{1, 2}" solo sirve al declarar; después hace falta el tipo.
    return shape != null && shape.isWholeStruct
        ? '$name = (struct ${shape.structName})${_toC(value)};'
        : '$name = ${_toC(value)};';
  }

  /// Si [name] tiene memoria propia para un texto (char[]): en C no se le
  /// puede asignar otro con "=".
  bool _isTextStorage(String name) {
    if (_scope.textBuffers.contains(name)) return true;
    final path = AccessPath.parse(name);
    if (path != null && path.hasFields) {
      return _scope.types.follow(path).$1?.isText ?? false;
    }
    final symbol = _scope.symbols.lookup(name.split('[').first.trim());
    return symbol?.category == SymbolCategory.array &&
        symbol?.dataType == DataType.char &&
        _scope.types.typeOf(name) == DataType.string;
  }

  String _returnCode(String text) {
    var value = FlowKeywords.withoutDataVerb(text);
    if (value.endsWith(';')) value = value.substring(0, value.length - 1);
    return value.trim().isEmpty
        ? _scope.earlyReturn
        : 'return ${_toC(value.trim())};';
  }

  // ── Entrada y salida ──────────────────────────────────────────────────────

  /// Genera un nodo de datos. Devuelve true si termina la función (return).
  bool _emitData(DiagramNode node, StringBuffer buffer, String indent) {
    var text = _normalizeNodeText(node.text);
    if (text.endsWith(';')) text = text.substring(0, text.length - 1).trim();
    if (text.isEmpty) return false;
    if (options.includeComments)
      buffer.writeln(tr('{0}// Dato: {1}', [indent, text]));

    // printf(...) y scanf(...) ya son C.
    if (RegExp(r'^(printf|scanf)\s*\(').hasMatch(text)) {
      final call = CIoCall.parse(text);
      if (call != null &&
          call.isRead &&
          call.values.isNotEmpty &&
          !_isAlreadyAsked(node)) {
        buffer.writeln('$indent${_promptCode(call.values)}');
      }
      buffer.writeln('$indent$text;');
      return false;
    }

    switch (dataActionOf(node)) {
      case DataVerb.returns:
        buffer.writeln('$indent${_returnCode(text)}');
        return true;
      case DataVerb.read:
        for (final line in _inputCode(node, _dataContent(text))) {
          buffer.writeln('$indent$line');
        }
        return false;
      case DataVerb.write:
        buffer.writeln('$indent${_outputCode(_dataContent(text))}');
        return false;
    }
  }

  /// Contenido sin el verbo ni los paréntesis de "Leer(x)" o "Mostrar(x)".
  String _dataContent(String text) {
    final content = FlowKeywords.withoutDataVerb(text);
    final wrapped = RegExp(r'^\((.*)\)$').firstMatch(content);
    final isSingleGroup = wrapped != null &&
        splitTopLevel(content, ')').length == 1 &&
        !RegExp(r'\)\s*[-+*/%]').hasMatch(content);
    return isSingleGroup ? wrapped.group(1)!.trim() : content;
  }

  List<String> _inputCode(DiagramNode node, String content) {
    final lines = <String>[];
    var isAsked = _isAlreadyAsked(node);
    for (var part in splitTopLevel(content, ',')) {
      if (part.startsWith('"')) {
        isAsked = true;
        lines.add('printf($part);');
        continue;
      }
      if (part.startsWith('&')) part = part.substring(1).trim();
      final target =
          RegExp(r'^\*?\s*[A-Za-z_]\w*(\s*\[.+\]|\s*(\.|->)\s*[A-Za-z_]\w*)*')
              .firstMatch(part);
      if (target == null) {
        _reportError(
          node,
          tr(
              'No se reconoce la variable que se debe leer en '
              '"{0}".',
              [_normalizeNodeText(node.text)]),
        );
        continue;
      }
      final variable = target.group(0)!.trim();
      final type = _scope.types.typeOf(variable);
      if (!isAsked) lines.add(_promptCode([variable]));
      if (type == DataType.string) {
        lines.add('scanf("%s", $variable);');
      } else {
        lines.add('scanf("${type.scanfSpecifier}", &$variable);');
      }
    }
    return lines;
  }

  static final RegExp _formatSpecifier =
      RegExp(r'%[-+0#]*\d*(\.\d+)?(l|h)?[dfsculxpi]');

  String _outputCode(String content) {
    final parts = splitTopLevel(content, ',');
    if (parts.isEmpty) return 'printf("\\n");';

    // El usuario ya escribió los formatos: "Total: %d", total
    final format = RegExp(r'^"(.*)"$').firstMatch(parts.first)?.group(1);
    if (format != null && parts.length > 1) {
      final expected = _formatSpecifier.allMatches(format).length;
      if (expected > 0 && expected == parts.length - 1) {
        final end = format.endsWith(r'\n') ? '' : r'\n';
        return 'printf("$format$end", ${parts.skip(1).map(_toC).join(', ')});';
      }
    }

    final pieces = <String>[];
    final arguments = <String>[];
    void addValue(String expression) {
      final type = _scope.types.typeOf(expression);
      pieces.add(type.formatSpecifier);
      final value = _toC(expression);
      arguments.add(type == DataType.pointer ? '(void *)$value' : value);
    }

    for (final part in parts) {
      final literal = RegExp(r'^"((?:\\.|[^"\\])*)"\s*(.*)$').firstMatch(part);
      if (literal != null) {
        pieces.add(literal.group(1)!.replaceAll('%', '%%'));
        // También se admite "Total" total, sin la coma.
        final rest = literal.group(2)!.trim();
        if (rest.isNotEmpty) addValue(rest);
      } else {
        addValue(part);
      }
    }

    final text = StringBuffer();
    for (final piece in pieces) {
      final current = text.toString();
      if (current.isNotEmpty &&
          !current.endsWith(' ') &&
          !piece.startsWith(' ')) {
        text.write(' ');
      }
      text.write(piece);
    }
    final suffix = arguments.isEmpty ? '' : ', ${arguments.join(', ')}';
    return 'printf("$text\\n"$suffix);';
  }

  // ── Expresiones ───────────────────────────────────────────────────────────

  /// Traduce a C las palabras en español dentro de una expresión.
  String _toC(String expression) => mapOutsideQuotes(
        expression.trim(),
        (part) => part
            .replaceAll(RegExp(r'\bverdadero\b', caseSensitive: false), 'true')
            .replaceAll(RegExp(r'\bfalso\b', caseSensitive: false), 'false'),
      );

  /// "y"/"o" solo son operadores entre dos expresiones completas; en
  /// "x > y && z" la "y" es una variable.
  static RegExp _logicalOperator(String words) =>
      RegExp('(?<=[\\w)\\]])\\s+(?:$words)\\s+(?=[\\w(!-])',
          caseSensitive: false);
  static final RegExp _and = _logicalOperator('y|and');
  static final RegExp _or = _logicalOperator('o|or');

  /// Formatea una condición para C.
  String _formatCondition(String text) {
    var condition = _normalizeNodeText(conditionText(text));
    condition = mapOutsideQuotes(
      condition,
      (part) => part
          .replaceAll(' = ', ' == ')
          .replaceAll('<>', '!=')
          .replaceAll('≤', '<=')
          .replaceAll('≥', '>=')
          .replaceAll('≠', '!=')
          .replaceAll(_and, ' && ')
          .replaceAll(_or, ' || '),
    ).trim();
    // Quita los paréntesis que envuelven toda la condición.
    final wrapped = RegExp(r'^\((.*)\)$').firstMatch(condition);
    if (wrapped != null && _isWrappedOnce(condition)) {
      condition = wrapped.group(1)!.trim();
    }
    return _toC(condition);
  }

  bool _isWrappedOnce(String text) {
    var depth = 0;
    for (var i = 0; i < text.length; i++) {
      if (text[i] == '(') depth++;
      if (text[i] == ')') depth--;
      if (depth == 0 && i < text.length - 1) return false;
    }
    return true;
  }
}
