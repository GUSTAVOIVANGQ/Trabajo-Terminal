part of '../flow_diagram_canvas_final.dart';

/// Dibujo de conexiones: líneas ortogonales, manejadores, flechas y etiquetas.
extension _PainterConnections on FlowDiagramPainter {
  void _drawConnection(Canvas canvas, Connection connection) {
    final points = connection.getConnectionPoints();
    if (points.length < 2) return;

    final start = points[0];
    final end = points[1];

    final isSelected = connection == selectedConnection ||
        connection == draggingHandleConnection;

    // ── Paint de la línea (resaltado azul si seleccionada) ──
    final Color connColor = isSelected
        ? (isDarkMode ? const Color(0xFF60A5FA) : const Color(0xFF2563EB))
        : (isDarkMode
            ? Colors.white.withOpacity(0.85)
            : Colors.black.withOpacity(0.85));

    final linePaint = Paint()
      ..color = connColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = isSelected ? 2.5 : 1.5;

    // Construir la ruta con midPointOffset
    final path = Path();
    path.moveTo(start.dx, start.dy);

    Offset penultimatePoint = start;

    if (connection.isLoopBack) {
      final offset = 40.0;
      final midY = (start.dy + end.dy) / 2;

      final point1 = Offset(start.dx - offset, start.dy);
      final point2 = Offset(start.dx - offset, midY);
      final point3 = Offset(end.dx - offset, midY);
      final point4 = Offset(end.dx - offset, end.dy);

      path.lineTo(point1.dx, point1.dy);
      path.lineTo(point2.dx, point2.dy);
      path.lineTo(point3.dx, point3.dy);
      path.lineTo(point4.dx, point4.dy);
      path.lineTo(end.dx, end.dy);

      penultimatePoint = point4;
    } else {
      final seed =
          connection.source.id.hashCode ^ connection.target.id.hashCode;
      final route = _getOrthogonalRoute(
          start, end, connection.source, connection.target,
          seed: seed, midOffset: connection.midPointOffset);

      for (final p in route) {
        path.lineTo(p.dx, p.dy);
      }

      if (route.isNotEmpty) {
        penultimatePoint = route.length > 1 ? route[route.length - 2] : start;
      } else {
        path.lineTo(end.dx, end.dy);
      }
    }

    // ── Sombreado de selección (halo azul semitransparente) ──
    if (isSelected) {
      final haloPaint = Paint()
        ..color = connColor.withOpacity(0.18)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10.0
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(path, haloPaint);
    }

    canvas.drawPath(path, linePaint);

    // Flecha
    _drawArrow(canvas, penultimatePoint, end, color: connColor);

    // Etiqueta
    if (connection.label.isNotEmpty) {
      _drawConnectionLabel(canvas, connection, start, end);
    }

    // ── Handles rectangulares del segmento medio (solo si seleccionada) ──
    if (isSelected && !connection.isLoopBack) {
      _drawSegmentHandles(canvas, connection, start, end, connColor);
    }

    // ── Cuadraditos de endpoint (source & target) si seleccionada ──
    if (isSelected && !isDraggingEndpoint) {
      _drawEndpointHandles(canvas, start, end, connColor);
    }
  }

  /// Dibuja los cuadraditos de reconexión en los extremos source y target de la flecha.
  void _drawEndpointHandles(
      Canvas canvas, Offset start, Offset end, Color color) {
    const double size = 10.0;

    void drawSquare(Offset center) {
      final rect = Rect.fromCenter(center: center, width: size, height: size);
      // Sombra
      canvas.drawRect(
        rect.translate(1, 1),
        Paint()
          ..color = Colors.black.withOpacity(0.15)
          ..style = PaintingStyle.fill,
      );
      // Relleno blanco / oscuro
      canvas.drawRect(
        rect,
        Paint()
          ..color = isDarkMode ? const Color(0xFF1E293B) : Colors.white
          ..style = PaintingStyle.fill,
      );
      // Borde con color de selección
      canvas.drawRect(
        rect,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
    }

    drawSquare(start);
    drawSquare(end);
  }

  /// Dibuja handles rectangulares sobre los segmentos ajustables de la flecha.
  void _drawSegmentHandles(Canvas canvas, Connection connection, Offset start,
      Offset end, Color color) {
    final seed = connection.source.id.hashCode ^ connection.target.id.hashCode;
    final route = _getOrthogonalRoute(
        start, end, connection.source, connection.target,
        seed: seed, midOffset: connection.midPointOffset);

    if (route.isEmpty) return;

    Offset prev = start;
    for (int i = 0; i < route.length; i++) {
      final wp = route[i];
      final len = (wp - prev).distance;
      if (len > 10) {
        final center = (prev + wp) / 2;
        final isHorizontal = (prev.dy - wp.dy).abs() < 2.0;

        _HandleType type = _HandleType.mid;
        if (i == 0)
          type = _HandleType.source;
        else if (i == route.length - 1) type = _HandleType.target;

        final bool isDragged = connection == draggingHandleConnection &&
            type == draggingHandleType;

        _drawSingleHandle(canvas, center, isHorizontal, color, isDragged);
      }
      prev = wp;
    }
  }

  void _drawSingleHandle(Canvas canvas, Offset center, bool isHorizontal,
      Color color, bool isDragged) {
    // Dimensiones del handle (como en Lucidchart)
    const double handleLong = 24.0;
    const double handleShort = 10.0;
    final double hw = isHorizontal ? handleShort : handleLong;
    final double hh = isHorizontal ? handleLong : handleShort;

    final handleRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: hw, height: hh),
      const Radius.circular(5), // Forma de cápsula
    );

    // Fondo blanco / oscuro o relleno azul si está siendo arrastrado
    final fillPaint = Paint()
      ..color = isDragged
          ? color
          : (isDarkMode ? const Color(0xFF1E293B) : Colors.white)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(handleRect, fillPaint);

    // Borde con el color de selección
    final borderPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    canvas.drawRRect(handleRect, borderPaint);

    // Líneas interiores que indican la dirección de arrastre
    final linePaint = Paint()
      ..color = isDragged ? Colors.white : color.withOpacity(0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    if (isHorizontal) {
      // Flechas verticales ↕
      canvas.drawLine(Offset(center.dx, center.dy - 4),
          Offset(center.dx, center.dy + 4), linePaint);
      canvas.drawLine(Offset(center.dx - 2, center.dy - 3),
          Offset(center.dx, center.dy - 5), linePaint);
      canvas.drawLine(Offset(center.dx + 2, center.dy - 3),
          Offset(center.dx, center.dy - 5), linePaint);
      canvas.drawLine(Offset(center.dx - 2, center.dy + 3),
          Offset(center.dx, center.dy + 5), linePaint);
      canvas.drawLine(Offset(center.dx + 2, center.dy + 3),
          Offset(center.dx, center.dy + 5), linePaint);
    } else {
      // Flechas horizontales ↔
      canvas.drawLine(Offset(center.dx - 4, center.dy),
          Offset(center.dx + 4, center.dy), linePaint);
      canvas.drawLine(Offset(center.dx - 5, center.dy - 2),
          Offset(center.dx - 3, center.dy), linePaint);
      canvas.drawLine(Offset(center.dx - 5, center.dy + 2),
          Offset(center.dx - 3, center.dy), linePaint);
      canvas.drawLine(Offset(center.dx + 5, center.dy - 2),
          Offset(center.dx + 3, center.dy), linePaint);
      canvas.drawLine(Offset(center.dx + 5, center.dy + 2),
          Offset(center.dx + 3, center.dy), linePaint);
    }
  }

  void _drawArrow(Canvas canvas, Offset start, Offset end, {Color? color}) {
    final direction = (end - start).normalize();
    final perpendicular = Offset(-direction.dy, direction.dx);

    final arrowBase = end - direction * FlowDiagramPainter.arrowSize;
    final arrowLeft =
        arrowBase - perpendicular * FlowDiagramPainter.arrowSize / 2;
    final arrowRight =
        arrowBase + perpendicular * FlowDiagramPainter.arrowSize / 2;

    final arrowPath = Path()
      ..moveTo(end.dx, end.dy)
      ..lineTo(arrowLeft.dx, arrowLeft.dy)
      ..lineTo(arrowRight.dx, arrowRight.dy)
      ..close();

    canvas.drawPath(
      arrowPath,
      Paint()..color = color ?? (isDarkMode ? Colors.white : Colors.black),
    );
  }

  void _drawConnectionLabel(
      Canvas canvas, Connection connection, Offset start, Offset end) {
    // Calcular el punto medio según el tipo de conexión
    Offset midpoint;

    if (connection.isLoopBack) {
      // Para flechas cuadradas, colocar la etiqueta en el lado izquierdo (parte vertical)
      final offset = 40.0;
      final midY = (start.dy + end.dy) / 2;
      midpoint = Offset(start.dx - offset, midY);
    } else {
      // Para flechas rectas, usar el punto medio normal
      midpoint = Offset(
        (start.dx + end.dx) / 2,
        (start.dy + end.dy) / 2,
      );
    }

    final textSpan = TextSpan(
      text: DiagramText.ofLabel(
          connection.label, DiagramLanguageService().language),
      style: const TextStyle(
        fontSize: 12,
        color: Colors.black,
        backgroundColor: Color(0xBBFFFFFF),
      ),
    );
    final textPainter = TextPainter(
      text: textSpan,
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );

    textPainter.layout();

    // Desplazamiento pequeño para que no esté directamente sobre la línea
    // Para flechas cuadradas, colocar a la izquierda de la línea vertical
    final offset = connection.isLoopBack
        ? Offset(
            midpoint.dx -
                textPainter.width -
                8, // A la izquierda de la línea vertical
            midpoint.dy - textPainter.height / 2,
          )
        : Offset(
            midpoint.dx - textPainter.width / 2,
            midpoint.dy - textPainter.height - 5,
          );

    // Dibujar un rectángulo de fondo
    final rect = Rect.fromLTWH(
      offset.dx - 2,
      offset.dy - 2,
      textPainter.width + 4,
      textPainter.height + 4,
    );
    canvas.drawRect(
      rect,
      Paint()..color = Colors.white.withOpacity(0.8),
    );

    textPainter.paint(canvas, offset);
  }
}
