import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flowdiagramapp/interactive_tutorials/auto_tutorial_controller.dart';
import 'package:flowdiagramapp/interactive_tutorials/auto_tutorial_script.dart';
import 'package:flowdiagramapp/screens/editor_screen.dart';
import 'package:flowdiagramapp/widgets/flow_diagram_canvas_final.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setupFirebaseCoreMocks();

  setUp(() async {
    SharedPreferences.setMockInitialValues({'has_seen_editor_tutorial': true});
    await Firebase.initializeApp();
  });

  FlowDiagramCanvas canvas(WidgetTester tester) =>
      tester.widget(find.byType(FlowDiagramCanvas));

  late AutoTutorialController tutorial;

  /// El globo, que se redibuja con el controlador del tutorial.
  final balloon = find.byWidgetPredicate((widget) =>
      widget is ListenableBuilder &&
      widget.listenable is AutoTutorialController);

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: EditorScreen(autoTutorial: AutoTutorialScripts.all().first),
    ));
    for (var i = 0; balloon.evaluate().isEmpty; i++) {
      if (i > 20) fail('El tutorial no empezó');
      await tester.pump(const Duration(milliseconds: 100));
    }
    tutorial = tester.widget<ListenableBuilder>(balloon).listenable
        as AutoTutorialController;
  }

  /// Deja correr el tutorial hasta que haya [count] nodos y flechas.
  Future<void> waitFor(WidgetTester tester, int count) async {
    for (var i = 0; i < 1000; i++) {
      final shown = canvas(tester);
      if (shown.nodes.length + shown.connections.length >= count) return;
      await tester.pump(const Duration(milliseconds: 100));
    }
    fail('El tutorial no avanzó');
  }

  /// Deja que terminen las animaciones del globo, sin llegar al avance solo.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 14; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  void expectWhole(WidgetTester tester) {
    final shown = canvas(tester);
    expect([for (final node in shown.nodes) node.id],
        ['tut_start', 'tut_output', 'tut_end']);
    expect([for (final c in shown.connections) '${c.source.id}>${c.target.id}'],
        ['tut_start>tut_output', 'tut_output>tut_end']);
  }

  /// El tutorial va en el paso [step] y el globo lo muestra.
  void expectStep(WidgetTester tester, int step) {
    final state = tutorial.state;
    expect(state.currentStepIndex + 1, step);
    expect(find.text('$step / ${state.totalSteps}'), findsOneWidget);
  }

  Future<void> close(WidgetTester tester) async {
    tutorial.close();
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  }

  testWidgets('pausar el tutorial no repite lo que ya hizo', (tester) async {
    await open(tester);
    for (var count = 1; count <= 5; count++) {
      await waitFor(tester, count);
      tutorial.pause();
      await tester.pump(const Duration(seconds: 3));
      tutorial.resume();
    }
    await tester.pump(const Duration(seconds: 2));

    expectWhole(tester);
    await close(tester);
  });

  testWidgets('pausar antes de que haga algo no lo pierde', (tester) async {
    await open(tester);
    while (tutorial.state.currentStep?.nodeId != 'tut_start') {
      await tester.pump(const Duration(milliseconds: 100));
    }
    tutorial.pause();
    await tester.pump(const Duration(seconds: 3));
    expect(canvas(tester).nodes, isEmpty);
    tutorial.resume();
    await tester.pump(const Duration(seconds: 1));
    expect(canvas(tester).nodes.single.id, 'tut_start');
    await settle(tester);
    await close(tester);
  });

  testWidgets('saltar pasos rápido arma el diagrama completo', (tester) async {
    await open(tester);
    for (var step = 1; step < 14; step++) {
      tutorial.skipToNext();
      await tester.pump(const Duration(milliseconds: 50));
    }
    expectWhole(tester);
    await settle(tester);
    expectStep(tester, 14);
    await close(tester);
  });

  testWidgets('saltar un paso en pausa también lo hace', (tester) async {
    await open(tester);
    while (tutorial.state.currentStep?.nodeId != 'tut_start') {
      tutorial.skipToNext();
    }
    tutorial.pause();
    tutorial.skipToNext();
    expect(tutorial.state.isPaused, isFalse);
    await tester.pump();
    expect(canvas(tester).nodes.single.id, 'tut_start');
    await settle(tester);
    await close(tester);
  });

  testWidgets('tocar el fondo avanza un solo paso', (tester) async {
    await open(tester);
    await settle(tester);
    for (var step = 1; step <= 4; step++) {
      expectStep(tester, step);
      await tester.tapAt(const Offset(20, 870));
      await settle(tester);
    }
    expectStep(tester, 5);
    await close(tester);
  });

  testWidgets('saltar hasta el final cierra el tutorial', (tester) async {
    await open(tester);
    final steps = tutorial.state.totalSteps;
    for (var step = 1; step < steps; step++) {
      tutorial.skipToNext();
    }
    await settle(tester);
    // El globo primero termina de ir al paso 2 y de ahí salta al último.
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expectStep(tester, steps);
    await tester.tapAt(const Offset(20, 870));
    await settle(tester);
    expect(tutorial.state.isActive, isFalse);
    expect(find.text('$steps / $steps'), findsNothing);
    expectWhole(tester);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('el diagrama se ve completo y el globo no lo tapa',
      (tester) async {
    await open(tester);
    while (tutorial.state.currentStep?.id != 'intro_connections') {
      if (tutorial.state.currentStepIndex > 15) fail('No está el paso');
      tutorial.skipToNext();
    }
    await settle(tester);

    final view = canvas(tester);
    final area = tester.getRect(find.byType(FlowDiagramCanvas));
    final tooltip = tester.getRect(balloon);
    expect(view.nodes, hasLength(3));
    for (final node in view.nodes) {
      final shown = area.topLeft + node.position * view.scale + view.panOffset &
          node.size * view.scale;
      expect(area.expandToInclude(shown), area, reason: node.id);
      expect(shown.overlaps(tooltip), isFalse, reason: node.id);
    }
    // Uno debajo de otro, para que las flechas salgan rectas.
    expect({for (final n in view.nodes) (n.position & n.size).center.dx},
        hasLength(1));
    await close(tester);
  });
}
