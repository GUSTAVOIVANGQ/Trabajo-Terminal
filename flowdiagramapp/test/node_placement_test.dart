import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flowdiagramapp/l10n/app_text.dart';
import 'package:flowdiagramapp/models/diagram_node.dart';
import 'package:flowdiagramapp/models/diagram_view.dart';
import 'package:flowdiagramapp/models/node_placement.dart';
import 'package:flowdiagramapp/screens/editor_screen.dart';
import 'package:flowdiagramapp/widgets/editor_side_panel.dart';
import 'package:flowdiagramapp/widgets/flow_diagram_canvas_final.dart';
import 'package:flowdiagramapp/widgets/programming_concepts_palette.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  var count = 0;
  DiagramNode node(double x, double y, [NodeType type = NodeType.process]) =>
      DiagramNode(
          id: '${count++}', type: type, position: Offset(x, y), text: 'x');

  const visible = Rect.fromLTWH(0, 0, 296, 690);

  void place(List<DiagramNode> added, List<DiagramNode> existing,
          {DiagramNode? anchor}) =>
      NodePlacement.place(added,
          existing: existing, anchor: anchor, visible: visible);

  group('lugar de los nodos nuevos', () {
    test('el primero va arriba en el centro de lo que se ve', () {
      final first = node(0, 0);
      place([first], []);
      final rect = NodePlacement.rectOf(first);
      expect(rect.center.dx, visible.center.dx);
      expect(rect.top, NodePlacement.gap);
    });

    test('el siguiente va debajo del anterior y alineado con él', () {
      final start = node(50, 40, NodeType.terminal);
      final next = node(0, 0);
      place([next], [start], anchor: start);
      final above = NodePlacement.rectOf(start);
      final below = NodePlacement.rectOf(next);
      expect(below.center.dx, above.center.dx);
      expect(below.top, above.bottom + NodePlacement.gap);
    });

    test('si debajo está ocupado busca el hueco libre más cercano', () {
      final a = node(50, 40);
      final b = node(50, 150);
      final c = node(50, 260);
      final next = node(0, 0);
      place([next], [a, b, c], anchor: a);
      for (final other in [a, b, c]) {
        expect(NodePlacement.rectOf(next).overlaps(NodePlacement.rectOf(other)),
            isFalse);
      }
      expect(NodePlacement.rectOf(next).left, greaterThan(50 + 160));
    });

    test('un comentario va al lado del nodo', () {
      final a = node(50, 40);
      final comment = node(0, 0, NodeType.comment);
      place([comment], [a], anchor: a);
      expect(comment.position, const Offset(50 + 160 + NodePlacement.gap, 40));
    });

    test('un grupo se mueve sin cambiar su forma', () {
      final a = node(50, 40);
      final b = node(50, 150);
      final group = [node(0, 0), node(-120, 150), node(120, 150)];
      place(group, [a, b], anchor: a);
      expect(group[1].position - group[0].position, const Offset(-120, 150));
      expect(group[2].position - group[0].position, const Offset(120, 150));
      for (final other in [a, b]) {
        expect(
            NodePlacement.boundsOf(group).overlaps(NodePlacement.rectOf(other)),
            isFalse);
      }
    });

    test('se continúa desde el nodo seleccionado si se ve', () {
      final a = node(50, 40);
      final b = node(50, 150);
      final far = node(50, 5000);
      final nodes = [a, b, far];
      expect(NodePlacement.anchorIn(visible, nodes, selected: a), a);
      expect(NodePlacement.anchorIn(visible, nodes, selected: far), b);
      expect(NodePlacement.anchorIn(visible, nodes), b);
      expect(NodePlacement.anchorIn(visible, [far]), isNull);
    });
  });

  group('mostrar lo nuevo', () {
    const canvas = Size(296, 690);
    const buttons = Rect.fromLTRB(224, 420, 280, 600);

    Rect shown(Rect target, DiagramView view) {
      final result =
          view.reveal(target, canvas: canvas, buttons: buttons, bottom: 618);
      return target.topLeft * result.scale + result.pan &
          target.size * result.scale;
    }

    test('no mueve la vista si ya se ve', () {
      const target = Rect.fromLTWH(60, 100, 160, 80);
      expect(shown(target, DiagramView.initial), target);
    });

    test('nada queda debajo de los botones ni de la barra', () {
      for (var x = -500.0; x <= 500; x += 50) {
        for (var y = -500.0; y <= 1500; y += 50) {
          final rect = shown(Rect.fromLTWH(x, y, 160, 80), DiagramView.initial);
          expect(rect.overlaps(buttons), isFalse, reason: '$x, $y');
          expect(rect.left, greaterThanOrEqualTo(0));
          expect(rect.right, lessThanOrEqualTo(canvas.width));
          expect(rect.top, greaterThanOrEqualTo(0));
          expect(rect.bottom, lessThanOrEqualTo(618));
        }
      }
    });

    test('aleja el zoom si no cabe, sin dejarlo ilegible', () {
      const big = Rect.fromLTWH(0, 0, 360, 560);
      final view = DiagramView.initial
          .reveal(big, canvas: canvas, buttons: buttons, bottom: 618);
      expect(view.scale, inExclusiveRange(DiagramView.readableScale, 1.0));
      final huge = DiagramView.initial.reveal(
          const Rect.fromLTWH(0, 0, 3000, 3000),
          canvas: canvas,
          buttons: buttons,
          bottom: 618);
      expect(huge.scale, DiagramView.readableScale);
    });
  });

  group('editor', () {
    setUpAll(() async {
      setupFirebaseCoreMocks();
      await Firebase.initializeApp();
    });

    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    FlowDiagramCanvas canvas(WidgetTester tester) =>
        tester.widget(find.byType(FlowDiagramCanvas));

    EditorSidePanel panel(WidgetTester tester) =>
        tester.widget(find.byType(EditorSidePanel));

    Future<void> open(WidgetTester tester) async {
      tester.view.physicalSize = const Size(384, 832);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({'tutorial_shown_editor': true});
      await tester.pumpWidget(const MaterialApp(home: EditorScreen()));
      await settle(tester);
    }

    Future<void> add(WidgetTester tester, NodeType type) async {
      panel(tester).onNodeSelected(type);
      await settle(tester);
      if (type == NodeType.manualOperation) {
        await tester.enterText(find.byType(TextField).last, 'x');
        await settle(tester);
      }
      await tester.tap(find.text(tr('Guardar')).last);
      await settle(tester);
    }

    void expectNoOverlap(List<DiagramNode> nodes) {
      for (final a in nodes) {
        for (final b in nodes) {
          if (a == b) continue;
          expect(NodePlacement.rectOf(a).overlaps(NodePlacement.rectOf(b)),
              isFalse,
              reason: '${a.text} / ${b.text}');
        }
      }
    }

    /// El nodo recién agregado se ve y ningún botón lo tapa.
    void expectInView(WidgetTester tester, DiagramNode node) {
      final view = canvas(tester);
      final area = tester.getRect(find.byType(FlowDiagramCanvas));
      final rect = NodePlacement.rectOf(node);
      final shown = area.topLeft + rect.topLeft * view.scale + view.panOffset &
          rect.size * view.scale;
      expect(area.expandToInclude(shown), area);
      for (final button
          in tester.widgetList(find.byType(FloatingActionButton))) {
        expect(shown.overlaps(tester.getRect(find.byWidget(button))), isFalse);
      }
    }

    testWidgets('varios nodos seguidos no se enciman y siempre se ven',
        (tester) async {
      await open(tester);
      await add(tester, NodeType.terminal);
      for (var i = 0; i < 7; i++) {
        await add(tester, NodeType.manualOperation);
        expect(canvas(tester).nodes, hasLength(i + 2));
        expectInView(tester, canvas(tester).nodes.last);
      }
      expectNoOverlap(canvas(tester).nodes);
      // Forman una columna, listos para conectarse.
      expect(
          canvas(tester)
              .nodes
              .map((n) => NodePlacement.rectOf(n).center.dx)
              .toSet(),
          hasLength(1));
      expect(tester.takeException(), isNull);
    });

    testWidgets('las estructuras tampoco se enciman', (tester) async {
      await open(tester);
      for (final concept in [
        ProgrammingConceptType.loopFor,
        ProgrammingConceptType.loopWhile,
        ProgrammingConceptType.loopDoWhile,
        ProgrammingConceptType.ifElse,
        ProgrammingConceptType.switchStructure,
      ]) {
        panel(tester).onConceptSelected(concept);
        await settle(tester);
        expectNoOverlap(canvas(tester).nodes);
      }
      expect(canvas(tester).nodes, hasLength(17));
      expect(tester.takeException(), isNull);
      await tester.pump(const Duration(seconds: 20));
    });

    testWidgets('después de deshacer se puede seguir agregando',
        (tester) async {
      await open(tester);
      await add(tester, NodeType.terminal);
      await add(tester, NodeType.manualOperation);
      await tester.tap(find.byIcon(Icons.undo));
      await settle(tester);
      await add(tester, NodeType.manualOperation);
      expect(canvas(tester).nodes, hasLength(2));
      expectNoOverlap(canvas(tester).nodes);
    });
  });
}
