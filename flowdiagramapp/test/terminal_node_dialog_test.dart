import 'package:flowdiagramapp/models/diagram_node.dart';
import 'package:flowdiagramapp/models/flow_keywords.dart';
import 'package:flowdiagramapp/models/node_dialog_result.dart';
import 'package:flowdiagramapp/models/terminal_info.dart';
import 'package:flowdiagramapp/services/diagram_language_service.dart';
import 'package:flowdiagramapp/widgets/node_editor_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  DiagramNode terminal(String text) => DiagramNode(
      id: '1', type: NodeType.terminal, position: Offset.zero, text: text);

  /// Abre el diálogo, ejecuta [actions], guarda y devuelve el texto.
  Future<String?> edit(
    WidgetTester tester,
    DiagramNode node,
    Future<void> Function() actions, {
    TerminalRole newRole = TerminalRole.start,
  }) async {
    dynamic result;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async => result = await showDialog<dynamic>(
            context: context,
            builder: (_) =>
                NodeEditorDialog(node: node, newTerminalRole: newRole),
          ),
          child: const Text('abrir'),
        ),
      ),
    ));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    await actions();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    return (result as NodeDialogResult?)?.text;
  }

  testWidgets('nodo nuevo: basta con guardar, sin escribir', (tester) async {
    final node = terminal('');
    expect(
        await edit(tester, node, () async {
          expect(find.byType(TextField), findsNothing);
        }),
        'Inicio');
    expect(node.metadata[TerminalInfo.roleKey], 'start');
  });

  testWidgets('propone Fin cuando el diagrama ya tiene inicio', (tester) async {
    expect(
        await edit(tester, terminal(''), () async {},
            newRole: TerminalRole.end),
        'Fin');
  });

  testWidgets('cambiar a Fin', (tester) async {
    final node = terminal('Inicio');
    expect(await edit(tester, node, () => tester.tap(find.text('Fin'))), 'Fin');
    expect(node.metadata[TerminalInfo.roleKey], 'end');
  });

  testWidgets('usa el idioma elegido en Ajustes', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await DiagramLanguageService().setLanguage(FlowLanguage.en);
    addTearDown(() => DiagramLanguageService().setLanguage(FlowLanguage.es));
    expect(
        await edit(tester, terminal('Inicio Suma(x)'), () async {
          await tester.tap(find.text('End'));
        }),
        'End Suma');
  });

  testWidgets('elegir una función en ajustes avanzados', (tester) async {
    expect(
        await edit(tester, terminal(''), () async {
          await tester.tap(find.text('Ajustes avanzados'));
          await tester.pumpAndSettle();
          await tester.enterText(find.byType(TextField), 'suma');
        }),
        'Inicio suma()');
  });

  testWidgets('conserva la función de un diagrama guardado', (tester) async {
    expect(
        await edit(tester, terminal('Inicio Suma(x, y)'), () async {
          expect(find.byType(TextField), findsOneWidget);
        }),
        'Inicio Suma(x, y)');
  });

  testWidgets('no deja guardar una función mal escrita', (tester) async {
    for (final text in ['2suma', 'suma(', 'while', 'main']) {
      expect(
          await edit(tester, terminal('Inicio Suma'), () async {
            await tester.enterText(find.byType(TextField), text);
          }),
          isNull,
          reason: text);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
    }
  });
}
