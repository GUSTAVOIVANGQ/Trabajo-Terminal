part of '../flow_diagram_canvas_final.dart';

// Geometría de conexiones: caras de los nodos, rutas ortogonales y tipos
// de manejadores usados por el lienzo y su pintor.

enum _ConnectionDirection { top, bottom, left, right }

_ConnectionDirection _getFaceDirection(Offset point, DiagramNode node) {
  const double epsilon = 5.0; // Increased tolerance
  if ((point.dy - node.position.dy).abs() < epsilon)
    return _ConnectionDirection.top;
  if ((point.dy - (node.position.dy + node.size.height)).abs() < epsilon)
    return _ConnectionDirection.bottom;
  if ((point.dx - node.getLeftPoint().dx).abs() < epsilon)
    return _ConnectionDirection.left;
  if ((point.dx - node.getRightPoint().dx).abs() < epsilon)
    return _ConnectionDirection.right;
  return _ConnectionDirection.bottom;
}

/// Tramo recto que deja una flecha que rodea al salir o llegar por arriba o
/// por abajo de un nodo.
const double _laneApproach = 20.0;

/// Posición del carril vertical por el que [connection] rodea los nodos cuando
/// une un lado de un nodo con la parte de arriba o de abajo de otro.
///
/// Solo si sus dos extremos están fijos: en las demás, un ajuste anterior del
/// tramo medio no tiene sentido cuando la flecha cambia de lado.
double? _laneOf(Connection connection, Offset start, Offset end) {
  bool isSide(_ConnectionDirection face) =>
      face == _ConnectionDirection.left || face == _ConnectionDirection.right;
  final fixed = connection.sourceAnchor != ConnectionAnchor.auto &&
      connection.targetAnchor != ConnectionAnchor.auto;
  return fixed &&
          isSide(_getFaceDirection(start, connection.source)) !=
              isSide(_getFaceDirection(end, connection.target))
      ? connection.midPointOffset
      : null;
}

/// Puntos por los que pasa [connection] después de [start].
List<Offset> _routeOf(Connection connection, Offset start, Offset end) {
  final lane = _laneOf(connection, start, end);
  if (lane != null) {
    double outside(Offset point, _ConnectionDirection face) =>
        point.dy +
        (face == _ConnectionDirection.top ? -_laneApproach : _laneApproach);

    final startFace = _getFaceDirection(start, connection.source);
    if (startFace == _ConnectionDirection.top ||
        startFace == _ConnectionDirection.bottom) {
      final exit = outside(start, startFace);
      return [
        Offset(start.dx, exit),
        Offset(lane, exit),
        Offset(lane, end.dy),
        end,
      ];
    }
    final approach = outside(end, _getFaceDirection(end, connection.target));
    return [
      Offset(lane, start.dy),
      Offset(lane, approach),
      Offset(end.dx, approach),
      end,
    ];
  }
  return _getOrthogonalRoute(start, end, connection.source, connection.target,
      seed: connection.source.id.hashCode ^ connection.target.id.hashCode,
      midOffset: connection.midPointOffset);
}

/// Todos los puntos de [connection], desde su origen hasta su destino.
List<Offset> connectionPath(Connection connection) {
  final [start, end] = connection.getConnectionPoints();
  return [start, ..._routeOf(connection, start, end)];
}

/// Lo que las flechas cuadradas se separan hacia la izquierda de sus nodos.
const double _loopBackOffset = 40.0;

/// Los puntos con los que se dibuja [connection], también si es cuadrada.
List<Offset> paintedConnectionPath(Connection connection) {
  if (!connection.isLoopBack) return connectionPath(connection);
  final [start, end] = connection.getConnectionPoints();
  final midY = (start.dy + end.dy) / 2;
  return [
    start,
    Offset(start.dx - _loopBackOffset, start.dy),
    Offset(start.dx - _loopBackOffset, midY),
    Offset(end.dx - _loopBackOffset, midY),
    Offset(end.dx - _loopBackOffset, end.dy),
    end,
  ];
}

/// Triángulo de la punta de una flecha dibujada por [path].
List<Offset> connectionArrowHead(List<Offset> path) {
  const size = FlowDiagramPainter.arrowSize;
  final end = path.last;
  final direction = (end - path[path.length - 2]).normalize();
  final side = Offset(-direction.dy, direction.dx) * size / 2;
  final base = end - direction * size;
  return [end, base - side, base + side];
}

/// Cuántas veces pasa [connection] por encima de alguno de los [nodes].
int connectionCrossings(Connection connection, List<DiagramNode> nodes) {
  final path = connectionPath(connection);
  var crossings = 0;
  for (final node in nodes) {
    final isOwn = node == connection.source || node == connection.target;
    // La flecha toca el borde de sus dos nodos, que en los de datos está un
    // poco hacia adentro; a los demás no debe ni acercarse.
    final box = isOwn
        ? Rect.fromLTRB(node.getLeftPoint().dx, node.position.dy,
                node.getRightPoint().dx, node.position.dy + node.size.height)
            .deflate(1)
        : (node.position & node.size).inflate(4);
    for (var i = 1; i < path.length; i++) {
      if (Rect.fromPoints(path[i - 1], path[i]).inflate(0.5).overlaps(box)) {
        crossings++;
      }
    }
  }
  return crossings;
}

/// Cuántos tramos de [path] van encima de los de [others], a lo largo.
int _overlaps(List<Offset> path, List<List<Offset>> others) {
  var overlaps = 0;
  for (var i = 1; i < path.length; i++) {
    final own = Rect.fromPoints(path[i - 1], path[i]);
    for (final other in others) {
      for (var j = 1; j < other.length; j++) {
        final shared =
            own.inflate(2).intersect(Rect.fromPoints(other[j - 1], other[j]));
        // Un cruce mide lo que una línea; uno a lo largo, mucho más.
        if (shared.width >= 0 &&
            shared.height >= 0 &&
            math.max(shared.width, shared.height) > 8) {
          overlaps++;
        }
      }
    }
  }
  return overlaps;
}

/// Si [connection] pasa por encima de algún nodo o de otra flecha, busca el
/// recorrido más corto que los rodee. Puede cambiar el lado de un extremo, pero no el del otro:
/// el de origen si [keepsSource] y, si no, el de destino.
void routeAround(Connection connection, List<DiagramNode> nodes,
    List<Connection> connections,
    {required bool keepsSource}) {
  // Las que llegan al mismo nodo sí se pueden juntar.
  final others = [
    for (final other in connections)
      if (other != connection && other.target != connection.target)
        connectionPath(other),
  ];
  // Pasar sobre un nodo es peor que ir encima de otra flecha.
  int obstacles() =>
      connectionCrossings(connection, nodes) * 1000 +
      _overlaps(connectionPath(connection), others);
  if (obstacles() == 0) return;

  const clearance = 20.0;
  final boxes = [for (final node in nodes) node.position & node.size];
  final lanes = {
    for (final box in boxes) ...[box.left - clearance, box.right + clearance],
  };
  final levels = {
    for (final box in boxes) ...[box.top - clearance, box.bottom + clearance],
  };
  bool isVertical(ConnectionAnchor side) =>
      side == ConnectionAnchor.top || side == ConnectionAnchor.bottom;

  var fewest = 0;
  var shortest = 0.0;
  (ConnectionAnchor, double?)? best;
  for (final side in ConnectionAnchor.values) {
    if (side == ConnectionAnchor.auto) continue;
    connection.moveEndpoint(side, isSource: !keepsSource);
    final middles = !isVertical(connection.sourceAnchor)
        ? lanes
        : (isVertical(connection.targetAnchor) ? levels : lanes);
    for (final middle in [null, ...middles]) {
      connection.midPointOffset = middle;
      final found = obstacles();
      if (best != null && found > fewest) continue;
      final path = connectionPath(connection);
      var length = 0.0;
      for (var i = 1; i < path.length; i++) {
        length += (path[i] - path[i - 1]).distance;
      }
      if (best == null || found < fewest || length < shortest) {
        fewest = found;
        shortest = length;
        best = (side, middle);
      }
    }
  }
  connection
    ..moveEndpoint(best!.$1, isSource: !keepsSource)
    ..midPointOffset = best.$2;
}

/// Dónde va la etiqueta de [connection]: junto a la salida del nodo, para que
/// no se confunda con otras.
Offset connectionLabelPosition(Connection connection, Size label) {
  const space = 5.0;
  final path = connectionPath(connection);
  final start = path.first;
  final turnsUp = path
          .firstWhere((point) => (point.dy - start.dy).abs() > 1,
              orElse: () => start)
          .dy <
      start.dy;
  // Del lado contrario al que da vuelta la flecha.
  final beside = turnsUp ? space : -label.height - space;
  return switch (_getFaceDirection(start, connection.source)) {
    _ConnectionDirection.bottom => start + const Offset(space + 2, space),
    _ConnectionDirection.top =>
      start + Offset(space + 2, -label.height - space),
    _ConnectionDirection.right => start + Offset(space, beside),
    _ConnectionDirection.left => start + Offset(-label.width - space, beside),
  };
}

/// Dónde se dibuja la etiqueta de [connection], también si es cuadrada.
Offset paintedLabelPosition(Connection connection, Size label) {
  if (!connection.isLoopBack) return connectionLabelPosition(connection, label);
  // A la izquierda de la línea vertical de las flechas cuadradas.
  final [start, end] = connection.getConnectionPoints();
  return Offset(
    start.dx - _loopBackOffset - label.width - 8,
    (start.dy + end.dy) / 2 - label.height / 2,
  );
}

/// Si el tramo [index] de una [route] se puede arrastrar. El que une el carril
/// con un extremo no: lo mueven los otros dos.
bool _hasHandle(List<Offset> route, int index) =>
    route.length < 4 ||
    index == 0 ||
    index == route.length - 1 ||
    route[index - 1].dx == route[index].dx;

/// Ruta ortogonal. Si [midOffset] no es null, se usa como posición absoluta
/// del segmento del medio (reemplazando el cálculo automático).
List<Offset> _getOrthogonalRoute(
    Offset start, Offset end, DiagramNode source, DiagramNode target,
    {int seed = 0, double? midOffset}) {
  final startDir = _getFaceDirection(start, source);
  final endDir = _getFaceDirection(end, target);

  final points = <Offset>[];

  // Desplazamiento determinista anti-solapamiento (solo si no hay midOffset manual)
  final double autoShift = ((seed * 13) % 41 - 20) * 0.5;

  // Case 1: Vertical -> Vertical  →  segmento horizontal en midY
  if ((startDir == _ConnectionDirection.top ||
          startDir == _ConnectionDirection.bottom) &&
      (endDir == _ConnectionDirection.top ||
          endDir == _ConnectionDirection.bottom)) {
    final midY = midOffset ?? ((start.dy + end.dy) / 2 + autoShift);
    points.add(Offset(start.dx, midY));
    points.add(Offset(end.dx, midY));
  }
  // Case 2: Horizontal -> Horizontal  →  segmento vertical en midX
  else if ((startDir == _ConnectionDirection.left ||
          startDir == _ConnectionDirection.right) &&
      (endDir == _ConnectionDirection.left ||
          endDir == _ConnectionDirection.right)) {
    final midX = midOffset ?? ((start.dx + end.dx) / 2 + autoShift);
    points.add(Offset(midX, start.dy));
    points.add(Offset(midX, end.dy));
  }
  // Case 3: Vertical -> Horizontal
  else if (startDir == _ConnectionDirection.top ||
      startDir == _ConnectionDirection.bottom) {
    points.add(Offset(start.dx, end.dy));
  }
  // Case 4: Horizontal -> Vertical
  else {
    points.add(Offset(end.dx, start.dy));
  }

  points.add(end);
  return points;
}

/// Devuelve qué tipo de segmento medio tiene la ruta (vertical/horizontal/ninguno).
_MidSegmentKind _getMidSegmentKind(
    Connection connection, Offset start, Offset end) {
  if (_laneOf(connection, start, end) != null) return _MidSegmentKind.vertical;
  final source = connection.source;
  final target = connection.target;
  final startDir = _getFaceDirection(start, source);
  final endDir = _getFaceDirection(end, target);
  if ((startDir == _ConnectionDirection.top ||
          startDir == _ConnectionDirection.bottom) &&
      (endDir == _ConnectionDirection.top ||
          endDir == _ConnectionDirection.bottom)) {
    return _MidSegmentKind.horizontal; // se mueve en Y
  }
  if ((startDir == _ConnectionDirection.left ||
          startDir == _ConnectionDirection.right) &&
      (endDir == _ConnectionDirection.left ||
          endDir == _ConnectionDirection.right)) {
    return _MidSegmentKind.vertical; // se mueve en X
  }
  return _MidSegmentKind.none;
}

enum _MidSegmentKind { horizontal, vertical, none }

enum _HandleType { source, mid, target }

class _HandleHit {
  final Connection connection;
  final _HandleType type;
  _HandleHit(this.connection, this.type);
}

extension OffsetExtensions on Offset {
  Offset normalize() {
    final length = math.sqrt(dx * dx + dy * dy);
    return length == 0 ? Offset.zero : Offset(dx / length, dy / length);
  }
}
