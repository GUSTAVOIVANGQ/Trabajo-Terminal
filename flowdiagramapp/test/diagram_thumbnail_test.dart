import 'package:flowdiagramapp/models/diagram_node.dart';
import 'package:flowdiagramapp/models/diagram_view.dart';
import 'package:flowdiagramapp/models/flow_keywords.dart';
import 'package:flowdiagramapp/services/template_definitions.dart';
import 'package:flowdiagramapp/widgets/diagram_thumbnail.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tamaño aproximado de la miniatura en un teléfono.
const _size = Size(164, 129);

DiagramNode _node(String id, Offset position,
        [NodeType type = NodeType.process]) =>
    DiagramNode(id: id, type: type, position: position, text: id);

/// [count] nodos en columna, unidos uno tras otro.
({List<DiagramNode> nodes, List<Connection> connections}) _column(int count) {
  final nodes = [
    for (var i = 0; i < count; i++) _node('n$i', Offset(0, i * 120))
  ];
  return (
    nodes: nodes,
    connections: [
      for (var i = 1; i < count; i++)
        Connection(source: nodes[i - 1], target: nodes[i]),
    ],
  );
}

DiagramThumbnailPainter _painter(
        List<DiagramNode> nodes, List<Connection> connections,
        {bool isDarkMode = false, FlowLanguage language = FlowLanguage.es}) =>
    DiagramThumbnailPainter(
        nodes: nodes,
        connections: connections,
        isDarkMode: isDarkMode,
        language: language);

/// Cuántos textos dibuja la miniatura: uno por nodo o etiqueta.
int _texts(List<DiagramNode> nodes, List<Connection> connections) {
  final canvas = TestRecordingCanvas();
  _painter(nodes, connections).paint(canvas, _size);
  return canvas.invocations
      .where((call) => call.invocation.memberName == #drawParagraph)
      .length;
}

Widget _app(Widget child, {Brightness brightness = Brightness.light}) =>
    MaterialApp(
      theme: ThemeData(brightness: brightness),
      home: Center(child: SizedBox.fromSize(size: _size, child: child)),
    );

void main() {
  Rect shown(Rect bounds) {
    final view = DiagramView.thumbnail(bounds, _size);
    return bounds.topLeft * view.scale + view.pan & bounds.size * view.scale;
  }

  bool isInside(Rect rect) =>
      rect.left >= 0 &&
      rect.right <= _size.width &&
      rect.top >= 0 &&
      rect.bottom <= _size.height;

  test('un diagrama corto se ve completo y centrado', () {
    final rect = shown(const Rect.fromLTWH(-300, 500, 240, 400));
    expect(isInside(rect), isTrue);
    expect((rect.center - _size.center(Offset.zero)).distance, lessThan(0.01));
  });

  test('uno largo se ve desde arriba y completo a lo ancho', () {
    final rect = shown(const Rect.fromLTWH(100, -200, 700, 9000));
    expect(rect.top, closeTo(8, 0.01));
    expect(rect.bottom, greaterThan(_size.height));
    expect(rect.left, greaterThanOrEqualTo(0));
    expect(rect.right, lessThanOrEqualTo(_size.width));
  });

  test('uno muy ancho se ve completo', () {
    expect(isInside(shown(const Rect.fromLTWH(0, 0, 5000, 300))), isTrue);
  });

  test('no dibuja los comentarios ni las flechas que los unen', () {
    final comment = _node('nota', const Offset(0, -200), NodeType.comment);
    final node = _node('a', Offset.zero);
    final arrow = Connection(source: comment, target: node, label: 'Sí');
    expect(_texts([comment, node], [arrow]), 1);
  });

  test('de un diagrama largo solo dibuja lo que se ve', () {
    final short = _column(3);
    expect(_texts(short.nodes, short.connections), 3);
    final long = _column(100);
    expect(_texts(long.nodes, long.connections), inInclusiveRange(5, 12));
  });

  test('dibuja todas las plantillas', () async {
    for (final template in await TemplateDefinitions.getAllTemplates()) {
      expect(_texts(template.nodes, template.connections), greaterThan(1),
          reason: template.name);
    }
  });

  test('solo se redibuja si cambia algo de lo que muestra', () {
    final (:nodes, :connections) = _column(2);
    final painter = _painter(nodes, connections);
    expect(painter.shouldRepaint(_painter(nodes, connections)), isFalse);
    expect(painter.shouldRepaint(_painter([...nodes], connections)), isTrue);
    expect(painter.shouldRepaint(_painter(nodes, [...connections])), isTrue);
    expect(
        painter.shouldRepaint(_painter(nodes, connections, isDarkMode: true)),
        isTrue);
    expect(
        painter.shouldRepaint(
            _painter(nodes, connections, language: FlowLanguage.en)),
        isTrue);
  });

  testWidgets('sin nada que mostrar deja el ícono', (tester) async {
    for (final nodes in [
      <DiagramNode>[],
      [_node('nota', Offset.zero, NodeType.comment)],
    ]) {
      await tester.pumpWidget(_app(DiagramThumbnail(
          nodes: nodes,
          connections: const [],
          placeholder: const Icon(Icons.article))));
      expect(find.byIcon(Icons.article), findsOneWidget);
    }
  });

  testWidgets('usa los colores del tema y deja pasar los toques',
      (tester) async {
    final (:nodes, :connections) = _column(2);
    for (final brightness in Brightness.values) {
      var taps = 0;
      await tester.pumpWidget(_app(
        GestureDetector(
          onTap: () => taps++,
          child: DiagramThumbnail(
              nodes: nodes,
              connections: connections,
              placeholder: const Icon(Icons.article)),
        ),
        brightness: brightness,
      ));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.article), findsNothing);
      final painter = tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((paint) => paint.painter)
          .whereType<DiagramThumbnailPainter>()
          .single;
      expect(painter.isDarkMode, brightness == Brightness.dark);
      await tester.tap(find.byType(DiagramThumbnail));
      expect(taps, 1);
    }
  });
}
