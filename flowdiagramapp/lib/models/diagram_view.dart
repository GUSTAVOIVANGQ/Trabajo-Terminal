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

  static const double _buttonsClearance = 4.0;

  /// Lo más que se aleja el zoom para esquivar los botones.
  static const double _maxExtraZoomOut = 0.75;

  /// Lo más que se baja un diagrama largo para esquivar los botones, como
  /// parte del alto del lienzo.
  static const double _maxDrop = 0.2;

  /// Vista que centra [nodes] en un lienzo de tamaño [canvas].
  ///
  /// Muestra el diagrama completo si se puede leer; si es demasiado largo,
  /// ajusta el ancho y empieza por arriba. Nunca amplía más del 100 %.
  ///
  /// Si algún nodo quedara debajo de los [buttons], mueve el diagrama a un
  /// lado; si no basta, baja los que no caben a lo alto y, al final, aleja un
  /// poco el zoom.
  factory DiagramView.fit(List<DiagramNode> nodes, Size canvas,
      {double minScale = 0.2, Rect buttons = Rect.zero}) {
    if (nodes.isEmpty || canvas.isEmpty) return initial;

    final rects = [for (final node in nodes) node.position & node.size];
    final bounds = rects.reduce((a, b) => a.expandToInclude(b));
    final width = math.max(canvas.width - 2 * _margin, 1.0);
    final height = math.max(canvas.height - 2 * _margin, 1.0);

    final fitWidth = width / bounds.width;
    final fitHeight = math.max(height / bounds.height, readableScale);
    final scale = math.min(fitWidth, fitHeight).clamp(minScale, 1.0).toDouble();

    bool fitsInHeight(double scale) => bounds.height * scale <= height + 0.01;

    DiagramView at(double scale, double left, [double drop = 0]) {
      return DiagramView(
        Offset(
          left - bounds.left * scale,
          fitsInHeight(scale)
              ? canvas.height / 2 - bounds.center.dy * scale
              : _margin + drop - bounds.top * scale,
        ),
        scale,
      );
    }

    double centered(double scale) => (canvas.width - bounds.width * scale) / 2;
    final best = at(scale, centered(scale));
    if (buttons.isEmpty) return best;

    final avoid = buttons.inflate(_buttonsClearance);
    bool isClear(DiagramView view) => !rects.any((rect) =>
        (rect.topLeft * view.scale + view.pan & rect.size * view.scale)
            .overlaps(avoid));

    final smallest = math.max(minScale, scale * _maxExtraZoomOut);
    for (var s = scale; s >= smallest; s -= 0.01) {
      final maxDrop = fitsInHeight(s) ? 0.0 : canvas.height * _maxDrop;
      for (var drop = 0.0; drop <= maxDrop; drop += 4) {
        for (var left = centered(s); left > _margin - 4; left -= 4) {
          final view = at(s, math.max(left, _margin), drop);
          if (isClear(view)) return view;
        }
      }
    }
    return best;
  }

  static const double _thumbnailMargin = 8.0;

  /// Por debajo de este zoom las figuras de una miniatura no se distinguen.
  static const double _thumbnailMinScale = 0.15;
  static const double _thumbnailMaxScale = 0.6;

  /// Vista de lo que ocupa [bounds] en una miniatura de tamaño [canvas].
  ///
  /// Lo muestra completo si se distingue; si es demasiado largo, lo acerca y
  /// empieza por arriba. A lo ancho siempre cabe.
  factory DiagramView.thumbnail(Rect bounds, Size canvas) {
    final width = math.max(canvas.width - 2 * _thumbnailMargin, 1.0);
    final height = math.max(canvas.height - 2 * _thumbnailMargin, 1.0);
    final scale = math.min(
      math.min(width / bounds.width, _thumbnailMaxScale),
      math.max(height / bounds.height, _thumbnailMinScale),
    );
    final fitsInHeight = bounds.height * scale <= height + 0.01;
    return DiagramView(
      Offset(
        canvas.width / 2 - bounds.center.dx * scale,
        fitsInHeight
            ? canvas.height / 2 - bounds.center.dy * scale
            : _thumbnailMargin - bounds.top * scale,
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
