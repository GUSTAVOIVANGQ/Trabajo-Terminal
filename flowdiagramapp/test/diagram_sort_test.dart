import 'package:flowdiagramapp/models/diagram_node.dart';
import 'package:flowdiagramapp/models/diagram_sort.dart';
import 'package:flowdiagramapp/models/flow_keywords.dart';
import 'package:flowdiagramapp/models/saved_diagram.dart';
import 'package:flowdiagramapp/services/diagram_language_service.dart';
import 'package:flowdiagramapp/services/diagram_sort_service.dart';
import 'package:flowdiagramapp/services/template_definitions.dart';
import 'package:flowdiagramapp/services/template_translator.dart';
import 'package:flowdiagramapp/widgets/diagram_sort_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

SavedDiagram _diagram(String name,
        {int created = 1, int modified = 1, int nodes = 0}) =>
    SavedDiagram(
      name: name,
      createdAt: DateTime(2026, 1, created),
      updatedAt: DateTime(2026, 2, modified),
      nodes: [
        for (var i = 0; i < nodes; i++)
          DiagramNode(
              id: '$i',
              type: NodeType.process,
              position: Offset.zero,
              text: ''),
      ],
      connections: [],
    );

List<String> _names(List<SavedDiagram> diagrams) =>
    [for (final diagram in diagrams) diagram.name];

List<String> _sorted(List<SavedDiagram> diagrams, DiagramSortField field,
        {required bool ascending}) =>
    _names(DiagramSort(field, ascending: ascending).apply(diagrams));

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('por nombre no importan mayúsculas ni acentos, y 2 va antes que 10', () {
    final diagrams = [
      for (final name in ['Tarea 10', 'área', 'tarea 2', 'Banco', 'Tarea 02b'])
        _diagram(name),
    ];
    const ascending = ['área', 'Banco', 'tarea 2', 'Tarea 02b', 'Tarea 10'];
    expect(
        _sorted(diagrams, DiagramSortField.name, ascending: true), ascending);
    expect(_sorted(diagrams, DiagramSortField.name, ascending: false),
        ascending.reversed);
  });

  test('ordena por cada fecha y por cantidad de nodos', () {
    final diagrams = [
      _diagram('a', created: 1, modified: 9, nodes: 5),
      _diagram('b', created: 3, modified: 7, nodes: 1),
      _diagram('c', created: 2, modified: 8, nodes: 12),
    ];
    const expected = {
      DiagramSortField.modified: ['b', 'c', 'a'],
      DiagramSortField.created: ['a', 'c', 'b'],
      DiagramSortField.size: ['b', 'a', 'c'],
    };
    for (final MapEntry(key: field, value: names) in expected.entries) {
      expect(_sorted(diagrams, field, ascending: true), names);
      expect(_sorted(diagrams, field, ascending: false), names.reversed);
    }
    expect(_names(diagrams), ['a', 'b', 'c'], reason: 'no cambia la original');
  });

  test('los empates quedan por nombre en ambos sentidos', () {
    final diagrams = [_diagram('c'), _diagram('a'), _diagram('b')];
    for (final ascending in [true, false]) {
      expect(_sorted(diagrams, DiagramSortField.size, ascending: ascending),
          ['a', 'b', 'c']);
    }
  });

  test('las plantillas conservan su orden de siempre en cada idioma', () async {
    final templates = await TemplateDefinitions.getAllTemplates();
    for (final language in FlowLanguage.values) {
      final translated = [
        for (final template in templates)
          TemplateTranslator.translate(template, language),
      ];
      expect(_names(DiagramList.templates.defaultSort.apply(translated)),
          _names(translated));
    }
  });

  test('cada lista recuerda su orden', () async {
    final service = DiagramSortService();
    for (final list in DiagramList.values) {
      expect(await service.load(list), list.defaultSort);
    }
    const chosen = DiagramSort(DiagramSortField.size, ascending: true);
    await service.save(DiagramList.own, chosen);
    expect(await service.load(DiagramList.own), chosen);
    expect(await service.load(DiagramList.templates),
        DiagramList.templates.defaultSort);
  });

  test('un orden guardado que la lista no ofrece se ignora', () async {
    for (final saved in ['created', 'desconocido']) {
      SharedPreferences.setMockInitialValues({'diagram_sort_templates': saved});
      expect(await DiagramSortService().load(DiagramList.templates),
          DiagramList.templates.defaultSort);
    }
  });

  testWidgets('el menú cambia el dato y la flecha invierte el sentido',
      (tester) async {
    var sort = DiagramList.own.defaultSort;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) => DiagramSortSelector(
            sort: sort,
            fields: DiagramList.own.fields,
            onChanged: (value) => setState(() => sort = value),
          ),
        ),
      ),
    ));
    expect(find.byIcon(Icons.arrow_downward), findsOneWidget);

    Future<void> choose(String label) async {
      await tester.tap(find.byIcon(Icons.sort));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
    }

    await choose('Nombre');
    expect(sort, const DiagramSort(DiagramSortField.name, ascending: true));

    await tester.tap(find.byIcon(Icons.arrow_upward));
    await tester.pumpAndSettle();
    expect(sort, const DiagramSort(DiagramSortField.name, ascending: false));

    // Elegir el mismo dato no cambia el sentido.
    await choose('Nombre');
    expect(sort, const DiagramSort(DiagramSortField.name, ascending: false));

    await choose('Tamaño');
    expect(sort, const DiagramSort(DiagramSortField.size, ascending: false));
  });

  testWidgets('cabe junto al título en un teléfono angosto', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(() => DiagramLanguageService().setLanguage(FlowLanguage.es));
    for (final language in FlowLanguage.values) {
      await DiagramLanguageService().setLanguage(language);
      for (final field in DiagramSortField.values) {
        await tester.pumpWidget(MaterialApp(
          home: Scaffold(
            body: Row(children: [
              const Expanded(child: Text('Mis Diagramas', maxLines: 1)),
              DiagramSortSelector(
                key: ValueKey((language, field)),
                sort: DiagramSort.by(field),
                fields: DiagramList.own.fields,
                onChanged: (_) {},
              ),
            ]),
          ),
        ));
        expect(tester.takeException(), isNull);
      }
    }
  });
}
