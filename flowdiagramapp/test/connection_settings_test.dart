import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flowdiagramapp/models/diagram_node.dart';
import 'package:flowdiagramapp/models/saved_diagram.dart';
import 'package:flowdiagramapp/screens/editor_screen.dart';
import 'package:flowdiagramapp/services/diagram_export_service.dart';
import 'package:flowdiagramapp/widgets/flow_diagram_canvas_final.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  List<Object?> settings(Connection c) => [
        c.source.id,
        c.target.id,
        c.label,
        c.isLoopBack,
        c.sourceAnchor,
        c.targetAnchor,
        c.midPointOffset,
        c.sourceOffset,
        c.targetOffset,
      ];

  SavedDiagram diagram({bool isLoopBack = false}) {
    final a = DiagramNode(
        id: 'a',
        type: NodeType.process,
        position: const Offset(40, 40),
        text: 'x = 1');
    final b = DiagramNode(
        id: 'b',
        type: NodeType.process,
        position: const Offset(140, 340),
        text: 'x = 2');
    final date = DateTime(2026);
    return SavedDiagram(
      name: 'prueba',
      createdAt: date,
      updatedAt: date,
      nodes: [a, b],
      connections: [
        Connection(
          source: a,
          target: b,
          label: 'Sí',
          isLoopBack: isLoopBack,
          sourceAnchor: ConnectionAnchor.bottom,
          targetAnchor: ConnectionAnchor.top,
          midPointOffset: 190,
          sourceOffset: 12,
          targetOffset: -9,
        ),
      ],
    );
  }

  group('guardar', () {
    for (final isLoopBack in [true, false]) {
      test('conserva los ajustes de las flechas (cuadrada: $isLoopBack)', () {
        final original = diagram(isLoopBack: isLoopBack);
        final loaded = SavedDiagram.fromMap(original.toMap());
        expect(settings(loaded.connections.single),
            settings(original.connections.single));
      });
    }

    test('los diagramas guardados antes se abren con flechas automáticas', () {
      final map = diagram().toMap()
        ..['connections_data'] = jsonEncode([
          {'source_id': 'a', 'target_id': 'b', 'label': 'Sí'}
        ]);
      expect(settings(SavedDiagram.fromMap(map).connections.single), [
        'a',
        'b',
        'Sí',
        false,
        ConnectionAnchor.auto,
        ConnectionAnchor.auto,
        null,
        0.0,
        0.0,
      ]);
    });

    test('un proyecto importado usa los mismos datos de flecha', () {
      final original = diagram(isLoopBack: true);
      final map = original.toMap();
      final imported = DiagramExportService.importProjectFromJSON(jsonEncode({
        'flowcode_version': '1.0',
        'nodes': jsonDecode(map['nodes_data'] as String),
        'connections': jsonDecode(map['connections_data'] as String),
      }));
      expect(settings(imported.connections.single),
          settings(original.connections.single));
    });
  });

  group('editor', () {
    setUpAll(() async {
      setupFirebaseCoreMocks();
      await Firebase.initializeApp();
    });

    // El editor tiene animaciones que no terminan: pumpAndSettle no sirve.
    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    FlowDiagramCanvas canvas(WidgetTester tester) =>
        tester.widget(find.byType(FlowDiagramCanvas));

    Connection shown(WidgetTester tester) => canvas(tester).connections.single;

    Future<void> open(WidgetTester tester, SavedDiagram diagram) async {
      SharedPreferences.setMockInitialValues({'tutorial_shown_editor': true});
      await tester
          .pumpWidget(MaterialApp(home: EditorScreen(initialDiagram: diagram)));
      await settle(tester);
    }

    /// Selecciona la flecha y arrastra desde un punto del diagrama.
    Future<void> dragArrow(WidgetTester tester, Offset from, Offset delta,
        [Connection? arrow]) async {
      canvas(tester).onConnectionTap!(arrow ?? shown(tester));
      await settle(tester);
      final view = canvas(tester);
      final origin = tester.getTopLeft(find.byType(FlowDiagramCanvas));
      // Con ratón y poco a poco, para empezar justo sobre la flecha.
      final gesture = await tester.startGesture(
          origin + from * view.scale + view.panOffset,
          kind: PointerDeviceKind.mouse);
      for (var i = 0; i < 20; i++) {
        await gesture.moveBy(delta * view.scale / 20);
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await settle(tester);
    }

    Offset middle(Connection c) {
      final points = c.getConnectionPoints();
      return Offset((points[0].dx + points[1].dx) / 2, c.midPointOffset!);
    }

    testWidgets('abrir un diagrama conserva los ajustes', (tester) async {
      final original = diagram();
      await open(tester, original);
      expect(settings(shown(tester)), settings(original.connections.single));
    });

    testWidgets('mover una flecha se puede deshacer y rehacer', (tester) async {
      await open(tester, diagram());
      final before = settings(shown(tester));
      await dragArrow(tester, middle(shown(tester)), const Offset(0, 50));
      final after = settings(shown(tester));
      expect(after, isNot(before));

      await tester.tap(find.byIcon(Icons.undo));
      await settle(tester);
      expect(settings(shown(tester)), before);

      await tester.tap(find.byIcon(Icons.redo));
      await settle(tester);
      expect(settings(shown(tester)), after);
    });

    testWidgets('cambiar el lado de una flecha se puede deshacer',
        (tester) async {
      await open(tester, diagram());
      final connection = shown(tester);
      final before = settings(connection);
      final end = connection.getConnectionPoints()[1];
      await dragArrow(tester, end,
          connection.target.getLeftPoint() + const Offset(15, 0) - end);
      expect(shown(tester).targetAnchor, ConnectionAnchor.left);

      await tester.tap(find.byIcon(Icons.undo));
      await settle(tester);
      expect(settings(shown(tester)), before);
    });

    group('arrastrar la punta a otro nodo', () {
      /// Un inicio, una decisión con sus dos ramas y el fin.
      SavedDiagram branches() {
        DiagramNode node(
                String id, NodeType type, String text, double x, double y) =>
            DiagramNode(id: id, type: type, position: Offset(x, y), text: text);
        final nodes = [
          node('inicio', NodeType.terminal, 'Inicio', 200, 0),
          node('si', NodeType.decision, 'x > 0', 200, 130),
          node('a', NodeType.process, 'x = 1', 40, 300),
          node('b', NodeType.process, 'x = 2', 360, 300),
          node('fin', NodeType.terminal, 'Fin', 200, 460),
        ];
        DiagramNode find(String id) => nodes.firstWhere((n) => n.id == id);
        Connection arrow(String from, String to, [String label = '']) =>
            Connection(source: find(from), target: find(to), label: label);
        final date = DateTime(2026);
        return SavedDiagram(
          name: 'prueba',
          createdAt: date,
          updatedAt: date,
          nodes: nodes,
          connections: [
            arrow('inicio', 'si'),
            arrow('si', 'a', 'Sí'),
            arrow('a', 'fin'),
            arrow('b', 'fin'),
          ],
        );
      }

      List<String> arrows(WidgetTester tester) => [
            for (final c in canvas(tester).connections)
              '${c.source.id}>${c.target.id}${c.label.isEmpty ? '' : ':${c.label}'}',
          ];

      /// Arrastra un extremo de la flecha [index] hasta [at] de otro nodo.
      Future<void> dropOn(WidgetTester tester, int index, String id,
          {bool isSource = false,
          Alignment at = Alignment.center,
          Offset outside = Offset.zero}) async {
        final arrow = canvas(tester).connections[index];
        final node = canvas(tester).nodes.firstWhere((n) => n.id == id);
        final from = arrow.getConnectionPoints()[isSource ? 0 : 1];
        final to = at.withinRect(node.position & node.size) + outside;
        await dragArrow(tester, from, to - from, arrow);
      }

      testWidgets('la conecta con ese nodo y se puede deshacer',
          (tester) async {
        await open(tester, branches());
        final before = arrows(tester);
        await dropOn(tester, 1, 'b', at: const Alignment(-0.9, 0));
        expect(arrows(tester), ['inicio>si', 'si>b:Sí', 'a>fin', 'b>fin']);
        final moved = canvas(tester).connections[1];
        expect(moved.targetAnchor, ConnectionAnchor.left);
        expect(canvas(tester).selectedConnection, same(moved));

        await tester.tap(find.byIcon(Icons.undo));
        await settle(tester);
        expect(arrows(tester), before);

        await tester.tap(find.byIcon(Icons.redo));
        await settle(tester);
        expect(arrows(tester), ['inicio>si', 'si>b:Sí', 'a>fin', 'b>fin']);
      });

      testWidgets('basta con soltarla junto a la orilla', (tester) async {
        await open(tester, branches());
        await dropOn(tester, 1, 'b',
            at: Alignment.centerRight, outside: const Offset(12, 0));
        expect(arrows(tester)[1], 'si>b:Sí');
        expect(
            canvas(tester).connections[1].targetAnchor, ConnectionAnchor.right);
      });

      testWidgets('lejos de todo, la flecha queda como estaba', (tester) async {
        await open(tester, branches());
        final before = settings(canvas(tester).connections[1]);
        await dropOn(tester, 1, 'b',
            at: Alignment.topRight, outside: const Offset(20, -120));
        expect(settings(canvas(tester).connections[1]), before);
      });

      testWidgets('respeta las reglas al crear flechas', (tester) async {
        await open(tester, branches());
        final before = arrows(tester);
        // Nada entra al inicio.
        await dropOn(tester, 1, 'inicio');
        expect(arrows(tester), before);
        // Nada sale del fin.
        await dropOn(tester, 1, 'fin', isSource: true);
        expect(arrows(tester), before);
        // No une un nodo consigo mismo.
        await dropOn(tester, 1, 'si');
        expect(arrows(tester), before);
        // No repite una flecha.
        await dropOn(tester, 2, 'b', isSource: true);
        expect(arrows(tester), before);
        expect(find.text('Ya hay una flecha entre esos dos nodos'),
            findsOneWidget);
      });

      testWidgets('al salir de una decisión toma la rama que falta',
          (tester) async {
        await open(tester, branches());
        await dropOn(tester, 3, 'si', isSource: true);
        expect(arrows(tester), [
          'inicio>si', 'si>a:Sí', 'a>fin', 'si>fin:Falso', //
        ]);
      });

      testWidgets('al dejar la decisión pierde el "Sí"', (tester) async {
        await open(tester, branches());
        await dropOn(tester, 1, 'b', isSource: true);
        expect(arrows(tester)[1], 'b>a');
      });

      testWidgets('si regresa hacia arriba, rodea los nodos', (tester) async {
        final original = branches();
        final [_, _, a, b, _] = original.nodes;
        original.connections[1]
          ..sourceAnchor = ConnectionAnchor.left
          ..targetAnchor = ConnectionAnchor.top;
        original.connections.add(Connection(
          source: a,
          target: b,
          sourceAnchor: ConnectionAnchor.bottom,
          targetAnchor: ConnectionAnchor.left,
        ));
        await open(tester, original);
        await dropOn(tester, 4, 'si', at: const Alignment(-0.9, 0));
        final moved = canvas(tester).connections[4];
        expect(arrows(tester)[4], 'a>si');
        expect(moved.targetAnchor, ConnectionAnchor.left);
        expect(connectionCrossings(moved, canvas(tester).nodes), 0);
        // Por arriba iría encima de la que baja de la decisión.
        expect(moved.sourceAnchor, isNot(ConnectionAnchor.top));
      });

      testWidgets('un retorno cuadrado lo es mientras regrese', (tester) async {
        final original = branches();
        original.connections[1].isLoopBack = true;
        await open(tester, original);
        await dropOn(tester, 1, 'b');
        expect(arrows(tester)[1], 'si>b:Sí');
        expect(canvas(tester).connections[1].isLoopBack, isFalse);

        // Llevar a > b de regreso a la decisión cierra un ciclo.
        final loop = branches();
        final [_, si, a, b, _] = loop.nodes;
        loop.connections.addAll([
          Connection(source: a, target: b, isLoopBack: true),
          Connection(source: si, target: b, label: 'No'),
        ]);
        await tester.pumpWidget(const SizedBox());
        await open(tester, loop);
        await dropOn(tester, 4, 'si');
        expect(arrows(tester)[4], 'a>si');
        expect(canvas(tester).connections[4].isLoopBack, isTrue);
      });
    });

    group('modo conexión', () {
      final notice = find.text('Modo conexión: Toca otro nodo para conectar');

      /// Un inicio y un fin sueltos en una pantalla de teléfono.
      Future<void> openPhone(WidgetTester tester) async {
        tester.view.physicalSize = const Size(384, 832);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final date = DateTime(2026);
        await open(
          tester,
          SavedDiagram(
            name: 'prueba',
            createdAt: date,
            updatedAt: date,
            nodes: [
              for (final (i, id) in ['fin', 'inicio'].indexed)
                DiagramNode(
                    id: id,
                    type: NodeType.terminal,
                    position: Offset(40, 40 + 200.0 * i),
                    text: i == 0 ? 'Fin' : 'Inicio'),
            ],
            connections: [],
          ),
        );
      }

      Rect onScreen(WidgetTester tester, String id) {
        final view = canvas(tester);
        final node = view.nodes.firstWhere((n) => n.id == id);
        return tester.getTopLeft(find.byType(FlowDiagramCanvas)) +
                view.panOffset +
                node.position * view.scale &
            node.size * view.scale;
      }

      Future<void> startConnecting(WidgetTester tester) async {
        await tester.tapAt(onScreen(tester, 'inicio').center);
        await settle(tester);
        await tester.tap(find.byIcon(Icons.link));
        await settle(tester);
        expect(notice, findsOneWidget);
      }

      Future<void> expectConnects(WidgetTester tester, Offset target) async {
        await tester.tapAt(target);
        await settle(tester);
        expect(shown(tester).source.id, 'inicio');
        expect(shown(tester).target.id, 'fin');
        expect(notice, findsNothing);
      }

      testWidgets('el aviso no tapa el nodo de arriba ni mueve los botones',
          (tester) async {
        await openPhone(tester);
        await tester.tapAt(onScreen(tester, 'inicio').center);
        await settle(tester);
        final zoom = tester.getRect(find.byIcon(Icons.zoom_in));
        await startConnecting(tester);
        final target = onScreen(tester, 'fin');
        expect(tester.getRect(notice).overlaps(target), isFalse);
        expect(tester.getRect(find.byIcon(Icons.zoom_in)),
            rectMoreOrLessEquals(zoom));
        await expectConnects(tester, target.topCenter + const Offset(0, 8));
      });

      testWidgets('arrastrar mueve el diagrama aunque se empiece en un nodo',
          (tester) async {
        await openPhone(tester);
        await startConnecting(tester);
        for (final id in ['fin', 'inicio']) {
          final before = onScreen(tester, id);
          final positions = [for (final n in canvas(tester).nodes) n.position];
          await tester.dragFrom(before.center, const Offset(30, 120));
          await settle(tester);
          expect(onScreen(tester, id).top, greaterThan(before.top + 50));
          expect([for (final n in canvas(tester).nodes) n.position], positions);
          expect(canvas(tester).connections, isEmpty);
          expect(notice, findsOneWidget);
        }
        await tester.dragFrom(
            onScreen(tester, 'fin').center, const Offset(0, -160));
        await settle(tester);
        await expectConnects(tester, onScreen(tester, 'fin').center);
      });

      testWidgets('se puede acercar y alejar con botones y con dos dedos',
          (tester) async {
        await openPhone(tester);
        await startConnecting(tester);
        double scale() => canvas(tester).scale;
        final initial = scale();
        await tester.tap(find.byIcon(Icons.zoom_out));
        await settle(tester);
        final small = scale();
        expect(small, lessThan(initial));
        await tester.tap(find.byIcon(Icons.zoom_in));
        await settle(tester);
        expect(scale(), closeTo(initial, 0.001));

        final target = onScreen(tester, 'fin').center;
        final one = await tester.startGesture(target - const Offset(20, 0));
        final two =
            await tester.startGesture(target + const Offset(20, 0), pointer: 9);
        for (var i = 0; i < 6; i++) {
          await one.moveBy(const Offset(-10, 0));
          await two.moveBy(const Offset(10, 0));
          await tester.pump(const Duration(milliseconds: 16));
        }
        await one.up();
        await two.up();
        await settle(tester);
        expect(scale(), greaterThan(initial));
        expect(canvas(tester).connections, isEmpty);
        await tester.tap(find.byIcon(Icons.center_focus_strong));
        await settle(tester);
        await expectConnects(tester, onScreen(tester, 'fin').center);
      });

      testWidgets('se puede tocar un nodo que está debajo del aviso',
          (tester) async {
        await openPhone(tester);
        await startConnecting(tester);
        final under = tester.getCenter(notice);
        await tester.tap(find.byIcon(Icons.close));
        await settle(tester);
        canvas(tester).onPanUpdate(DragUpdateDetails(
            globalPosition: under,
            delta: under - onScreen(tester, 'fin').center));
        await settle(tester);
        // El inicio quedó fuera de la vista, pero sigue seleccionado.
        await tester.tap(find.byIcon(Icons.link));
        await settle(tester);
        expect(tester.getCenter(notice), under);
        await expectConnects(tester, under);
      });
    });

    testWidgets('ordenar el diagrama se puede deshacer', (tester) async {
      await open(tester, diagram());
      List<Object?> state() => [
            for (final node in canvas(tester).nodes) ...[
              node.id,
              node.text,
              node.position,
              node.size
            ],
            ...settings(shown(tester)),
          ];
      final before = state();
      final button = find.byIcon(Icons.account_tree_outlined);
      await tester.tap(button);
      await settle(tester);
      final [a, b] = canvas(tester).nodes;
      expect(
          a.position.dx + a.size.width / 2, b.position.dx + b.size.width / 2);
      expect(shown(tester).label, 'Sí');
      expect(connectionCrossings(shown(tester), [a, b]), 0);

      // Volver a ordenar no cambia nada: basta con deshacer una vez.
      final after = state();
      await tester.tap(button);
      await settle(tester);
      expect(state(), after);
      await tester.tap(find.byIcon(Icons.undo));
      await settle(tester);
      expect(state(), before);
    });

    testWidgets('al salir avisa si se movió una flecha', (tester) async {
      await open(tester, diagram());
      await dragArrow(tester, middle(shown(tester)), const Offset(0, 50));
      await tester.tap(find.byIcon(Icons.arrow_back));
      await settle(tester);
      expect(find.byType(AlertDialog), findsOneWidget);
    });
  });
}
