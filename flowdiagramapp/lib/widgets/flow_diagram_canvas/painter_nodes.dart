part of '../flow_diagram_canvas_final.dart';

/// Dibujo de nodos: símbolo ISO 5807, selección, puntos de conexión,
/// manejadores de tamaño y texto.
extension _PainterNodes on FlowDiagramPainter {
  void _drawNode(Canvas canvas, DiagramNode node) {
    canvas.save();

    // Si este nodo se está arrastrando, usar la posición temporal
    Offset nodePosition = node.position;
    if (node == draggingNode && currentDragPosition != null) {
      nodePosition = currentDragPosition!;
    }

    canvas.translate(nodePosition.dx, nodePosition.dy);

    // Obtener la forma del nodo según su tipo
    final path = node.getPath();

    // Obtener el color específico del tipo de nodo
    Color nodeColor = _getNodeColorByType(node.type);
    if (node.metadata['customColor'] != null) {
      nodeColor = Color(node.metadata['customColor'] as int);
    }

    // Crear paint personalizado para este nodo
    final nodeFillPaintCustom = Paint()
      ..color = nodeColor.withOpacity(node == draggingNode ? 0.3 : 0.1)
      ..style = PaintingStyle.fill;

    final nodeStrokeCustom = Paint()
      ..color = nodeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    // ─── Rectángulo azul de selección (overlay) ───
    if (node == selectedNode) {
      _drawSelectionOverlay(canvas, node);
    }

    // Dibujar el fondo del nodo con color específico
    canvas.drawPath(path, nodeFillPaintCustom);

    // Check if this node uses dashed stroke (annotation/comment symbols)
    final usesDashed = node.usesDashedStroke;

    // Dibujar el borde con estilo adecuado según el estado del nodo
    if (node == selectedNode) {
      if (usesDashed) {
        _drawDashedPath(canvas, path, selectedNodePaint);
      } else {
        canvas.drawPath(path, selectedNodePaint);
      }
    } else if (node == draggingNode) {
      // Estilo especial para nodo que se está arrastrando
      final draggingPaint = Paint()
        ..color = nodeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0;
      if (usesDashed) {
        _drawDashedPath(canvas, path, draggingPaint);
      } else {
        canvas.drawPath(path, draggingPaint);
      }

      // Agregar sombra durante el arrastre
      final shadowPaint = Paint()
        ..color = Colors.black.withOpacity(0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;
      canvas.save();
      canvas.translate(2, 2);
      if (usesDashed) {
        _drawDashedPath(canvas, path, shadowPaint);
      } else {
        canvas.drawPath(path, shadowPaint);
      }
      canvas.restore();
    } else {
      if (usesDashed) {
        _drawDashedPath(canvas, path, nodeStrokeCustom);
      } else {
        canvas.drawPath(path, nodeStrokeCustom);
      }
    }

    // Dibujar texto del nodo
    _drawNodeText(canvas, node);

    // ─── Puntos de conexión del nodo seleccionado ───
    if (node == selectedNode) {
      _drawConnectionPoints(canvas, node);
      _drawResizeHandles(canvas, node);
    }

    canvas.restore();
  }

  /// Dibuja un rectángulo redondeado azul semi-transparente alrededor del nodo seleccionado
  void _drawSelectionOverlay(Canvas canvas, DiagramNode node) {
    const double margin = 8.0;
    const double borderRadius = 6.0;

    // Color azul de selección basado en el tema
    final Color selectionColor = isDarkMode
        ? const Color(0xFF3B82F6) // Azul para modo oscuro
        : const Color(0xFF2563EB); // Azul para modo claro

    final selectionRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        -margin,
        -margin,
        node.size.width + margin * 2,
        node.size.height + margin * 2,
      ),
      const Radius.circular(borderRadius),
    );

    // Relleno semi-transparente azul
    final fillPaint = Paint()
      ..color = selectionColor.withOpacity(0.10)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(selectionRect, fillPaint);

    // Borde azul semi-transparente con patrón de línea discontinua sutil
    final borderPaint = Paint()
      ..color = selectionColor.withOpacity(0.50)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRRect(selectionRect, borderPaint);
  }

  /// Dibuja los 4 puntos de conexión interactivos (top, bottom, left, right)
  void _drawConnectionPoints(Canvas canvas, DiagramNode node) {
    const double pointRadius = 7.0;
    const double outerRingRadius = 10.0;

    // Color azul del tema
    final Color pointColor =
        isDarkMode ? const Color(0xFF3B82F6) : const Color(0xFF2563EB);

    // Los 4 puntos de conexión en coordenadas locales del nodo
    final List<Offset> points = [
      Offset(node.size.width / 2, 0), // Top
      Offset(node.size.width / 2, node.size.height), // Bottom
      Offset(0, node.size.height / 2), // Left
      Offset(node.size.width, node.size.height / 2), // Right
    ];

    for (final point in points) {
      // Anillo exterior tenue (amplía área visual de toque)
      final outerRingPaint = Paint()
        ..color = pointColor.withOpacity(0.15)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(point, outerRingRadius, outerRingPaint);

      // Sombra sutil detrás del punto
      final shadowPaint = Paint()
        ..color = Colors.black.withOpacity(0.12)
        ..style = PaintingStyle.fill
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.0);
      canvas.drawCircle(
          point + const Offset(0.5, 0.5), pointRadius, shadowPaint);

      // Relleno blanco del punto
      final fillPaint = Paint()
        ..color = isDarkMode ? const Color(0xFF1E293B) : Colors.white
        ..style = PaintingStyle.fill;
      canvas.drawCircle(point, pointRadius, fillPaint);

      // Borde azul del punto
      final borderPaint = Paint()
        ..color = pointColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      canvas.drawCircle(point, pointRadius, borderPaint);

      // Indicador interno (pequeño círculo azul sólido al centro)
      final innerDotPaint = Paint()
        ..color = pointColor.withOpacity(0.4)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(point, 3.0, innerDotPaint);
    }
  }

  /// Dibuja los 4 handles cuadrados de esquina para redimensionar el nodo seleccionado.
  void _drawResizeHandles(Canvas canvas, DiagramNode node) {
    const double r = 7.0;
    final Color accent =
        isDarkMode ? const Color(0xFF60A5FA) : const Color(0xFF2563EB);

    // Esquinas en coordenadas locales del nodo (el canvas ya está trasladado)
    final List<Offset> corners = [
      const Offset(0, 0), // topLeft
      Offset(node.size.width, 0), // topRight
      Offset(0, node.size.height), // bottomLeft
      Offset(node.size.width, node.size.height), // bottomRight
    ];

    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.18)
      ..style = PaintingStyle.fill;
    final fillPaint = Paint()
      ..color = isDarkMode ? const Color(0xFF1E293B) : Colors.white
      ..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    for (final c in corners) {
      final rect = Rect.fromCenter(center: c, width: r * 2, height: r * 2);
      final rRect = RRect.fromRectAndRadius(rect, const Radius.circular(2));
      final shadowRect = RRect.fromRectAndRadius(
          rect.translate(1, 1), const Radius.circular(2));
      canvas.drawRRect(shadowRect, shadowPaint);
      canvas.drawRRect(rRect, fillPaint);
      canvas.drawRRect(rRect, borderPaint);
    }
  }

  Color _getNodeColorByType(NodeType type) {
    switch (type) {
      case NodeType.terminal:
        return nodeColors['terminal']!;
      case NodeType.process:
        return nodeColors['process']!;
      case NodeType.decision:
        return nodeColors['decision']!;
      case NodeType.data:
        return nodeColors['data']!;
      case NodeType.preparation:
        return nodeColors['preparation'] ?? nodeColors['loop'] ?? Colors.orange;
      case NodeType.predefinedProcess:
        return nodeColors['predefinedProcess'] ??
            nodeColors['subprocess'] ??
            Colors.purple;
      default:
        // ISO 5807 symbols - return a color based on category
        return _getISOSymbolColor(type);
    }
  }

  Color _getISOSymbolColor(NodeType type) {
    switch (type.isoCategory) {
      case 'Data':
        return Colors.blue.shade400;
      case 'Process':
        return Colors.green.shade400;
      case 'Special':
        return Colors.amber.shade400;
      default:
        return Colors.grey;
    }
  }

  void _drawNodeText(Canvas canvas, DiagramNode node) {
    final textSpan = TextSpan(
      text: DiagramText.ofNode(node, DiagramLanguageService().language),
      style: nodeTextStyle,
    );

    final textPainter = TextPainter(
      text: textSpan,
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );

    textPainter.layout(maxWidth: node.size.width - 10);

    final xCenter = (node.size.width - textPainter.width) / 2;
    final yCenter = (node.size.height - textPainter.height) / 2;
    textPainter.paint(canvas, Offset(xCenter, yCenter));
  }
}
