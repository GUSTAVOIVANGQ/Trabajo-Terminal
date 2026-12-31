import 'package:flutter/material.dart';

import '../models/diagram_node.dart';
import '../models/diagram_view.dart';
import '../models/flow_keywords.dart';
import '../services/diagram_language_service.dart';
import '../themes/app_themes.dart';
import 'flow_diagram_canvas_final.dart';

/// Dibujo pequeño de un diagrama, para reconocerlo por su forma.
///
/// No muestra los comentarios, que ocupan mucho y casi no se leen. Si no hay
/// nada más que mostrar, usa [placeholder].
class DiagramThumbnail extends StatelessWidget {
  final List<DiagramNode> nodes;
  final List<Connection> connections;
  final Widget placeholder;

  const DiagramThumbnail({
    super.key,
    required this.nodes,
    required this.connections,
    required this.placeholder,
  });

  @override
  Widget build(BuildContext context) {
    if (nodes.every(_isComment)) return placeholder;
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: DiagramThumbnailPainter(
          nodes: nodes,
          connections: connections,
          isDarkMode: Theme.of(context).brightness == Brightness.dark,
          language: DiagramLanguageService().language,
        ),
      ),
    );
  }
}

bool _isComment(DiagramNode node) => node.type == NodeType.comment;

class DiagramThumbnailPainter extends CustomPainter {
  final List<DiagramNode> nodes;
  final List<Connection> connections;
  final bool isDarkMode;

  /// Idioma de los textos; solo sirve para saber cuándo volver a dibujar.
  final FlowLanguage language;

  const DiagramThumbnailPainter({
    required this.nodes,
    required this.connections,
    required this.isDarkMode,
    required this.language,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final boxes = {
      for (final node in nodes)
        if (!_isComment(node)) node: node.position & node.size,
    };
    if (boxes.isEmpty) return;
    final arrows = {
      for (final connection in connections)
        if (!_isComment(connection.source) && !_isComment(connection.target))
          connection: _boxOf(paintedConnectionPath(connection)),
    };
    final view = DiagramView.thumbnail(
      [...boxes.values, ...arrows.values]
          .reduce((a, b) => a.expandToInclude(b)),
      size,
    );

    // De un diagrama largo solo se dibuja lo que cabe. El margen es por las
    // líneas rectas, cuya caja no tiene ancho, y por las etiquetas.
    final visible = view.visibleRect(size).inflate(40);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    FlowDiagramPainter(
      nodes: [
        for (final MapEntry(key: node, value: box) in boxes.entries)
          if (visible.overlaps(box)) node,
      ],
      connections: [
        for (final MapEntry(key: connection, value: box) in arrows.entries)
          if (visible.overlaps(box.inflate(1))) connection,
      ],
      panOffset: view.pan,
      scale: view.scale,
      showGrid: false,
      themeOverride: isDarkMode ? AppThemes.darkTheme : AppThemes.lightTheme,
      isDarkModeOverride: isDarkMode,
    ).paint(canvas, size);
    canvas.restore();
  }

  static Rect _boxOf(List<Offset> points) => points
      .map((point) => point & Size.zero)
      .reduce((a, b) => a.expandToInclude(b));

  /// El inicio crea listas nuevas cada vez que lee los diagramas, así que basta
  /// con ver si son las mismas para no redibujar al escribir en el buscador.
  @override
  bool shouldRepaint(DiagramThumbnailPainter oldDelegate) =>
      !identical(nodes, oldDelegate.nodes) ||
      !identical(connections, oldDelegate.connections) ||
      isDarkMode != oldDelegate.isDarkMode ||
      language != oldDelegate.language;
}
