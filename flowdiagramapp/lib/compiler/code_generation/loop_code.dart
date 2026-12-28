part of '../code_generator_advanced.dart';

/// Detección y generación de ciclos for, while y do-while.
extension _CodeGenLoops on AdvancedCodeGenerator {
  static final RegExp _forText = RegExp(
      '^(?:${FlowKeywords.forWords.join('|')})\\s*\\((.*)\\)\\s*\\{?\$',
      caseSensitive: false);
  static final RegExp _whileText = RegExp(
      '^(?:${FlowKeywords.whileWords.join('|')})\\b\\s*(.+?)\\s*\\{?\$',
      caseSensitive: false);

  bool _isLoopHeader(DiagramNode node, _FlowContext context) {
    if (_graph.isInCycle(node, context.headers)) return true;
    // Ciclos marcados como tales a los que les falta la flecha de retorno.
    if (node.type == NodeType.preparation) return _loopHeaderText(node) != null;
    return node.type == NodeType.decision &&
        (_whileText.hasMatch(_normalizeNodeText(node.text)) ||
            (node.metadata['structureType'] == 'loop' &&
                node.metadata['loopType'] == 'while'));
  }

  /// Si [text] son las tres partes de un for: "i = 0; i < n; i++".
  ///
  /// Varias declaraciones seguidas ("int n = 2; int v[n];") no lo son, ni
  /// tampoco una estructura.
  static bool _hasForParts(String text) {
    final parts = text.split(';');
    return parts.length == 3 &&
        StructStatement.parse(text) == null &&
        parts.skip(1).every((part) => FlowDeclarator.parse(part) == null);
  }

  /// Variables que declara la cabecera de un for: "for (int i = 0; ...)".
  List<FlowDeclarator> _forDeclarators(DiagramNode node) {
    final text = _normalizeNodeText(node.text);
    final parts = _forText.firstMatch(text)?.group(1) ?? text;
    if (!_hasForParts(parts)) return const [];
    final declared = FlowDeclarator.parse(parts.split(';').first) ?? const [];
    return declared.every((d) => d.initializer != null) ? declared : const [];
  }

  /// Si [variables] solo se usan en la cabecera [node] y en su cuerpo.
  bool _isLocalToLoop(DiagramNode node, List<FlowDeclarator> variables) {
    final branches = _Branches.of(_graph.outgoing(node));
    final inside = <String>{
      if (branches.yes != null)
        ..._graph.reachable(branches.yes!.target, {node.id}),
    };
    if (branches.no != null) {
      inside.removeAll(_graph.reachable(branches.no!.target, {node.id}));
    }
    inside.add(node.id);
    final names = RegExp('\\b(${variables.map((v) => v.name).join('|')})\\b');
    return _scope.flow.nodes
        .every((n) => inside.contains(n.id) || !names.hasMatch(n.text));
  }

  /// "for (...)" o "while (...)" según el texto del nodo, o null si no
  /// describe un ciclo ("i = 0" en un nodo de preparación).
  String? _loopHeaderText(DiagramNode node, {bool negated = false}) {
    final text = _normalizeNodeText(node.text);

    var parts = _forText.firstMatch(text)?.group(1);
    if (parts == null && _hasForParts(text)) parts = text;
    if (parts != null) {
      // "int i = 0": si la variable también se usa fuera del ciclo, ya está
      // declarada al principio y aquí se crearía otra distinta.
      final sections = parts.split(';');
      final declared = _forDeclarators(node);
      if (declared.isNotEmpty && !_isLocalToLoop(node, declared)) {
        sections[0] =
            declared.map((d) => '${d.name} = ${d.initializer}').join(', ');
      }
      return negated ? null : 'for (${_toC(sections.join(';'))})';
    }

    String? condition = _whileText.firstMatch(text)?.group(1);
    if (condition == null &&
        (node.type == NodeType.decision ||
            RegExp(r'==|!=|<|>').hasMatch(text))) {
      condition = text;
    }
    if (condition == null) return null;
    final formatted = _formatCondition(condition);
    return negated ? 'while (!($formatted))' : 'while ($formatted)';
  }

  /// Genera el ciclo que empieza en [node] y devuelve el nodo que le sigue.
  DiagramNode? _emitLoop(
    DiagramNode node,
    _FlowContext context,
    StringBuffer buffer,
    String indent,
  ) {
    final outgoing = _graph.outgoing(node);
    final branches = _Branches.of(outgoing);
    final canHaveCondition = node.type == NodeType.decision ||
        (node.type == NodeType.preparation && _loopHeaderText(node) != null);

    if (canHaveCondition) {
      bool returns(Connection? connection) =>
          connection != null &&
          _graph.reaches(connection.target, node, context.headers);
      final yesReturns = returns(branches.yes);
      final noReturns = returns(branches.no);

      if (yesReturns != noReturns) {
        final header = _loopHeaderText(node, negated: noReturns);
        if (header != null) {
          final body = noReturns ? branches.no : branches.yes;
          final exit = noReturns ? branches.yes : branches.no;
          return _emitHeaderLoop(node, header, body!.target, exit?.target,
              context, buffer, indent);
        }
      } else if (!yesReturns) {
        return _emitOpenLoop(node, branches, context, buffer, indent);
      }
    }
    return _emitPostTestedLoop(node, context, buffer, indent);
  }

  /// Ciclo cuya condición está al principio.
  DiagramNode? _emitHeaderLoop(
    DiagramNode node,
    String header,
    DiagramNode body,
    DiagramNode? exit,
    _FlowContext context,
    StringBuffer buffer,
    String indent,
  ) {
    _emitLoopComment(node, header, buffer, indent);
    buffer.writeln('$indent$header {');
    _emitSequence(
      body,
      context.insideLoop(_LoopContext(node.id, exit?.id)),
      buffer,
      indent + options.indentation,
    );
    buffer.writeln('$indent}');
    return exit;
  }

  /// Ciclo al que le falta la flecha de retorno: se respeta la intención del
  /// nodo y su cuerpo es la rama verdadera o, sin salida falsa, un solo nodo.
  DiagramNode? _emitOpenLoop(
    DiagramNode node,
    _Branches branches,
    _FlowContext context,
    StringBuffer buffer,
    String indent,
  ) {
    final body = branches.yes?.target;
    var exit = branches.no?.target;
    final merges = <String>{...context.merges};
    if (exit == null && body != null) {
      exit = _graph.next(body);
    }
    final merge = body == null || branches.no == null
        ? null
        : _graph.mergePoint([body, exit!], context.stops);
    if (merge != null) merges.add(merge.id);

    final header = _loopHeaderText(node)!;
    _emitLoopComment(node, header, buffer, indent);
    buffer.writeln('$indent$header {');
    if (body != null && body.id != exit?.id) {
      _emitSequence(
        body,
        context.insideLoop(
          _LoopContext(node.id, exit?.id, isClosed: false),
          merges: merges,
        ),
        buffer,
        indent + options.indentation,
      );
    }
    buffer.writeln('$indent}');
    return exit;
  }

  void _emitLoopComment(
      DiagramNode node, String header, StringBuffer buffer, String indent) {
    if (!options.includeComments) return;
    buffer.writeln(node.type == NodeType.preparation
        ? tr('{0}// Bucle: {1}', [indent, _normalizeNodeText(node.text)])
        : tr('{0}// Bucle while', [indent]));
  }

  /// Ciclo cuya condición no está en el primer nodo.
  DiagramNode? _emitPostTestedLoop(
    DiagramNode first,
    _FlowContext context,
    StringBuffer buffer,
    String indent,
  ) {
    final blocked = context.headers;
    final bodyIndent = indent + options.indentation;
    final cycle = _nodesInCycle(first, blocked);

    // Decisiones con una salida que repite y otra que abandona el ciclo.
    final conditions = <DiagramNode, _Branches>{};
    for (final node in cycle) {
      if (node.type != NodeType.decision) continue;
      final branches = _Branches.of(_graph.outgoing(node));
      if (branches.yes == null || branches.no == null) continue;
      final yesStays = _graph.reaches(branches.yes!.target, first, blocked);
      final noStays = _graph.reaches(branches.no!.target, first, blocked);
      if (yesStays != noStays) conditions[node] = branches;
    }

    final returning = cycle
        .where((n) => _graph.outgoing(n).any((c) => c.target.id == first.id))
        .toList();

    // do-while: una única flecha regresa al inicio y sale de la condición,
    // directamente o después de mostrar algún mensaje.
    for (final entry in conditions.entries) {
      final condition = entry.key;
      final branches = entry.value;
      final repeatsOnYes = _graph.reaches(branches.yes!.target, first, blocked);
      final repeat = repeatsOnYes ? branches.yes! : branches.no!;
      final exit = repeatsOnYes ? branches.no! : branches.yes!;
      final messages = _messagesBetween(repeat.target, first);
      if (messages == null || returning.length != 1) continue;
      if (returning.single.id !=
          (messages.isEmpty ? condition.id : messages.last.id)) {
        continue;
      }

      final text = _formatCondition(condition.text);
      final repeatCondition = repeatsOnYes ? text : '!($text)';
      if (options.includeComments) {
        buffer.writeln(tr('{0}// Bucle do-while', [indent]));
      }
      buffer.writeln('${indent}do {');
      _emitSequence(
        first,
        context.insideLoop(
          _LoopContext(first.id, exit.target.id),
          merges: {condition.id},
        ),
        buffer,
        bodyIndent,
        skipLoopCheck: true,
      );
      if (messages.isNotEmpty) {
        buffer.writeln('${bodyIndent}if ($repeatCondition) {');
        for (final message in messages) {
          _emitData(message, buffer, bodyIndent + options.indentation);
        }
        buffer.writeln('$bodyIndent}');
      }
      buffer.writeln('$indent} while ($repeatCondition);');
      return exit.target;
    }

    // Caso general: ciclo que se abandona desde dentro con break.
    DiagramNode? exit;
    if (conditions.isNotEmpty) {
      final branches = conditions.values.first;
      exit = _graph.reaches(branches.yes!.target, first, blocked)
          ? branches.no!.target
          : branches.yes!.target;
    }
    buffer.writeln('${indent}while (true) {');
    _emitSequence(
      first,
      context.insideLoop(_LoopContext(first.id, exit?.id)),
      buffer,
      bodyIndent,
      skipLoopCheck: true,
    );
    buffer.writeln('$indent}');
    return exit;
  }

  /// Nodos del ciclo de [first], en orden de recorrido.
  List<DiagramNode> _nodesInCycle(DiagramNode first, Set<String> blocked) {
    final visited = <String>{first.id};
    final pending = <DiagramNode>[first];
    final cycle = <DiagramNode>[];
    while (pending.isNotEmpty) {
      final node = pending.removeAt(0);
      if (blocked.contains(node.id)) continue;
      if (!_graph.reaches(node, first, blocked)) continue;
      cycle.add(node);
      for (final connection in _graph.outgoing(node)) {
        if (visited.add(connection.target.id)) pending.add(connection.target);
      }
    }
    return cycle;
  }

  /// Nodos de salida entre [from] y [target], o null si en el camino hay otra
  /// cosa. Mostrar un mensaje no cambia la condición, así que puede ir dentro
  /// del do-while.
  List<DiagramNode>? _messagesBetween(DiagramNode from, DiagramNode target) {
    final messages = <DiagramNode>[];
    var node = from;
    while (node.id != target.id) {
      final outgoing = _graph.outgoing(node);
      if (node.type != NodeType.data ||
          dataActionOf(node) != DataVerb.write ||
          outgoing.length != 1 ||
          messages.contains(node)) {
        return null;
      }
      messages.add(node);
      node = outgoing.single.target;
    }
    return messages;
  }
}
