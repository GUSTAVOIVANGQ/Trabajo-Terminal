import 'package:flowdiagramapp/l10n/app_text.dart';
import 'package:flowdiagramapp/models/diagram_node.dart';
import 'package:flowdiagramapp/models/node_dialog_result.dart';
import 'package:flowdiagramapp/widgets/data_node_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  /// Abre el diálogo con [text], escribe [typed] en el campo que muestra cada
  /// clave, guarda y devuelve el texto del nodo.
  Future<String> edit(
    WidgetTester tester,
    String text, {
    Map<String, String> typed = const {},
    Map<String, dynamic>? metadata,
  }) async {
    dynamic result;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async => result = await showDialog<dynamic>(
            context: context,
            builder: (_) => DataNodeDialog(
              node: DiagramNode(
                  id: '1',
                  type: NodeType.data,
                  position: Offset.zero,
                  text: text,
                  metadata: metadata ?? {}),
            ),
          ),
          child: const Text('abrir'),
        ),
      ),
    ));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    for (final MapEntry(key: shown, value: next) in typed.entries) {
      await tester.enterText(find.widgetWithText(TextField, shown), next);
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text(tr('Guardar')));
    await tester.pumpAndSettle();
    return (result as NodeDialogResult).text;
  }

  for (final text in [
    'scanf("%d", &edad)',
    'scanf("%d", &edad);',
    'scanf("%d %f", &edad, &peso);',
    'scanf("%s", nombre)',
    'scanf("%d", &notas[i])',
    r'printf("Hola\n");',
    r'printf("Total: %d, promedio: %.2f\n", total, promedio);',
    r'printf("Dijo \"hola\", y se fue\n")',
    r'printf("Edad: "); scanf("%d", &edad);',
    'printf(mensaje)',
  ]) {
    testWidgets('guardar sin cambios respeta $text', (tester) async {
      expect(await edit(tester, text), text);
    });
  }

  testWidgets('scanf muestra sus variables y se pueden cambiar',
      (tester) async {
    expect(
        await edit(tester, 'scanf("%d %d", &a, &b);', typed: {'a, b': 'a, c'}),
        'Leer a, c');
  });

  testWidgets('scanf conserva el tipo de dato al cambiar la variable',
      (tester) async {
    final metadata = <String, dynamic>{};
    expect(
        await edit(tester, 'scanf("%f", &peso);',
            typed: {'peso': 'altura'}, metadata: metadata),
        'Leer altura');
    expect(metadata['inputType'], 'float');
  });

  testWidgets('printf muestra su mensaje sin el salto de línea final',
      (tester) async {
    expect(
        await edit(tester, r'printf("Avance: 50%%\n");',
            typed: {'Avance: 50%': 'Avance: 60%'}),
        'Mostrar "Avance: 60%"');
  });

  testWidgets('printf conserva los formatos al cambiar las variables',
      (tester) async {
    expect(
        await edit(tester, r'printf("Total: %.2f\n", suma);',
            typed: {'suma': 'promedio'}),
        'Mostrar "Total: %.2f", promedio');
  });

  testWidgets('un nodo sin verbo se abre como lo que hace en el código',
      (tester) async {
    expect(await edit(tester, 'total'), 'Mostrar total');
    expect(await edit(tester, 'total', metadata: {'isOutput': false}),
        'Leer total');
  });
}
