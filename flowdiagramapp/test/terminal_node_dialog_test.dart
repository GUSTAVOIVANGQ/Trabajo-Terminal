import 'package:flowdiagramapp/l10n/app_text.dart';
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
    await tester.tap(find.text(tr('Guardar')));
    await tester.pumpAndSettle();
    return (result as NodeDialogResult?)?.text;
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Cambia la primera lista que muestra [current] a la opción [next].
  Future<void> choose(WidgetTester tester, String current, String next) async {
    await tapVisible(tester, find.text(current).first);
    await tester.tap(find.text(next).last);
    await tester.pumpAndSettle();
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
          final name = tester.widget<TextField>(find.byType(TextField).first);
          expect(name.controller!.text, 'Suma');
          expect(find.text('Entero (int)'), findsNWidgets(2));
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

  testWidgets('definir parámetros y tipo de retorno', (tester) async {
    expect(
        await edit(tester, terminal(''), () async {
          await tester.tap(find.text('Ajustes avanzados'));
          await tester.pumpAndSettle();
          await tester.enterText(find.byType(TextField), 'promedio');
          await tester.pumpAndSettle();
          await choose(tester, 'Automático', 'Decimal (float)');
          for (final name in ['datos', 'n', '']) {
            await tapVisible(tester, find.text('Agregar parámetro'));
            await tester.enterText(find.byType(TextField).last, name);
            await tester.pumpAndSettle();
          }
          await choose(tester, 'Entero (int)', 'Arreglo de decimales');
        }),
        // El parámetro que quedó sin nombre se ignora.
        'Inicio float promedio(float datos[], int n)');
  });

  testWidgets('si un parámetro lleva tipo, lo llevan todos', (tester) async {
    expect(
        await edit(tester, terminal('Inicio Suma(x, y)'), () async {
          await choose(tester, 'Entero (int)', 'Decimal (float)');
        }),
        'Inicio Suma(float x, int y)');
  });

  testWidgets('quitar un parámetro', (tester) async {
    expect(
        await edit(tester, terminal('Inicio int Suma(int x, int y)'), () async {
          await tapVisible(tester, find.byTooltip('Quitar parámetro').first);
        }),
        'Inicio int Suma(int y)');
  });

  testWidgets('conserva los tipos que no están en la lista', (tester) async {
    for (final text in [
      'Inicio Swap(int *x, int *y)',
      'Inicio void F(unsigned int n, int m[3][3])',
      'Inicio string Nombre()',
    ]) {
      expect(await edit(tester, terminal(text), () async {}), text);
    }
  });

  testWidgets('el fin de una función solo lleva su nombre', (tester) async {
    expect(
        await edit(tester, terminal('Inicio float Suma(int x)'), () async {
          expect(find.text('Devuelve'), findsOneWidget);
          await tapVisible(tester, find.text('Fin'));
          expect(find.text('Devuelve'), findsNothing);
        }),
        'Fin Suma');
  });

  testWidgets('no deja guardar parámetros repetidos o mal escritos',
      (tester) async {
    for (final name in ['x', '2y', 'float', 'año']) {
      expect(
          await edit(tester, terminal('Inicio Suma(int x, int y)'), () async {
            await tester.enterText(find.byType(TextField).last, name);
          }),
          isNull,
          reason: name);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('nodo de datos que devuelve un valor', (tester) async {
    DiagramNode data(String text) => DiagramNode(
        id: '1', type: NodeType.data, position: Offset.zero, text: text);

    expect(
        await edit(tester, data(''), () async {
          await tester.tap(find.text('Retorno'));
          await tester.pumpAndSettle();
          await tester.enterText(find.byType(TextField), 'a + b');
        }),
        'Retornar a + b');
    // Antes, editar este nodo lo convertía en "Leer return x".
    expect(await edit(tester, data('return x;'), () async {}), 'Retornar x');
  });
}
