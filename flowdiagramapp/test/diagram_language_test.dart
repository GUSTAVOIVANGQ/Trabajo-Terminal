import 'package:flowdiagramapp/l10n/app_text.dart';
import 'package:flowdiagramapp/compiler/compiler_pipeline.dart';
import 'package:flowdiagramapp/models/diagram_node.dart';
import 'package:flowdiagramapp/models/diagram_text.dart';
import 'package:flowdiagramapp/models/flow_keywords.dart';
import 'package:flowdiagramapp/models/node_dialog_result.dart';
import 'package:flowdiagramapp/screens/settings_screen.dart';
import 'package:flowdiagramapp/services/diagram_language_service.dart';
import 'package:flowdiagramapp/services/template_definitions.dart';
import 'package:flowdiagramapp/widgets/data_node_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final service = DiagramLanguageService();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await service.initialize();
  });

  String shown(NodeType type, String text, FlowLanguage language) =>
      DiagramText.ofNode(
          DiagramNode(id: '1', type: type, position: Offset.zero, text: text),
          language);

  group('DiagramText', () {
    test('inicio y fin', () {
      const pairs = {
        'Inicio': 'Start',
        'Fin': 'End',
        'Inicio Suma(int x, int y)': 'Start Suma(int x, int y)',
        'Fin Suma': 'End Suma',
        'Inicio del programa': 'Start',
        '': '',
        'Otro texto': 'Otro texto',
      };
      pairs.forEach((es, en) =>
          expect(shown(NodeType.terminal, es, FlowLanguage.en), en));
      expect(shown(NodeType.terminal, 'Begin', FlowLanguage.es), 'Inicio');
    });

    test('entrada y salida: solo cambia el verbo', () {
      const pairs = {
        'Leer edad': 'Read edad',
        'Escribir "Leer mostrar", x': 'Print "Leer mostrar", x',
        'Retornar x': 'Return x',
        'salida = 3': 'salida = 3',
        'printf("%d", x)': 'printf("%d", x)',
      };
      pairs.forEach(
          (es, en) => expect(shown(NodeType.data, es, FlowLanguage.en), en));
      expect(shown(NodeType.data, 'Show x', FlowLanguage.es), 'Mostrar x');
    });

    test('las palabras que ya están en el idioma no cambian', () {
      expect(shown(NodeType.data, 'Escribir x', FlowLanguage.es), 'Escribir x');
      expect(shown(NodeType.data, 'return x', FlowLanguage.es), 'return x');
      expect(shown(NodeType.data, 'Show x', FlowLanguage.en), 'Show x');
      expect(shown(NodeType.process, 'leer x', FlowLanguage.en), 'leer x');
    });

    test('etiquetas de las conexiones', () {
      const pairs = {
        'Sí': 'Yes', 'si': 'Yes', 'No': 'No', 'Verdadero': 'True', //
        'Falso': 'False', '': '', 'case 1': 'case 1',
      };
      pairs.forEach(
          (es, en) => expect(DiagramText.ofLabel(es, FlowLanguage.en), en));
      expect(DiagramText.ofLabel('Yes', FlowLanguage.es), 'Sí');
      expect(DiagramText.ofLabel('false', FlowLanguage.es), 'Falso');
    });

    test('las plantillas en inglés generan el mismo programa', () async {
      String program(List<DiagramNode> nodes, List<Connection> connections) {
        final result = nodes.compile(connections);
        expect(result.success, isTrue);
        return result.generatedCode!
            .split('\n')
            .where((line) => !line.trim().startsWith('//'))
            .join('\n');
      }

      for (final template in await TemplateDefinitions.getAllTemplates()) {
        final english = {
          for (final node in template.nodes)
            node.id:
                node.copyWith(text: DiagramText.ofNode(node, FlowLanguage.en)),
        };
        expect(
          program(english.values.toList(), [
            for (final connection in template.connections)
              Connection(
                source: english[connection.source.id]!,
                target: english[connection.target.id]!,
                label: DiagramText.ofLabel(connection.label, FlowLanguage.en),
                isLoopBack: connection.isLoopBack,
              ),
          ]),
          program(template.nodes, template.connections),
          reason: template.name,
        );
      }
    });
  });

  group('DiagramLanguageService', () {
    test('español por defecto, y recuerda el elegido', () async {
      expect(service.language, FlowLanguage.es);
      await service.setLanguage(FlowLanguage.en);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('diagram_language'), 'en');
      await service.initialize();
      expect(service.language, FlowLanguage.en);
    });

    test('un valor guardado desconocido vuelve al español', () async {
      SharedPreferences.setMockInitialValues({'diagram_language': 'xx'});
      await service.initialize();
      expect(service.language, FlowLanguage.es);
    });
  });

  testWidgets('se elige en Ajustes', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SettingsScreen()));
    expect(find.text('Español'), findsOneWidget);
    await tester.tap(find.text('Idioma'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(service.language, FlowLanguage.en);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Español'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('los nodos de datos se escriben en el idioma elegido',
      (tester) async {
    await service.setLanguage(FlowLanguage.en);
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
                  text: 'Mostrar "Total", x'),
            ),
          ),
          child: const Text('abrir'),
        ),
      ),
    ));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(tr('Guardar')));
    await tester.pumpAndSettle();
    expect((result as NodeDialogResult).text, 'Print "Total", x');
  });
}
