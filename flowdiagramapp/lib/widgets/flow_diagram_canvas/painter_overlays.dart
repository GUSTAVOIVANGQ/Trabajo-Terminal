part of '../flow_diagram_canvas_final.dart';

/// Dibujo de elementos auxiliares: cuadrícula, límite de página y
/// superposiciones al arrastrar extremos de conexiones.
extension _PainterOverlays on FlowDiagramPainter {
  // ── Dibuja el overlay completo durante el drag de un endpoint ──
  void _drawEndpointDragOverlay(Canvas canvas) {
    final conn = draggingEndpointConnection!;
    final dragPos = endpointDragCurrentPos!;
    final pts = conn.getConnectionPoints();

    final Color blue =
        isDarkMode ? const Color(0xFF60A5FA) : const Color(0xFF2563EB);

    final fixedPoint = isDraggingSourceEndpoint ? pts[1] : pts[0];

    // Línea fantasma desde el punto fijo al punto de drag
    final ghostPaint = Paint()
      ..color = blue.withOpacity(0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final ghostPath = Path();
    ghostPath.moveTo(fixedPoint.dx, fixedPoint.dy);
    ghostPath.lineTo(dragPos.dx, dragPos.dy);
    canvas.drawPath(ghostPath, ghostPaint);

    // Nodo iluminado con sus puntos de anclaje
    if (endpointHoveredNode != null) {
      _drawHoveredNodeOverlay(canvas, endpointHoveredNode!, blue);
    }

    // Handle animado en la posición de drag
    _drawDraggingEndpointHandle(canvas, dragPos, blue);
  }

  // ── Dibuja el nodo iluminado con sus 4 puntos, el más cercano resaltado ──
  void _drawHoveredNodeOverlay(Canvas canvas, DiagramNode node, Color blue) {
    const double margin = 8.0;

    final overlayPaint = Paint()
      ..color = blue.withOpacity(0.18)
      ..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = blue.withOpacity(0.70)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        node.position.dx - margin,
        node.position.dy - margin,
        node.size.width + margin * 2,
        node.size.height + margin * 2,
      ),
      const Radius.circular(6),
    );
    canvas.drawRRect(rect, overlayPaint);
    canvas.drawRRect(rect, borderPaint);

    final points = {
      'top': node.getInputPoint(),
      'bottom': node.getOutputPoint(),
      'left': node.getLeftPoint(),
      'right': node.getRightPoint(),
    };

    for (final e in points.entries) {
      final isActive = e.key == endpointHoveredAnchor;
      _drawAnchorPoint(canvas, e.value, blue, isActive);
    }
  }

  // ── Dibuja un punto de anclaje (normal o activo) ──
  void _drawAnchorPoint(
      Canvas canvas, Offset center, Color blue, bool isActive) {
    const double r = 7.0;
    const double outerR = 12.0;

    if (isActive) {
      canvas.drawCircle(
          center,
          outerR,
          Paint()
            ..color = blue.withOpacity(0.30)
            ..style = PaintingStyle.fill);
      canvas.drawCircle(
          center,
          r,
          Paint()
            ..color = blue
            ..style = PaintingStyle.fill);
      canvas.drawCircle(
          center,
          r,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0);
    } else {
      canvas.drawCircle(
          center,
          outerR * 0.7,
          Paint()
            ..color = blue.withOpacity(0.12)
            ..style = PaintingStyle.fill);
      canvas.drawCircle(
          center,
          r,
          Paint()
            ..color = (isDarkMode ? const Color(0xFF1E293B) : Colors.white)
            ..style = PaintingStyle.fill);
      canvas.drawCircle(
          center,
          r,
          Paint()
            ..color = blue
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0);
      canvas.drawCircle(
          center,
          3.0,
          Paint()
            ..color = blue.withOpacity(0.5)
            ..style = PaintingStyle.fill);
    }
  }

  // ── Dibuja el handle del extremo siendo arrastrado ──
  void _drawDraggingEndpointHandle(Canvas canvas, Offset pos, Color blue) {
    canvas.drawCircle(
      pos + const Offset(1, 1),
      10.0,
      Paint()
        ..color = Colors.black.withOpacity(0.20)
        ..style = PaintingStyle.fill
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    canvas.drawCircle(
        pos,
        9.0,
        Paint()
          ..color = blue
          ..style = PaintingStyle.fill);
    canvas.drawCircle(
        pos,
        9.0,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0);
    // Cruz interior
    final lp = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(pos + const Offset(-4, 0), pos + const Offset(4, 0), lp);
    canvas.drawLine(pos + const Offset(0, -4), pos + const Offset(0, 4), lp);
  }

  void _drawGrid(Canvas canvas, Size size) {
    final width = size.width / scale;
    final height = size.height / scale;

    final startX =
        (-panOffset.dx / scale / FlowDiagramPainter.gridSize).floor() *
            FlowDiagramPainter.gridSize;
    final startY =
        (-panOffset.dy / scale / FlowDiagramPainter.gridSize).floor() *
            FlowDiagramPainter.gridSize;

    // Líneas verticales
    for (double x = startX;
        x <= startX + width;
        x += FlowDiagramPainter.gridSize) {
      canvas.drawLine(
        Offset(x, startY),
        Offset(x, startY + height),
        gridPaint,
      );
    }

    // Líneas horizontales
    for (double y = startY;
        y <= startY + height;
        y += FlowDiagramPainter.gridSize) {
      canvas.drawLine(
        Offset(startX, y),
        Offset(startX + width, y),
        gridPaint,
      );
    }
  }

  void _drawPageBoundary(Canvas canvas) {
    double minX = 0;
    double minY = 0;
    double maxX = 1000;
    double maxY = 1200; // Tamaño inicial por defecto

    for (final node in nodes) {
      if (node.position.dx < minX + 20) minX = node.position.dx - 20;
      if (node.position.dy < minY + 20) minY = node.position.dy - 20;
      if (node.position.dx + node.size.width > maxX - 20) {
        maxX = node.position.dx + node.size.width + 20;
      }
      if (node.position.dy + node.size.height > maxY - 20) {
        maxY = node.position.dy + node.size.height + 20;
      }
    }

    final rect = Rect.fromLTRB(minX, minY, maxX, maxY);

    final hugeRect = const Rect.fromLTRB(-1000000, -1000000, 1000000, 1000000);
    final outerPath = Path()
      ..addRect(hugeRect)
      ..addRect(rect)
      ..fillType = PathFillType.evenOdd;

    final overlayPaint = Paint()
      ..color = isDarkMode ? const Color(0xFF1F2937) : const Color(0xFFE5E7EB)
      ..style = PaintingStyle.fill;

    canvas.drawPath(outerPath, overlayPaint);

    final path = Path()..addRect(rect);

    final boundaryPaint = Paint()
      ..color = (isDarkMode ? Colors.white : Colors.black).withOpacity(0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    _drawDashedPath(canvas, path, boundaryPaint);
  }

  /// Draws a dashed path for annotation/comment symbols per ISO 5807
  void _drawDashedPath(Canvas canvas, Path path, Paint paint) {
    final pathMetrics = path.computeMetrics();
    for (final pathMetric in pathMetrics) {
      double distance = 0.0;
      const dashLength = 5.0;
      const gapLength = 5.0;
      while (distance < pathMetric.length) {
        canvas.drawPath(
          pathMetric.extractPath(distance, distance + dashLength),
          paint,
        );
        distance += dashLength + gapLength;
      }
    }
  }
}
