import 'dart:ui';

import 'diagram_node.dart';

/// Decide dónde aparecen los nodos nuevos para que no queden encimados.
class NodePlacement {
  NodePlacement._();

  /// Espacio que se deja para la flecha entre un nodo y el siguiente.
  static const double gap = 40.0;

  /// Separación mínima con los nodos que ya estaban.
  static const double _clearance = 12.0;

  static Rect rectOf(DiagramNode node) => node.position & node.size;

  static Rect boundsOf(Iterable<DiagramNode> nodes) =>
      nodes.map(rectOf).reduce((a, b) => a.expandToInclude(b));

  static bool _isNote(DiagramNode node) =>
      node.type == NodeType.comment || node.type == NodeType.annotation;

  /// Nodo del que continúa el diagrama: el seleccionado o, si no se ve, el que
  /// está más abajo de los que se ven. Null si no se ve ninguno.
  static DiagramNode? anchorIn(
    Rect visible,
    Iterable<DiagramNode> nodes, {
    DiagramNode? selected,
  }) {
    if (selected != null && visible.overlaps(rectOf(selected))) return selected;
    DiagramNode? lowest;
    for (final node in nodes) {
      if (_isNote(node) || !visible.overlaps(rectOf(node))) continue;
      if (lowest == null || rectOf(node).bottom > rectOf(lowest).bottom) {
        lowest = node;
      }
    }
    return lowest;
  }

  /// Coloca [added] a continuación de [anchor] o, si es null, arriba en el
  /// centro de lo que se ve. El primero de [added] es el que se alinea.
  static void place(
    List<DiagramNode> added, {
    required Iterable<DiagramNode> existing,
    required DiagramNode? anchor,
    required Rect visible,
  }) {
    final first = rectOf(added.first);
    final group = boundsOf(added);
    final Offset shift;
    if (anchor == null) {
      shift = Offset(
          visible.center.dx - group.center.dx, visible.top + gap - group.top);
    } else if (_isNote(added.first)) {
      // Los comentarios acompañan al nodo, no lo continúan.
      final from = rectOf(anchor);
      shift = Offset(from.right + gap, from.top) - first.topLeft;
    } else {
      final from = rectOf(anchor);
      shift = Offset(
          from.center.dx - first.center.dx, from.bottom + gap - group.top);
    }
    _move(added, shift);
    avoidOverlap(added, existing);
  }

  /// Mueve [added] en bloque al hueco libre más cercano, si pisa algún nodo.
  static void avoidOverlap(
      List<DiagramNode> added, Iterable<DiagramNode> existing) {
    final group = boundsOf(added);
    final occupied = existing.map(rectOf).toList();

    // Cada función da la posición que deja atrás un nodo en esa dirección.
    final options = [
      _clear(group, occupied,
          (g, o) => g.translate(0, o.bottom + gap - g.top)), // abajo
      _clear(group, occupied,
          (g, o) => g.translate(o.right + gap - g.left, 0)), // derecha
      _clear(group, occupied,
          (g, o) => g.translate(o.left - gap - g.right, 0)), // izquierda
    ];
    var best = options.first;
    for (final option in options.skip(1)) {
      if ((option.topLeft - group.topLeft).distance <
          (best.topLeft - group.topLeft).distance) {
        best = option;
      }
    }
    _move(added, best.topLeft - group.topLeft);
  }

  static Rect _clear(
      Rect group, List<Rect> occupied, Rect Function(Rect, Rect) moveAway) {
    var current = group;
    while (true) {
      final needed = current.inflate(_clearance);
      final hit = occupied.where(needed.overlaps);
      if (hit.isEmpty) return current;
      current = moveAway(current, hit.first);
    }
  }

  static void _move(List<DiagramNode> nodes, Offset shift) {
    for (final node in nodes) {
      node.position += shift;
    }
  }
}
