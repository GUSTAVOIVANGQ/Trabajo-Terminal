part of '../code_generator_advanced.dart';

/// Conexiones de un diagrama y las preguntas que el generador hace sobre ellas.
///
/// Los ciclos se detectan por el recorrido real y no por `isLoopBack`, que
/// también cambia cuando el usuario solo quiere dibujar la flecha cuadrada.
class _FlowGraph {
  final Map<String, List<Connection>> _outgoing = {};
  final Map<String, List<DiagramNode>> _sources = {};

  _FlowGraph(List<Connection> connections) {
    for (final connection in connections) {
      _outgoing.putIfAbsent(connection.source.id, () => []).add(connection);
      _sources
          .putIfAbsent(connection.target.id, () => [])
          .add(connection.source);
    }
  }

  List<Connection> outgoing(DiagramNode node) =>
      _outgoing[node.id] ?? const <Connection>[];

  DiagramNode? next(DiagramNode node) {
    final connections = outgoing(node);
    return connections.isEmpty ? null : connections.first.target;
  }

  /// Nodos que se ejecutan justo antes de [node], sin contar los conectores.
  List<DiagramNode> previous(DiagramNode node) {
    final found = <DiagramNode>[];
    final visited = <String>{node.id};
    final pending = <DiagramNode>[node];
    while (pending.isNotEmpty) {
      for (final source in _sources[pending.removeLast().id] ?? const []) {
        if (!visited.add(source.id)) continue;
        (source.type == NodeType.connector ? pending : found).add(source);
      }
    }
    return found;
  }

  /// IDs alcanzables desde [from] (incluido) sin pasar a través de [blocked].
  Set<String> reachable(DiagramNode from, Set<String> blocked) {
    final visited = <String>{from.id};
    final pending = <DiagramNode>[from];
    while (pending.isNotEmpty) {
      final node = pending.removeLast();
      if (blocked.contains(node.id)) continue;
      for (final connection in outgoing(node)) {
        if (visited.add(connection.target.id)) pending.add(connection.target);
      }
    }
    return visited;
  }

  bool reaches(DiagramNode from, DiagramNode target, Set<String> blocked) =>
      reachable(from, blocked).contains(target.id);

  bool isInCycle(DiagramNode node, Set<String> blocked) =>
      outgoing(node).any((c) => reaches(c.target, node, blocked));

  /// Primer nodo por el que pasan todas las ramas: donde vuelven a unirse.
  ///
  /// Devuelve null si alguna rama puede terminar, o llegar a [stops], sin
  /// pasar por un punto común.
  DiagramNode? mergePoint(List<DiagramNode> branches, Set<String> stops) {
    if (branches.length < 2) return null;

    final nodesById = <String, DiagramNode>{};
    Set<String>? common;
    for (final branch in branches) {
      final reached = _collect(branch, stops, nodesById);
      common = common == null ? reached : common.intersection(reached);
    }
    final candidates = common!
        .where((id) => !stops.contains(id))
        .where((id) => branches.every((b) => !_canEndWithout(b, id, stops)))
        .toSet();

    for (final id in candidates) {
      final reachedBefore = <String>{};
      for (final branch in branches) {
        reachedBefore.addAll(reachable(branch, {...stops, id}));
      }
      if (candidates.every((c) => c == id || !reachedBefore.contains(c))) {
        return nodesById[id];
      }
    }
    return null;
  }

  Set<String> _collect(
    DiagramNode from,
    Set<String> stops,
    Map<String, DiagramNode> nodesById,
  ) {
    final visited = <String>{from.id};
    final pending = <DiagramNode>[from];
    while (pending.isNotEmpty) {
      final node = pending.removeLast();
      nodesById[node.id] = node;
      if (stops.contains(node.id)) continue;
      for (final connection in outgoing(node)) {
        if (visited.add(connection.target.id)) pending.add(connection.target);
      }
    }
    return visited;
  }

  bool _canEndWithout(DiagramNode from, String avoided, Set<String> stops) {
    final visited = <String>{from.id};
    final pending = <DiagramNode>[from];
    while (pending.isNotEmpty) {
      final node = pending.removeLast();
      if (node.id == avoided) continue;
      final connections = outgoing(node);
      if (stops.contains(node.id) || connections.isEmpty) return true;
      for (final connection in connections) {
        if (visited.add(connection.target.id)) pending.add(connection.target);
      }
    }
    return false;
  }
}

/// Las dos salidas de una decisión o de la cabecera de un ciclo.
class _Branches {
  final Connection? yes;
  final Connection? no;

  const _Branches(this.yes, this.no);

  /// Usa las etiquetas; las conexiones sin etiqueta reconocible ocupan, en
  /// orden, la salida que quede libre.
  factory _Branches.of(List<Connection> connections) {
    Connection? yes;
    Connection? no;
    final unlabeled = <Connection>[];
    for (final connection in connections) {
      if (yes == null && FlowKeywords.isYesLabel(connection.label)) {
        yes = connection;
      } else if (no == null && FlowKeywords.isNoLabel(connection.label)) {
        no = connection;
      } else {
        unlabeled.add(connection);
      }
    }
    for (final connection in unlabeled) {
      if (yes == null) {
        yes = connection;
      } else {
        no ??= connection;
      }
    }
    return _Branches(yes, no);
  }
}

/// Ciclo que se está generando.
class _LoopContext {
  final String headerId;
  final String? exitId;

  /// Si el diagrama vuelve realmente a la cabecera. Un ciclo sin flecha de
  /// retorno está incompleto y su cuerpo no debe terminar el programa.
  final bool isClosed;

  const _LoopContext(this.headerId, this.exitId, {this.isClosed = true});
}

/// Dónde debe detenerse la generación de una secuencia de nodos.
class _FlowContext {
  final _LoopContext? loop;

  /// Cabeceras de todos los ciclos abiertos.
  final Set<String> headers;

  /// Puntos donde se unen las ramas abiertas dentro del ciclo actual.
  final Set<String> merges;

  const _FlowContext({
    this.loop,
    this.headers = const {},
    this.merges = const {},
  });

  Set<String> get stops => {
        ...headers,
        ...merges,
        if (loop?.exitId != null) loop!.exitId!,
      };

  _FlowContext withMerge(DiagramNode? merge) => merge == null
      ? this
      : _FlowContext(
          loop: loop, headers: headers, merges: {...merges, merge.id});

  _FlowContext insideLoop(_LoopContext loop, {Set<String> merges = const {}}) =>
      _FlowContext(
          loop: loop, headers: {...headers, loop.headerId}, merges: merges);
}
