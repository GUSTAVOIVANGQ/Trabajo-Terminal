import 'dart:convert';

import 'package:flowdiagramapp/compiler/compiler_pipeline.dart';
import 'package:flowdiagramapp/compiler/source_text.dart';
import 'package:flowdiagramapp/l10n/app_text.dart';
import 'package:flowdiagramapp/models/diagram_node.dart';
import 'package:flowdiagramapp/models/node_dialog_result.dart';
import 'package:flowdiagramapp/models/saved_diagram.dart';
import 'package:flowdiagramapp/services/diagram_export_service.dart';
import 'package:flowdiagramapp/widgets/decision_node_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Las decisiones se escriben solo con la condición, igual en todos los
/// idiomas; los diagramas anteriores la tenían entre signos de interrogación.
void main() {
  /// Abre el diálogo con [text], escribe [typed] en el campo que muestra cada
  /// clave, guarda y devuelve el texto del nodo.
  Future<String> edit(
    WidgetTester tester,
    String text, {
    String? mode,
    Map<String, String> typed = const {},
  }) async {
    dynamic result;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async => result = await showDialog<dynamic>(
            context: context,
            builder: (_) => DecisionNodeDialog(
              node: DiagramNode(
                  id: '1',
                  type: NodeType.decision,
                  position: Offset.zero,
                  text: text),
            ),
          ),
          child: const Text('abrir'),
        ),
      ),
    ));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    if (mode != null) {
      await tester.tap(find.text(tr(mode)).first);
      await tester.pumpAndSettle();
    }
    for (final MapEntry(key: shown, value: next) in typed.entries) {
      await tester.enterText(find.widgetWithText(TextField, shown), next);
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text(tr('Guardar')));
    await tester.pumpAndSettle();
    return result is NodeDialogResult ? result.text : result as String;
  }

  group('El diálogo guarda solo la condición', () {
    for (final MapEntry(key: before, value: after) in {
      '¿edad > 18?': 'edad > 18',
      'edad > 18': 'edad > 18',
      '¿a > 0 && a < 100?': 'a > 0 && a < 100',
      '¿!encontrado?': '!encontrado',
      '¿encontrado?': 'encontrado',
      "letra == '?'": "letra == '?'",
    }.entries) {
      testWidgets(before, (tester) async {
        expect(await edit(tester, before), after);
      });
    }

    testWidgets('texto libre con signos', (tester) async {
      expect(
        await edit(tester, '',
            mode: 'Texto libre',
            typed: {tr('Ej: numero % 2 == 0\n    saldo > deuda'): '¿n > 2?'}),
        'n > 2',
      );
    });
  });

  test('un diagrama anterior se abre sin los signos', () {
    final diagram = SavedDiagram.fromMap({
      'id': 1,
      'name': 'anterior',
      'description': '',
      'created_at': '2026-01-01T00:00:00.000',
      'updated_at': '2026-01-01T00:00:00.000',
      'is_template': 0,
      'nodes_data': jsonEncode([
        {'id': 'q', 'type': 'decision', 'x': 0.0, 'y': 0.0, 'text': '¿x > 1?'},
        {
          'id': 'd',
          'type': 'data',
          'x': 0.0,
          'y': 99.0,
          'text': 'printf("¿Cuántos?")'
        },
      ]),
      'connections_data': '[]',
    });
    expect(diagram.nodes.map((node) => node.text),
        ['x > 1', 'printf("¿Cuántos?")']);
  });

  test('un proyecto exportado antes se importa sin los signos', () {
    final project = DiagramExportService.importProjectFromJSON(jsonEncode({
      'flowcode_version': '1.0',
      'nodes': [
        {'id': 'q', 'type': 'decision', 'x': 0, 'y': 0, 'text': '¿x > 1?'},
      ],
      'connections': [],
    }));
    expect(project.nodes.single.text, 'x > 1');
  });

  test('conditionText respeta lo que va entre comillas', () {
    expect(conditionText(' ¿a > 1? && ¿b > 2? '), 'a > 1 && b > 2');
    expect(conditionText('¿letra == \'?\'?'), "letra == '?'");
    expect(conditionText('¿?'), '');
  });

  test('el código C es el mismo con signos y sin ellos', () {
    String code(String condition) {
      DiagramNode node(String id, NodeType type, String text) =>
          DiagramNode(id: id, type: type, position: Offset.zero, text: text);
      final nodes = [
        node('i', NodeType.terminal, 'Inicio'),
        node('v', NodeType.process, "char letra = 'a'"),
        node('q', NodeType.decision, condition),
        node('s', NodeType.data, 'printf("si")'),
        node('f', NodeType.terminal, 'Fin'),
      ];
      final [start, letter, question, yes, end] = nodes;
      final result = nodes.compile([
        Connection(source: start, target: letter),
        Connection(source: letter, target: question),
        Connection(source: question, target: yes, label: 'Sí'),
        Connection(source: question, target: end, label: 'No'),
        Connection(source: yes, target: end),
      ]);
      expect(result.success, isTrue, reason: '${result.errors.all}');
      return result.generatedCode!
          .split('\n')
          .where((line) => !line.startsWith('//') && !line.contains('Fecha'))
          .join('\n');
    }

    expect(code("letra == '?'"), contains("if (letra == '?')"));
    expect(code("¿letra == '?'?"), code("letra == '?'"));
  });
}
