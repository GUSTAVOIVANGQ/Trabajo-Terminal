import 'package:flowdiagramapp/compiler/compiler_pipeline.dart';
import 'package:flowdiagramapp/models/diagram_node.dart';
import 'package:flowdiagramapp/widgets/compiler_results_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Compila un diagrama en línea recta con los nodos de [middle].
CompilationResult _compile(List<(NodeType, String)> middle) {
  final nodes = [
    for (final (i, (type, text)) in [
      (NodeType.terminal, 'Inicio'),
      ...middle,
      (NodeType.terminal, 'Fin'),
    ].indexed)
      DiagramNode(
          id: '179841649621$i', type: type, position: Offset.zero, text: text),
  ];
  return nodes.compile([
    for (var i = 1; i < nodes.length; i++)
      Connection(source: nodes[i - 1], target: nodes[i]),
  ]);
}

Future<void> _open(WidgetTester tester, CompilationResult result) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 2.6;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(body: CompilerResultsDialog(result: result)),
  ));
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  final wrongIndexes = [
    (NodeType.process, 'int m[2][2]'),
    (NodeType.data, 'Leer m[0]'),
  ];

  testWidgets('los errores se ven al abrir los resultados, sin desplazarse',
      (tester) async {
    await _open(tester, _compile(wrongIndexes));

    final message = find.textContaining('usa m[fila][columna]');
    expect(message.hitTestable(), findsOneWidget);
  });

  testWidgets('el error dice el texto del nodo y no su identificador',
      (tester) async {
    await _open(tester, _compile(wrongIndexes));

    expect(find.text('En el nodo: Leer m[0]'), findsOneWidget);
    expect(find.textContaining('179841649621'), findsNothing);
  });

  testWidgets('dice la línea cuando el nodo tiene varias', (tester) async {
    await _open(
        tester, _compile([(NodeType.process, 'int a = 1\nint b = 2 @ 3')]));

    expect(find.text('En el nodo: int a = 1; int b = 2 @ 3 (línea 2)'),
        findsWidgets);
  });

  test('los errores del reporte que se copia dicen el texto del nodo', () {
    final report = _compile(wrongIndexes).generateReport();
    final error = report
        .split('\n')
        .singleWhere((line) => line.contains('usa m[fila][columna]'));

    expect(error, contains('en nodo "Leer m[0]"'));
    expect(error, isNot(contains('179841649621')));
  });
}
