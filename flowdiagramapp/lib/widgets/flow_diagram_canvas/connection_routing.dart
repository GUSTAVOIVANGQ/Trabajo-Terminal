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

/// Distancia a la que baja (o sube) al nodo una flecha que llega rodeando.
const double _laneApproach = 20.0;

/// Posición del carril vertical por el que [connection] rodea los nodos para
/// llegar desde un lado a la parte de arriba o de abajo del destino.
///
/// Solo si sus dos extremos están fijos: en las demás, un ajuste anterior del
/// tramo medio no tiene sentido cuando la flecha cambia de lado.
double? _laneOf(Connection connection, Offset start, Offset end) {
  bool isSide(_ConnectionDirection face) =>
      face == _ConnectionDirection.left || face == _ConnectionDirection.right;
  final fixed = connection.sourceAnchor != ConnectionAnchor.auto &&
      connection.targetAnchor != ConnectionAnchor.auto;
  return fixed &&
          isSide(_getFaceDirection(start, connection.source)) &&
          !isSide(_getFaceDirection(end, connection.target))
      ? connection.midPointOffset
      : null;
}

/// Puntos por los que pasa [connection] después de [start].
List<Offset> _routeOf(Connection connection, Offset start, Offset end) {
  final lane = _laneOf(connection, start, end);
  if (lane != null) {
    final fromAbove =
        _getFaceDirection(end, connection.target) == _ConnectionDirection.top;
    final approach = end.dy + (fromAbove ? -_laneApproach : _laneApproach);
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

/// Si el tramo [index] de una [route] se puede arrastrar. El que va del carril
/// al destino no: lo mueven los otros dos.
bool _hasHandle(List<Offset> route, int index) =>
    route.length < 4 || index != 2;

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
