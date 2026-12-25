part of '../code_generator_advanced.dart';

/// Recorrido del flujo, decisiones, switch, subprocesos y comentarios.
extension _CodeGenControlFlow on AdvancedCodeGenerator {
  /// Genera los nodos a partir de [first] hasta el final del flujo o hasta el
  /// punto donde continúa otra parte del código.
  ///
  /// [skipLoopCheck] evita volver a tratar como cabecera de ciclo al primer
  /// nodo cuando ya se está generando su cuerpo.
  void _emitSequence(
    DiagramNode? first,
    _FlowContext context,
    StringBuffer buffer,
    String indent, {
    bool skipLoopCheck = false,
  }) {
    final visited = <String>{};
    var checkLoop = !skipLoopCheck;
    var node = first;

    while (node != null) {
      final isFirstOfBody = !checkLoop;
      if (!isFirstOfBody) {
        final loop = context.loop;
        if (context.merges.contains(node.id)) return;
        if (loop != null && node.id == loop.headerId) return;
        if (loop != null && node.id == loop.exitId) {
          if (loop.isClosed) buffer.writeln('${indent}break;');
          return;
        }
      }
      final reentersOuterLoop =
          !isFirstOfBody && context.headers.contains(node.id);
      if (reentersOuterLoop || !visited.add(node.id) || !_withinBudget()) {
        _reportUnstructuredFlow(node);
        return;
      }

      if (checkLoop && _isLoopHeader(node, context)) {
        node = _emitLoop(node, context, buffer, indent);
        continue;
      }
      checkLoop = true;

      switch (node.type) {
        case NodeType.terminal:
          if (TerminalInfo.of(node).isEnd) {
            if (context.loop?.isClosed ?? false) {
              buffer.writeln('$indent${_scope.earlyReturn}');
            }
            return;
          }
          if (options.includeComments && _scope.flow.isMain) {
            buffer.writeln(tr('{0}// Inicio del programa', [indent]));
          }
          node = _graph.next(node);
          break;

        case NodeType.decision:
          node = _isSwitchHeader(node)
              ? _emitSwitch(node, context, buffer, indent)
              : _emitDecision(node, context, buffer, indent);
          break;

        case NodeType.process:
          if (_isSwitchHeader(node)) {
            node = _emitSwitch(node, context, buffer, indent);
            break;
          }
          if (_emitProcess(node, buffer, indent)) return;
          node = _graph.next(node);
          break;

        case NodeType.preparation:
          if (_emitProcess(node, buffer, indent)) return;
          node = _graph.next(node);
          break;

        case NodeType.data:
          if (_emitData(node, buffer, indent)) return;
          node = _graph.next(node);
          break;

        case NodeType.predefinedProcess:
          _emitSubprocess(node, buffer, indent);
          node = _graph.next(node);
          break;

        case NodeType.comment:
          _emitComment(node, buffer, indent);
          node = _graph.next(node);
          break;

        case NodeType.connector:
        case NodeType.offPageConnector:
          node = _graph.next(node);
          break;

        default:
          if (options.includeComments) {
            buffer.writeln(
                tr('{0}// [Nodo no soportado: {1}]', [indent, node.type.name]));
          }
          node = _graph.next(node);
          break;
      }
    }
  }

  /// Límite de seguridad: un flujo muy enredado repetiría nodos sin fin.
  bool _withinBudget() => ++_emittedNodes <= 20000;

  void _reportUnstructuredFlow(DiagramNode node) {
    final text = _normalizeNodeText(node.text);
    _reportError(
      node,
      tr(
          'El flujo que llega a "{0}" cruza varios ciclos y no se puede '
          'expresar con if, while o for. Revisa las flechas de ese nodo.',
          [text]),
    );
  }

  void _reportError(DiagramNode node, String message) {
    if (_errors.any((e) => e.message == message)) return;
    _errors.add(CompilerError(
      code: CompilerErrorCode.codeGenerationFailed,
      message: message,
      phase: CompilerPhase.codeGen,
      severity: CompilerSeverity.error,
      location: SourceLocation(nodeId: node.id),
    ));
  }

  /// Genera un if/else y devuelve el nodo donde se unen sus ramas.
  DiagramNode? _emitDecision(
    DiagramNode node,
    _FlowContext context,
    StringBuffer buffer,
    String indent,
  ) {
    final condition = _formatCondition(node.text);
    if (options.includeComments) {
      buffer.writeln(tr('{0}// Decisión: {1}', [indent, condition]));
    }

    final branches = _Branches.of(_graph.outgoing(node));
    final yes = branches.yes?.target;
    final no = branches.no?.target;
    final merge = yes != null && no != null
        ? _graph.mergePoint([yes, no], context.stops)
        : null;
    final inner = context.withMerge(merge);

    final yesCode = StringBuffer();
    final noCode = StringBuffer();
    _emitSequence(yes, inner, yesCode, indent + options.indentation);
    _emitSequence(no, inner, noCode, indent + options.indentation);

    if (yesCode.isEmpty && noCode.isNotEmpty) {
      buffer.writeln('${indent}if (!($condition)) {');
      buffer.write(noCode);
      buffer.writeln('$indent}');
      return merge;
    }
    buffer.writeln('${indent}if ($condition) {');
    buffer.write(yesCode);
    buffer.writeln('$indent}');
    if (noCode.isNotEmpty) {
      buffer.writeln('${indent}else {');
      buffer.write(noCode);
      buffer.writeln('$indent}');
    }
    return merge;
  }

  // ── Switch ────────────────────────────────────────────────────────────────

  static final RegExp _switchText =
      RegExp(r'^switch\s*\(\s*(.+)\s*\)$', caseSensitive: false);
  static final RegExp _caseText =
      RegExp(r'^(?:case|caso)\s+(.+?)\s*:?$', caseSensitive: false);
  static final RegExp _defaultText =
      RegExp(r'^(default|por defecto)\s*:?$', caseSensitive: false);
  static final RegExp _caseConstant = RegExp(r"^(-?\d+|'(\\.|[^'\\])')$");

  bool _isSwitchHeader(DiagramNode node) =>
      _switchText.hasMatch(_formatCondition(node.text)) ||
      node.metadata['role'] == 'switch-header';

  /// Genera un switch y devuelve el nodo donde se unen sus casos.
  ///
  /// Admite los dos dibujos que crea la app: un nodo switch con una flecha por
  /// caso, y un nodo switch seguido de una cadena de comparaciones.
  DiagramNode? _emitSwitch(
    DiagramNode node,
    _FlowContext context,
    StringBuffer buffer,
    String indent,
  ) {
    final variable =
        _switchText.firstMatch(_formatCondition(node.text))?.group(1)?.trim() ??
            node.metadata['variable']?.toString() ??
            _formatCondition(node.text);

    final cases = <MapEntry<String?, DiagramNode?>>[];
    final outgoing = _graph.outgoing(node);
    final isChain = outgoing.length == 1 &&
        _comparedConstant(outgoing.first.target, variable) != null;
    if (isChain) {
      DiagramNode? current = outgoing.first.target;
      final seen = <String>{};
      while (current != null && seen.add(current.id)) {
        final constant = _comparedConstant(current, variable);
        if (constant == null) break;
        final branches = _Branches.of(_graph.outgoing(current));
        cases.add(MapEntry(constant, branches.yes?.target));
        current = branches.no?.target;
      }
      cases.add(MapEntry(null, current));
    } else {
      for (final connection in outgoing) {
        final target = connection.target;
        final text = _normalizeNodeText(target.text);
        final isCaseNode =
            _caseText.hasMatch(text) || _defaultText.hasMatch(text);
        final label = connection.label.trim().isNotEmpty
            ? connection.label.trim()
            : (isCaseNode
                ? text
                : '${target.metadata['caseValue'] ?? 'default'}');
        cases.add(MapEntry(
          _defaultText.hasMatch(label)
              ? null
              : (_caseText.firstMatch(label)?.group(1) ?? label),
          isCaseNode ? _graph.next(target) : target,
        ));
      }
    }
    if (cases.isEmpty) return null;

    // Sin caso por defecto, el flujo sigue donde se unen los demás casos.
    final targets = cases.map((c) => c.value).whereType<DiagramNode>().toList();
    final merge = _graph.mergePoint(targets, context.stops);
    final inner = context.withMerge(merge);
    final loop = context.loop;

    // Dentro de un switch, "break" sale del switch y no del ciclo; y "case"
    // solo admite constantes. En ambos casos se generan comparaciones.
    final leavesLoop = loop?.exitId != null &&
        targets.any((t) => _graph.reachable(
            t, {...context.headers, ...inner.merges}).contains(loop!.exitId));
    final needsComparisons = leavesLoop ||
        cases.any((c) => c.key != null && !_caseConstant.hasMatch(c.key!));

    if (needsComparisons) {
      _emitCasesAsComparisons(variable, cases, inner, buffer, indent);
      return merge;
    }

    final caseIndent = indent + options.indentation;
    final bodyIndent = caseIndent + options.indentation;
    buffer.writeln('${indent}switch ($variable) {');
    for (final entry in cases) {
      final body = StringBuffer();
      _emitSequence(entry.value, inner, body, bodyIndent);
      if (entry.key == null && body.isEmpty) continue;
      buffer.writeln(entry.key == null
          ? '${caseIndent}default:'
          : '${caseIndent}case ${entry.key}:');
      buffer.write(body);
      buffer.writeln('${bodyIndent}break;');
    }
    buffer.writeln('$indent}');
    return merge;
  }

  void _emitCasesAsComparisons(
    String variable,
    List<MapEntry<String?, DiagramNode?>> cases,
    _FlowContext context,
    StringBuffer buffer,
    String indent,
  ) {
    var keyword = 'if';
    for (final entry in cases.where((c) => c.key != null)) {
      buffer.writeln('$indent$keyword ($variable == ${entry.key}) {');
      _emitSequence(entry.value, context, buffer, indent + options.indentation);
      buffer.writeln('$indent}');
      keyword = 'else if';
    }
    for (final entry in cases.where((c) => c.key == null)) {
      final body = StringBuffer();
      _emitSequence(entry.value, context, body, indent + options.indentation);
      if (body.isEmpty) continue;
      buffer.writeln(keyword == 'if' ? '$indent{' : '${indent}else {');
      buffer.write(body);
      buffer.writeln('$indent}');
    }
  }

  /// Constante con la que una decisión compara [variable], o null.
  String? _comparedConstant(DiagramNode node, String variable) {
    if (node.type != NodeType.decision) return null;
    final match =
        RegExp(r'^(\w+)\s*==\s*(.+)$').firstMatch(_formatCondition(node.text));
    return match != null && match.group(1) == variable
        ? match.group(2)!.trim()
        : null;
  }

  // ── Subprocesos y comentarios ─────────────────────────────────────────────

  void _emitSubprocess(DiagramNode node, StringBuffer buffer, String indent) {
    var call = _normalizeNodeText(node.text);
    if (call.endsWith(';')) call = call.substring(0, call.length - 1).trim();
    if (call.isEmpty) return;
    if (options.includeComments) {
      buffer.writeln(tr('{0}// Subproceso: {1}', [indent, call]));
    }
    buffer.writeln('$indent$call${call.contains('(') ? '' : '()'};');
  }

  void _emitComment(DiagramNode node, StringBuffer buffer, String indent) {
    if (!options.includeComments) return;
    final comment = node.text.trim();
    if (comment.isEmpty) return;
    if (comment.startsWith('/*') && comment.endsWith('*/')) {
      buffer.writeln('$indent$comment');
      return;
    }
    for (final line in comment.split('\n')) {
      final text = line.trim();
      buffer
          .writeln(text.startsWith('//') ? '$indent$text' : '$indent// $text');
    }
  }
}
