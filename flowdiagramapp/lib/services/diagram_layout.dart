import 'dart:math' as math;
import 'dart:ui';

import '../models/diagram_node.dart';
import '../models/saved_diagram.dart';
import 'node_sizing.dart';

/// Acomoda un diagrama para que ni sus nodos, ni sus textos, ni sus flechas
/// se encimen.
///
/// El flujo va en una columna. El cuerpo de un bucle queda debajo de él: la
/// flecha de regreso sube por un lado y la salida baja por el otro. En una
/// decisión, una rama sigue hacia abajo y la otra queda a un lado.
class DiagramLayout {
  static const double _gap = 40;
  static const double _laneGap = 20;
  static const double _margin = 50;

  final List<DiagramNode> _nodes;
  final Map<DiagramNode, List<Connection>> _outgoing = {};

  DiagramLayout._(this._nodes, List<Connection> connections) {
    for (final connection in connections) {
      // Los comentarios no son parte del flujo.
      if (connection.source.type == NodeType.comment ||
          connection.target.type == NodeType.comment) {
        continue;
      }
      _outgoing.putIfAbsent(connection.source, () => []).add(connection);
    }
  }

  /// Copia de [diagram] acomodada o, si su flujo no se puede ordenar, con las
  /// posiciones originales.
  static SavedDiagram tidy(
    SavedDiagram diagram, {
    List<String> Function(DiagramNode node)? textsOf,
  }) =>
      tryTidy(diagram, textsOf: textsOf) ?? diagram.withAutomaticArrows();

  /// Copia de [diagram] acomodada, o null si su flujo no se puede ordenar.
  ///
  /// [textsOf] da los textos que puede mostrar un nodo, para dejarles espacio.
  static SavedDiagram? tryTidy(
    SavedDiagram diagram, {
    List<String> Function(DiagramNode node)? textsOf,
  }) {
    final nodes = <DiagramNode>[];
    for (final node in diagram.nodes) {
      final fit = NodeSizing.fit(node, textsOf?.call(node) ?? [node.text]);
      // Un nodo agrandado a mano se queda así.
      final isLarger =
          node.size.width >= fit.width && node.size.height >= fit.height;
      final size = isLarger ? node.size : fit;
      nodes.add(node.copyWith(metadata: {
        ...node.metadata,
        'customWidth': size.width,
        'customHeight': size.height,
      }));
    }
    final nodeById = {for (final node in nodes) node.id: node};
    final connections = [
      for (final connection in diagram.connections)
        Connection(
          source: nodeById[connection.source.id]!,
          target: nodeById[connection.target.id]!,
          label: connection.label,
        ),
    ];

    final layout = DiagramLayout._(nodes, connections);
    if (!layout._arrange()) return null;
    return diagram.copyWith(nodes: nodes, connections: connections);
  }

  bool _arrange() {
    final comments = _nodes.where((n) => n.type == NodeType.comment).toList();
    final targets = {for (final node in _nodes) ..._next(node)};
    final whole = _Part();
    void addColumn(_Part column) {
      final left = whole.nodes.isEmpty
          ? 0.0
          : whole.extent(1) + 2 * _gap + column.extent(-1);
      whole.add(column, left, 0);
    }

    // Cada función empieza una columna aparte. Lo que no tiene un principio,
    // como un ciclo suelto, empieza por su nodo más alto.
    final flowing = _nodes.where((n) => _next(n).isNotEmpty).toList();
    final starts = [
      ...flowing.where((n) => !targets.contains(n)),
      ...flowing.where(targets.contains).toList()
        ..sort((a, b) => a.position.dy.compareTo(b.position.dy)),
    ];
    for (final start in starts) {
      if (whole.nodes.containsKey(start)) continue;
      final flow =
          _sequence(start, whole.nodes.keys.toSet(), ConnectionAnchor.right);
      // Las flechas que van a otra columna se quedan en automático.
      flow.exits.clear();
      addColumn(flow);
    }

    final loose = _Part();
    for (final node in _nodes) {
      if (whole.nodes.containsKey(node) || comments.contains(node)) continue;
      loose.nodes[node] =
          Offset(0, loose.nodes.isEmpty ? 0 : loose.bottom() + _gap);
    }
    if (loose.nodes.isNotEmpty) addColumn(loose);

    final top = _placeComments(comments, whole);
    whole.shift(_margin + whole.extent(-1), _margin - top);
    if (whole.hasOverlaps()) return false;
    whole.apply();
    return true;
  }

  /// Pone los comentarios: los del principio, arriba de todo; los demás, a la
  /// derecha del nodo que tenían más cerca. Devuelve dónde empieza el diagrama.
  double _placeComments(List<DiagramNode> comments, _Part whole) {
    final flow = whole.nodes.keys.toList();
    double distance(DiagramNode comment, DiagramNode node) {
      final a = comment.position & comment.size;
      final b = node.position & node.size;
      return Offset(math.max(0, math.max(a.left - b.right, b.left - a.right)),
              math.max(0, math.max(a.top - b.bottom, b.top - a.bottom)))
          .distance;
    }

    var top = 0.0;
    final beside = <(DiagramNode, DiagramNode)>[];
    for (final comment in comments.reversed) {
      final isHeading = flow.isEmpty ||
          comment.position.dy < flow.first.position.dy + flow.first.size.height;
      if (isHeading) {
        top -= comment.size.height + _gap;
        whole.nodes[comment] = Offset(0, top);
      } else {
        final nearest = flow.reduce(
            (a, b) => distance(comment, b) < distance(comment, a) ? b : a);
        beside.add((comment, nearest));
      }
    }

    beside
        .sort((a, b) => whole.nodes[a.$2]!.dy.compareTo(whole.nodes[b.$2]!.dy));
    var lowest = double.negativeInfinity;
    for (final (comment, node) in beside) {
      final y = math.max(whole.nodes[node]!.dy, lowest + _laneGap);
      lowest = y + comment.size.height;
      final x = whole.extent(1, y - _laneGap, lowest + _laneGap) + _gap;
      whole.nodes[comment] = Offset(x + comment.size.width / 2, y);
    }
    return top;
  }

  // ── Construcción por partes ────────────────────────────────────────────

  /// Nodos uno debajo de otro desde [start] hasta llegar a uno de [stops].
  ///
  /// Las flechas que quedan pendientes salen hacia [side], salvo las que van
  /// a [below], el nodo que estará justo debajo.
  _Part _sequence(
      DiagramNode start, Set<DiagramNode> stops, ConnectionAnchor side,
      {DiagramNode? below}) {
    final part = _Part();
    final heads = <DiagramNode>{};
    DiagramNode? node = start;
    while (node != null) {
      final outer = {...stops, ...heads};
      if (_leadsTo(_next(node), node, outer)) heads.add(node);

      final (element, next) = _element(node, outer, side, below);
      part.add(element, 0, part.nodes.isEmpty ? 0 : part.bottom() + _gap);
      part.connect(node);
      node = {...outer, ...heads}.contains(next) ? null : next;
    }

    for (final exit in part.exits) {
      if (exit.side == ConnectionAnchor.bottom && exit.target != below) {
        exit.side = side;
      }
    }
    for (final head in heads) {
      part.connect(head, fromSide: true);
    }
    return part;
  }

  /// La parte que empieza en [node] y el nodo que sigue debajo de ella.
  (_Part, DiagramNode?) _element(DiagramNode node, Set<DiagramNode> stops,
      ConnectionAnchor side, DiagramNode? below) {
    final outgoing = _outgoing[node] ?? const [];
    if (outgoing.length < 2) {
      final part = _Part()..nodes[node] = Offset.zero;
      if (outgoing.isEmpty) return (part, null);
      part.exits.add(_Exit(outgoing.single, ConnectionAnchor.bottom));
      return (part, outgoing.single.target);
    }

    final bodies = [
      for (final connection in outgoing)
        if (_leadsTo([connection.target], node, stops)) connection,
    ];
    if (bodies.length == 1 && outgoing.length == 2) {
      final exit = outgoing.firstWhere((c) => c != bodies.single);
      final goesDown = exit.target == below || !stops.contains(exit.target);
      return (
        _loop(node, bodies.single, exit, stops,
            goesDown ? ConnectionAnchor.left : side),
        exit.target,
      );
    }
    return _decision(node, outgoing, stops, side, below);
  }

  _Part _loop(DiagramNode node, Connection body, Connection exit,
      Set<DiagramNode> stops, ConnectionAnchor exitSide) {
    final backSide = _opposite(exitSide);
    final part = _Part()
      ..nodes[node] = Offset.zero
      ..exits.add(_Exit(body, ConnectionAnchor.bottom));
    part.add(_sequence(body.target, {...stops, node}, backSide), 0,
        node.size.height + _gap);
    part.connect(body.target);
    part.connect(node, fromSide: true);
    part.exits.add(_Exit(exit, exitSide));
    return part;
  }

  (_Part, DiagramNode?) _decision(DiagramNode node, List<Connection> outgoing,
      Set<DiagramNode> outer, ConnectionAnchor side, DiagramNode? below) {
    final merge = _mergeOf(node);
    final next = outer.contains(merge) ? null : merge;
    final mergeIsBelow = merge != null && (next != null || merge == below);
    // Una rama puede regresar a la propia decisión.
    final stops = {...outer, node, if (merge != null) merge};
    final branches = [
      for (final connection in outgoing)
        if (!stops.contains(connection.target)) connection,
    ];
    final direct = [
      for (final connection in outgoing)
        if (stops.contains(connection.target)) connection,
    ];
    final part = _Part()..nodes[node] = Offset.zero;

    if (branches.length == 2 &&
        mergeIsBelow &&
        branches.every((branch) => _isShort(branch.target, merge))) {
      _addColumns(part, node, branches, stops, merge);
      return (part, next);
    }

    // Un nodo al que llegan las dos ramas, aunque no todos sus caminos.
    final shared = branches.length == 2
        ? _nodesIn(branches.first.target, stops)
            .intersection(_nodesIn(branches.last.target, stops))
        : const <DiagramNode>{};
    final joint = shared
        .where((n) => _leadsTo([branches.first.target], n, shared))
        .firstOrNull;
    final branchStops = {...stops, if (joint != null) joint};

    // Hacia abajo sigue la rama que llega a la unión o la más larga.
    int weight(Connection branch) =>
        _nodesIn(branch.target, branchStops).length +
        (_endsOf(branch.target, branchStops).contains(merge) ? 1000 : 0);
    branches.sort((a, b) => weight(b).compareTo(weight(a)));

    var distance = 0.0;
    for (final branch in branches.skip(1)) {
      final aside = _sequence(branch.target, branchStops, side);
      // Cada rama va más afuera que la anterior.
      distance = part.extent(_direction(side)) +
          _laneGap +
          aside.extent(-_direction(side));
      part.exits.add(_Exit(branch, side));
      part.add(aside, _direction(side) * distance, node.size.height / 2 + 35);
      part.connect(branch.target);
    }
    final ends = <DiagramNode>{};
    if (branches.isNotEmpty) {
      final main = branches.first;
      ends.addAll(_endsOf(main.target, branchStops));
      part.exits.add(_Exit(main, ConnectionAnchor.bottom));
      part.add(
          _sequence(main.target, branchStops, side,
              below: mergeIsBelow ? merge : null),
          0,
          part.bottom() + _gap);
      part.connect(main.target);
    }
    if (joint != null) {
      part.add(
          _sequence(joint, stops, side, below: mergeIsBelow ? merge : null),
          _direction(side) * distance,
          part.bottom() + _gap);
      part.connect(joint);
    }

    // Las que no tienen nodos propios rodean lo demás.
    var bottomIsFree = branches.isEmpty && mergeIsBelow;
    var freeSide = side;
    for (final connection in direct) {
      if (bottomIsFree && connection.target == merge) {
        part.exits.add(_Exit(connection, ConnectionAnchor.bottom));
        bottomIsFree = false;
        continue;
      }
      final sharesSide = ends.isEmpty || ends.contains(connection.target);
      part.exits
          .add(_Exit(connection, sharesSide ? freeSide : _opposite(freeSide)));
      freeSide = _opposite(freeSide);
    }
    return (part, next);
  }

  /// Las dos ramas de una decisión, una a cada lado.
  void _addColumns(_Part part, DiagramNode node, List<Connection> branches,
      Set<DiagramNode> stops, DiagramNode merge) {
    final negative = RegExp(r'^\s*(no|falso|false)\b', caseSensitive: false);
    final left = branches.firstWhere((b) => negative.hasMatch(b.label),
        orElse: () => branches.last);
    for (final branch in branches) {
      final side =
          branch == left ? ConnectionAnchor.left : ConnectionAnchor.right;
      final column = _sequence(branch.target, stops, side, below: merge);
      final distance = math.max(node.size.width / 2 + _laneGap + 5,
          column.extent(-_direction(side)) + _laneGap);
      part.exits.add(_Exit(branch, side));
      part.add(column, _direction(side) * distance, node.size.height + 10);
      part.connect(branch.target);
    }
  }

  // ── Consultas sobre el flujo ───────────────────────────────────────────

  Iterable<DiagramNode> _next(DiagramNode node) =>
      (_outgoing[node] ?? const []).map((connection) => connection.target);

  /// Nodos alcanzables desde [starts] sin pasar por [avoid].
  Set<DiagramNode> _reachable(
      Iterable<DiagramNode> starts, Set<DiagramNode> avoid) {
    final found = <DiagramNode>{};
    final pending = [...starts];
    while (pending.isNotEmpty) {
      final node = pending.removeLast();
      if (avoid.contains(node) || !found.add(node)) continue;
      pending.addAll(_next(node));
    }
    return found;
  }

  bool _leadsTo(Iterable<DiagramNode> starts, DiagramNode target,
          Set<DiagramNode> avoid) =>
      _reachable(starts, avoid.difference({target})).contains(target);

  Set<DiagramNode> _nodesIn(DiagramNode start, Set<DiagramNode> stops) =>
      _reachable([start], stops);

  /// Los nodos de [stops] a los que llega lo que empieza en [start].
  Set<DiagramNode> _endsOf(DiagramNode start, Set<DiagramNode> stops) => {
        for (final node in _nodesIn(start, stops))
          for (final next in _next(node))
            if (stops.contains(next)) next,
      };

  bool _isShort(DiagramNode start, DiagramNode end) {
    DiagramNode node = start;
    for (var count = 1; count <= 3; count++) {
      final outgoing = _outgoing[node] ?? const [];
      if (outgoing.length != 1) return false;
      node = outgoing.single.target;
      if (node == end) return true;
    }
    return false;
  }

  /// El primer nodo por el que pasan todos los caminos que salen de [node].
  DiagramNode? _mergeOf(DiagramNode node) {
    bool isEnd(DiagramNode n) => _next(n).isEmpty;
    final common = {
      for (final candidate in _reachable(_next(node), {node}))
        if (!_reachable(_next(node), {candidate}).any(isEnd)) candidate,
    };
    for (final candidate in common) {
      if (_leadsTo(_next(node), candidate, common)) return candidate;
    }
    return null;
  }
}

double _direction(ConnectionAnchor side) =>
    side == ConnectionAnchor.left ? -1 : 1;

ConnectionAnchor _opposite(ConnectionAnchor side) =>
    side == ConnectionAnchor.left
        ? ConnectionAnchor.right
        : ConnectionAnchor.left;

/// Una flecha que ya tiene salida, pero cuyo destino aún no se ha colocado.
class _Exit {
  final Connection connection;
  ConnectionAnchor side;

  _Exit(this.connection, this.side);

  DiagramNode get target => connection.target;
}

/// Tramo vertical de una flecha que rodea nodos.
class _Lane {
  double x;
  double top;
  double bottom;

  _Lane(this.x, this.top, this.bottom);
}

/// Un trozo del diagrama ya acomodado, con su columna principal en x = 0.
class _Part {
  /// Centro del borde superior de cada nodo.
  final Map<DiagramNode, Offset> nodes = {};
  final List<_Exit> exits = [];
  final Map<Connection, _Lane> _lanes = {};

  /// Altura del tramo horizontal de las flechas que bajan a otra columna.
  final Map<Connection, double> _crossings = {};

  double bottom() => nodes.entries
      .map((entry) => entry.value.dy + entry.key.size.height)
      .fold(0, math.max);

  /// Cuánto ocupa hacia un lado (-1 izquierda, 1 derecha) entre dos alturas.
  double extent(double direction,
      [double top = double.negativeInfinity, double bottom = double.infinity]) {
    var extent = 0.0;
    for (final MapEntry(key: node, value: place) in nodes.entries) {
      if (place.dy > bottom || place.dy + node.size.height < top) continue;
      extent = math.max(extent, place.dx * direction + node.size.width / 2);
    }
    for (final lane in _lanes.values) {
      if (lane.top > bottom || lane.bottom < top) continue;
      extent = math.max(extent, lane.x * direction);
    }
    return extent;
  }

  bool hasOverlaps() {
    final boxes = [
      for (final MapEntry(key: node, value: place) in nodes.entries)
        place.translate(-node.size.width / 2, 0) & node.size,
    ];
    return boxes.indexed.any((entry) =>
        boxes.skip(entry.$1 + 1).any((other) => other.overlaps(entry.$2)));
  }

  void shift(double dx, double dy) {
    nodes.updateAll((_, place) => place.translate(dx, dy));
    _crossings.updateAll((_, y) => y + dy);
    for (final lane in _lanes.values) {
      lane
        ..x += dx
        ..top += dy
        ..bottom += dy;
    }
  }

  void add(_Part other, double dx, double dy) {
    other.shift(dx, dy);
    nodes.addAll(other.nodes);
    exits.addAll(other.exits);
    _lanes.addAll(other._lanes);
    _crossings.addAll(other._crossings);
  }

  /// Traza las flechas pendientes que van a [target]: a su borde superior o,
  /// si regresan a él, a uno de sus lados.
  void connect(DiagramNode target, {bool fromSide = false}) {
    final place = nodes[target]!;
    final arriving = exits.where((exit) => exit.target == target).toList();
    exits.removeWhere(arriving.contains);
    final entry = fromSide
        ? place.dy + target.size.height / 2
        : place.dy - DiagramLayout._laneGap;

    for (final exit in arriving) {
      final connection = exit.connection;
      final source = nodes[connection.source]!;
      final direction = _direction(exit.side);
      if (exit.side == ConnectionAnchor.bottom) {
        // Una flecha recta no necesita ajustes.
        if (source.dx == place.dx) continue;
        connection.targetAnchor = ConnectionAnchor.top;
        connection.sourceAnchor = exit.side;
        _crossings[connection] = entry;
        continue;
      }

      connection.sourceAnchor = exit.side;
      connection.targetAnchor = fromSide ? exit.side : ConnectionAnchor.top;
      final edge = connection.source.size.width / 2;
      if (!fromSide && (place.dx - source.dx) * direction > edge) continue;

      final start = source.dy + connection.source.size.height / 2;
      _lanes[connection] =
          _Lane(0, math.min(start, entry), math.max(start, entry));
    }

    // Las que llegan por el mismo lado comparten carril.
    for (final side in [ConnectionAnchor.left, ConnectionAnchor.right]) {
      final lanes = [
        for (final exit in arriving)
          if (exit.side == side && _lanes.containsKey(exit.connection))
            _lanes[exit.connection]!,
      ];
      if (lanes.isEmpty) continue;
      final direction = _direction(side);
      final around = extent(direction, lanes.map((l) => l.top).reduce(math.min),
              lanes.map((l) => l.bottom).reduce(math.max)) +
          DiagramLayout._laneGap;
      final x = direction *
          arriving
              .where((exit) => exit.side == side)
              .map((exit) => _spaceForLabel(exit.connection, direction))
              .fold(around, math.max);
      for (final lane in lanes) {
        lane.x = x;
      }
    }
  }

  /// Hasta dónde llega la etiqueta de una flecha que sale hacia un lado.
  double _spaceForLabel(Connection connection, double direction) =>
      nodes[connection.source]!.dx * direction +
      connection.source.size.width / 2 +
      (connection.label.isEmpty ? 0 : 14 + 7.0 * connection.label.length);

  /// Pasa las posiciones a los nodos y a las flechas.
  void apply() {
    nodes.forEach((node, place) {
      node.position = place.translate(-node.size.width / 2, 0);
    });
    _lanes.forEach((connection, lane) => connection.midPointOffset = lane.x);
    _crossings.forEach((connection, y) => connection.midPointOffset = y);
  }
}
