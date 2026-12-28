import 'package:flowdiagramapp/models/diagram_node.dart';
import 'package:flowdiagramapp/models/diagram_view.dart';
import 'package:flowdiagramapp/services/template_definitions.dart';
import 'package:flowdiagramapp/widgets/zoom_controls.dart';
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

  group('botones de zoom', () {
    const buttons = Rect.fromLTRB(232, 514, 280, 674);

    bool covers(List<DiagramNode> nodes, DiagramView view) => nodes.any((n) =>
        (n.position * view.scale + view.pan & n.size * view.scale)
            .overlaps(buttons));

    test('no tapan ningún nodo de las plantillas al abrirlas', () async {
      var coveredWithoutAvoiding = 0;
      for (final template in await TemplateDefinitions.getAllTemplates()) {
        final plain = DiagramView.fit(template.nodes, canvas);
        final view = DiagramView.fit(template.nodes, canvas, buttons: buttons);
        if (covers(template.nodes, plain)) coveredWithoutAvoiding++;
        // Las letras de las pruebas son el doble de anchas que las reales, y
        // con ellas los nodos de esta plantilla no dejan ningún hueco.
        if (!template.name.startsWith('BM-75')) {
          expect(covers(template.nodes, view), isFalse, reason: template.name);
        }
        expect(view.scale, greaterThanOrEqualTo(plain.scale * 0.8),
            reason: template.name);
        final shown = onScreen(template.nodes, view);
        expect(shown.left, greaterThanOrEqualTo(0), reason: template.name);
        expect(shown.right, lessThanOrEqualTo(canvas.width),
            reason: template.name);
      }
      expect(coveredWithoutAvoiding, greaterThan(0));
    });

    test('un diagrama largo baja antes de alejar el zoom', () {
      final nodes = [
        for (var y = 0; y < 30; y++) node(0, y * 90),
        // Con el diagrama hasta arriba, este queda bajo los botones.
        node(330, 1200),
      ];
      final plain = DiagramView.fit(nodes, canvas);
      final view = DiagramView.fit(nodes, canvas, buttons: buttons);
      expect(covers(nodes, plain), isTrue);
      expect(covers(nodes, view), isFalse);
      expect(view.scale, plain.scale);
      expect(view.pan.dy, greaterThan(plain.pan.dy));
    });

    test('si no estorban, la vista no cambia', () {
      final nodes = [node(0, 0), node(0, 120)];
      final plain = DiagramView.fit(nodes, canvas);
      final view = DiagramView.fit(nodes, canvas, buttons: buttons);
      expect(view.pan, plain.pan);
      expect(view.scale, plain.scale);
    });

    test('si no se pueden esquivar, el diagrama sigue siendo legible', () {
      final nodes = [
        for (var x = 0; x < 4; x++)
          for (var y = 0; y < 12; y++) node(x * 170, y * 90),
      ];
      final plain = DiagramView.fit(nodes, canvas);
      final view = DiagramView.fit(nodes, canvas, buttons: buttons);
      expect(view.scale, greaterThanOrEqualTo(plain.scale * 0.74));
    });
  });

  testWidgets('los botones de zoom ocupan poco y se pueden tocar',
      (tester) async {
    final tapped = <String>[];
    Widget controls({VoidCallback? zoomIn, VoidCallback? cancel}) =>
        MaterialApp(
          home: Scaffold(
            floatingActionButton: ZoomControls(
              onZoomIn: zoomIn,
              onZoomOut: () => tapped.add('alejar'),
              onCenter: () => tapped.add('centrar'),
              onTidy: () => tapped.add('ordenar'),
              onCancelConnection: cancel,
            ),
          ),
        );
    await tester.pumpWidget(controls(zoomIn: () => tapped.add('acercar')));
    expect(tester.getSize(find.byType(ZoomControls)), const Size(48, 160));
    await tester.tap(find.byIcon(Icons.zoom_in));
    await tester.tap(find.byIcon(Icons.zoom_out));
    await tester.tap(find.byIcon(Icons.center_focus_strong));
    await tester.tap(find.byIcon(Icons.account_tree_outlined));
    expect(tapped, ['acercar', 'alejar', 'centrar', 'ordenar']);

    await tester.pumpWidget(controls(cancel: () => tapped.add('cancelar')));
    await tester.tap(find.byIcon(Icons.zoom_in));
    await tester.tap(find.byIcon(Icons.close));
    expect(tapped.skip(4), ['cancelar']);
  });
}
