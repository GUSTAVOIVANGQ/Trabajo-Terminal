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
  if ((point.dx - node.position.dx).abs() < epsilon)
    return _ConnectionDirection.left;
  if ((point.dx - (node.position.dx + node.size.width)).abs() < epsilon)
    return _ConnectionDirection.right;
  return _ConnectionDirection.bottom;
}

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
    Offset start, Offset end, DiagramNode source, DiagramNode target) {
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
