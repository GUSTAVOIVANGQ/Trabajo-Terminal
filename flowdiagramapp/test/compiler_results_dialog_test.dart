import 'package:flowdiagramapp/compiler/compiler_pipeline.dart';
import 'package:flowdiagramapp/models/diagram_node.dart';
import 'package:flowdiagramapp/widgets/compiler_results_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('los errores se ven al abrir los resultados, sin desplazarse',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);

    DiagramNode node(String id, NodeType type, String text) =>
        DiagramNode(id: id, type: type, position: Offset.zero, text: text);
    final nodes = [
      node('a', NodeType.terminal, 'Inicio'),
      node('b', NodeType.process, 'int m[2][2]'),
      node('c', NodeType.data, 'Leer m[0]'),
      node('d', NodeType.terminal, 'Fin'),
    ];
    final result = nodes.compile([
      for (var i = 1; i < nodes.length; i++)
        Connection(source: nodes[i - 1], target: nodes[i]),
    ]);

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: CompilerResultsDialog(result: result)),
    ));
    await tester.pump(const Duration(seconds: 1));

    final message = find.textContaining('usa m[fila][columna]');
    expect(message.hitTestable(), findsOneWidget);
  });
}
