import 'dart:math' as math;
import 'dart:ui';

import 'diagram_node.dart';

/// Desplazamiento y zoom con los que se ve un diagrama en el lienzo.
class DiagramView {
  final Offset pan;
  final double scale;

  const DiagramView(this.pan, this.scale);

  /// Vista de un lienzo sin nodos.
  static const DiagramView initial = DiagramView(Offset.zero, 1.0);

  /// Por debajo de este zoom los textos cuestan de leer.
  static const double readableScale = 0.5;

  static const double _margin = 16.0;

  /// Vista que centra [nodes] en un lienzo de tamaño [canvas].
  ///
  /// Muestra el diagrama completo si se puede leer; si es demasiado largo,
  /// ajusta el ancho y empieza por arriba. Nunca amplía más del 100 %.
  factory DiagramView.fit(List<DiagramNode> nodes, Size canvas,
      {double minScale = 0.2}) {
    if (nodes.isEmpty || canvas.isEmpty) return initial;

    final bounds = nodes
        .map((node) => node.position & node.size)
        .reduce((a, b) => a.expandToInclude(b));
    final width = math.max(canvas.width - 2 * _margin, 1.0);
    final height = math.max(canvas.height - 2 * _margin, 1.0);

    final fitWidth = width / bounds.width;
    final fitHeight = math.max(height / bounds.height, readableScale);
    final scale = math.min(fitWidth, fitHeight).clamp(minScale, 1.0).toDouble();

    final fitsInHeight = bounds.height * scale <= height + 0.01;
    return DiagramView(
      Offset(
        canvas.width / 2 - bounds.center.dx * scale,
        fitsInHeight
            ? canvas.height / 2 - bounds.center.dy * scale
            : _margin - bounds.top * scale,
      ),
      scale,
    );
  }

  /// Parte del diagrama que se ve en un lienzo de tamaño [canvas].
  Rect visibleRect(Size canvas) => -pan / scale & canvas / scale;

  /// Esta vista, movida lo justo para que [target] se vea sin que lo tapen los
  /// [buttons] ni lo que haya por debajo de [bottom], en píxeles del lienzo.
  ///
  /// Solo aleja el zoom si [target] no cabe, y sin dejarlo ilegible.
  DiagramView reveal(
    Rect target, {
    required Size canvas,
    required Rect buttons,
    required double bottom,
  }) {
    final areas = [
      // Encima de los botones o a su izquierda.
      Rect.fromLTRB(
          _margin, _margin, canvas.width - _margin, buttons.top - _margin),
      Rect.fromLTRB(_margin, _margin, buttons.left - _margin, bottom - _margin),
    ];

    DiagramView? best;
    var bestMove = double.infinity;
    for (final area in areas) {
      if (area.width <= 0 || area.height <= 0) continue;
      final fits =
          math.min(area.width / target.width, area.height / target.height);
      final newScale =
          math.min(scale, math.max(fits, math.min(scale, readableScale)));
      // Al alejar, el centro de lo nuevo se queda donde estaba.
      final zoomed = pan + target.center * (scale - newScale);
      final shown = target.topLeft * newScale + zoomed & target.size * newScale;
      final move = Offset(
        _moveInside(shown.left, shown.right, area.left, area.right),
        _moveInside(shown.top, shown.bottom, area.top, area.bottom),
      );
      if (best == null ||
          newScale > best.scale ||
          (newScale == best.scale && move.distance < bestMove)) {
        best = DiagramView(zoomed + move, newScale);
        bestMove = move.distance;
      }
    }
    return best ?? this;
  }

  /// Cuánto mover el tramo [start]–[end] para que quede entre [min] y [max].
  /// Si no cabe, se ve desde el principio.
  static double _moveInside(double start, double end, double min, double max) {
    if (start < min || end - start > max - min) return min - start;
    return end > max ? max - end : 0;
  }
}
