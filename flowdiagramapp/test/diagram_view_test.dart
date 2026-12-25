import 'package:flowdiagramapp/models/diagram_node.dart';
import 'package:flowdiagramapp/models/diagram_view.dart';
import 'package:flowdiagramapp/services/template_definitions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Lienzo aproximado de un teléfono, sin el panel lateral.
  const canvas = Size(296, 690);

  DiagramNode node(double x, double y) => DiagramNode(
      id: '$x-$y', type: NodeType.process, position: Offset(x, y), text: 'x');

  Rect onScreen(List<DiagramNode> nodes, DiagramView view) => nodes
      .map((n) => Rect.fromPoints(
          n.position * view.scale + view.pan,
          (n.position + n.size.bottomRight(Offset.zero)) * view.scale +
              view.pan))
      .reduce((a, b) => a.expandToInclude(b));

  test('sin nodos se queda la vista inicial', () {
    final view = DiagramView.fit([], canvas);
    expect(view.pan, Offset.zero);
    expect(view.scale, 1.0);
  });

  test('un diagrama pequeño se centra sin ampliarlo', () {
    final nodes = [node(900, 40)];
    final view = DiagramView.fit(nodes, canvas);
    expect(view.scale, 1.0);
    expect((onScreen(nodes, view).center - canvas.center(Offset.zero)).distance,
        lessThan(0.01));
  });

  test('también encuentra nodos en posiciones negativas', () {
    final nodes = [node(-500, -300), node(-400, 100)];
    final shown = onScreen(nodes, DiagramView.fit(nodes, canvas));
    expect(shown.left, greaterThanOrEqualTo(0));
    expect(shown.right, lessThanOrEqualTo(canvas.width));
  });

  test('todas las plantillas se abren con el inicio y el ancho a la vista',
      () async {
    for (final template in await TemplateDefinitions.getAllTemplates()) {
      final view = DiagramView.fit(template.nodes, canvas);
      final shown = onScreen(template.nodes, view);
      expect(shown.left, greaterThanOrEqualTo(0), reason: template.name);
      expect(shown.right, lessThanOrEqualTo(canvas.width),
          reason: template.name);
      expect(shown.top, inInclusiveRange(0, canvas.height / 2),
          reason: template.name);
      if (shown.bottom > canvas.height) {
        // Solo los diagramas muy largos siguen hacia abajo.
        expect(view.scale, lessThanOrEqualTo(DiagramView.readableScale),
            reason: template.name);
      }
    }
  });
}
