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
}
