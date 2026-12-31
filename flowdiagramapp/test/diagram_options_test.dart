import 'package:flowdiagramapp/models/diagram_node.dart';
import 'package:flowdiagramapp/models/flow_keywords.dart';
import 'package:flowdiagramapp/models/saved_diagram.dart';
import 'package:flowdiagramapp/screens/diagram_exporter.dart';
import 'package:flowdiagramapp/services/diagram_language_service.dart';
import 'package:flowdiagramapp/services/template_definitions.dart';
import 'package:flowdiagramapp/widgets/diagram_options_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Muestra un botón que ejecuta [action] y lo toca.
Future<void> _run(
    WidgetTester tester, void Function(BuildContext context) action) async {
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () => action(context),
          child: const Text('abrir'),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('abrir'));
  await tester.pumpAndSettle();
}

void main() {
  late SavedDiagram template;
  late SavedDiagram own;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    template = (await TemplateDefinitions.getAllTemplates()).first;
    own = template.copyWith(isTemplate: false, name: 'Mi diagrama');
  });

  group('nombre de una copia', () {
    test('no repite uno que ya existe', () {
      expect(SavedDiagram.copyName('Suma', ['Suma']), 'Suma (copia)');
      expect(SavedDiagram.copyName('Suma', ['Suma', 'Suma (copia)']),
          'Suma (copia 2)');
    });

    test('copiar una copia sigue la cuenta', () {
      const taken = ['Suma', 'Suma (copia)', 'Suma (copia 2)'];
      for (final name in taken) {
        expect(SavedDiagram.copyName(name, taken), 'Suma (copia 3)');
      }
    });

    test('en inglés', () async {
      addTearDown(() => DiagramLanguageService().setLanguage(FlowLanguage.es));
      await DiagramLanguageService().setLanguage(FlowLanguage.en);
      expect(SavedDiagram.copyName('Sum', ['Sum']), 'Sum (copy)');
      expect(
          SavedDiagram.copyName('Sum (copia)', ['Sum (copy)']), 'Sum (copy 2)');
    });
  });

  testWidgets('un diagrama propio ofrece todas las opciones', (tester) async {
    const options = {
      'Detalles': DiagramAction.details,
      'Editar nombre y descripción': DiagramAction.edit,
      'Crear una copia': DiagramAction.copy,
      'Exportar y compartir': DiagramAction.export,
      'Eliminar diagrama': DiagramAction.delete,
    };
    for (final MapEntry(key: label, value: action) in options.entries) {
      DiagramAction? chosen;
      await _run(tester,
          (context) async => chosen = await showDiagramOptions(context, own));
      expect(find.text('Mi diagrama'), findsOneWidget);
      await tester.ensureVisible(find.text(label));
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(chosen, action);
      expect(find.text('Mi diagrama'), findsNothing, reason: 'se cierra');
    }
  });

  testWidgets('una plantilla no se puede editar ni eliminar', (tester) async {
    DiagramAction? chosen;
    await _run(tester, (context) async {
      chosen = await showDiagramOptions(context, template);
    });
    expect(find.text('Detalles'), findsOneWidget);
    expect(find.text('Exportar y compartir'), findsOneWidget);
    expect(find.text('Editar nombre y descripción'), findsNothing);
    expect(find.text('Eliminar diagrama'), findsNothing);

    await tester.tap(find.text('Copiar a Mis Diagramas'));
    await tester.pumpAndSettle();
    expect(chosen, DiagramAction.copy);
  });

  testWidgets('el menú cabe con el teléfono acostado', (tester) async {
    tester.view.physicalSize = const Size(700, 320);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _run(tester, (context) => showDiagramOptions(context, own));
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Eliminar diagrama'));
    await tester.pumpAndSettle();
    expect(find.text('Eliminar diagrama').hitTestable(), findsOneWidget);
  });

  testWidgets('los detalles muestran fechas solo en diagramas propios',
      (tester) async {
    await _run(tester, (context) => showDiagramDetails(context, own));
    expect(find.text('Conexiones'), findsOneWidget);
    expect(find.text('Creación'), findsOneWidget);

    await tester.tap(find.text('Cerrar'));
    await tester.pumpAndSettle();
    await _run(tester, (context) => showDiagramDetails(context, template));
    expect(find.text('Conexiones'), findsOneWidget);
    expect(find.text('Creación'), findsNothing);
  });

  testWidgets('la lista de formatos los ofrece todos', (tester) async {
    DiagramExportFormat? chosen;
    await _run(tester, (context) async {
      chosen = await showChoiceSheet(
        context,
        title: 'Exportar diagrama',
        values: DiagramExportFormat.values,
        icon: (format) => format.icon,
        label: (format) => format.label,
      );
    });
    for (final format in DiagramExportFormat.values) {
      expect(find.text(format.label), findsOneWidget);
    }
    await tester.tap(find.text('Exportar como SVG'));
    await tester.pumpAndSettle();
    expect(chosen, DiagramExportFormat.svg);
  });

  testWidgets('avisa si no hay nada que exportar', (tester) async {
    await _run(
        tester,
        (context) => DiagramExporter.export(context, DiagramExportFormat.png,
            nodes: [], connections: [], name: 'vacío'));
    expect(find.text('No hay nodos para exportar'), findsOneWidget);
  });

  testWidgets('el código se exporta solo si el diagrama es válido',
      (tester) async {
    String? code;
    await _run(
        tester,
        (context) => code = DiagramExporter.generateCode(
            context, template.nodes, template.connections));
    expect(code, contains('int main'));

    final alone = [
      DiagramNode(
          id: 'a', type: NodeType.process, position: Offset.zero, text: 'x = 1')
    ];
    await _run(tester,
        (context) => code = DiagramExporter.generateCode(context, alone, []));
    expect(code, isNull);
    expect(find.text('Diagrama con errores'), findsOneWidget);
  });
}
