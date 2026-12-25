import 'package:flowdiagramapp/compiler/compiler_pipeline.dart';
import 'package:flowdiagramapp/models/diagram_node.dart';
import 'package:flowdiagramapp/models/flow_keywords.dart';
import 'package:flowdiagramapp/models/saved_diagram.dart';
import 'package:flowdiagramapp/services/template_definitions.dart';
import 'package:flowdiagramapp/services/template_translator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Lo que se escribe igual en los dos idiomas.
const _sameInBoth = {
  // Mensajes
  '%', '=', 'b=', 'Log2:', 'Factorial:', 'Min:', 'Max:', 'Total:',
  '9-10:', '8-9:', '7-8:', '6-7:', '0-6:',
  // Variables, funciones y palabras de C
  'a', 'b', 'c', 'i', 'j', 'k', 'n', 'x', 'y', 'z', 'arr', 'ptr', 'num',
  'fact', 'factorial', 'Factorial', 'Swap', 'temp', 'minIdx', 'celsius',
  'fahrenheit', 'modulo', 'min', 'max', 'total', 'subtotal', 'idxMax',
  'idxMin', 'hist0', 'hist1', 'hist2', 'hist3', 'hist4', 'sqrt', 'log2',
  'int', 'float', 'char', 'for', 'return',
};

final _message = RegExp(r'"([^"]*)"');
final _identifier = RegExp(r'[A-Za-z_]\w*');

String _program(SavedDiagram template) {
  final result = template.nodes.compile(template.connections);
  expect(result.success, isTrue, reason: template.name);
  return result.generatedCode!
      .split('\n')
      .where((line) => !line.trim().startsWith('//'))
      .join('\n');
}

void main() {
  late List<SavedDiagram> templates;

  setUpAll(() async => templates = await TemplateDefinitions.getAllTemplates());

  SavedDiagram english(SavedDiagram template) =>
      TemplateTranslator.translate(template, FlowLanguage.en);

  test('en español no cambian', () {
    for (final template in templates) {
      expect(TemplateTranslator.translate(template, FlowLanguage.es),
          same(template));
    }
  });

  test('en inglés no queda nada en español', () {
    final pending = <String>{};
    for (final template in templates) {
      final translated = english(template);
      if (translated.name == template.name) pending.add(template.name);
      if (translated.description == template.description) {
        pending.add(template.description);
      }
      for (var i = 0; i < template.nodes.length; i++) {
        final before = template.nodes[i].text;
        final after = translated.nodes[i].text;
        if (template.nodes[i].type == NodeType.comment) {
          if (after == before) pending.add(before);
          continue;
        }
        Set<String> parts(String text) => {
              for (final m in _message.allMatches(text)) m.group(1)!,
              for (final m
                  in _identifier.allMatches(text.replaceAll(_message, '')))
                m.group(0)!,
            };
        pending.addAll(
            parts(before).intersection(parts(after)).difference(_sameInBoth));
      }
      for (final connection in translated.connections) {
        expect(connection.label, isIn(['', 'Yes', 'No', 'True', 'False']));
      }
    }
    // 'A' es el valor de una variable, no un texto.
    expect(pending.difference({'A'}), isEmpty);
  });

  test('en inglés hacen lo mismo: solo cambian nombres y mensajes', () {
    for (final template in templates) {
      final before = _program(template);
      final after = _program(english(template));

      // La estructura es idéntica.
      String shape(String code) => code
          .replaceAll(RegExp(r'"(?:\\.|[^"\\])*"'), '""')
          .replaceAll(_identifier, 'id');
      expect(shape(after), shape(before), reason: template.name);

      // Cada nombre tiene un único equivalente, y viceversa.
      List<String> names(String code) => _identifier
          .allMatches(code.replaceAll(RegExp(r'"(?:\\.|[^"\\])*"'), '""'))
          .map((m) => m.group(0)!)
          .toList();
      final pairs = Set.of(Iterable.generate(names(before).length,
          (i) => '${names(before)[i]} ${names(after)[i]}'));
      expect(pairs.map((p) => p.split(' ').first).toSet().length, pairs.length,
          reason: template.name);
      expect(pairs.map((p) => p.split(' ').last).toSet().length, pairs.length,
          reason: template.name);

      // Los formatos de scanf y printf también.
      List<String?> formats(String code) =>
          RegExp(r'%[a-z]').allMatches(code).map((m) => m.group(0)).toList();
      expect(formats(after), formats(before), reason: template.name);
    }
  });

  test('traduce también los datos internos del nodo', () {
    final template =
        english(templates.firstWhere((t) => t.name.startsWith('09.')));
    expect(
        template.nodes
            .map((n) => n.metadata['condition'])
            .whereType<String>()
            .single,
        'counter <= limit');
    expect(template.nodes.map((n) => '${n.metadata['varNames']}'),
        contains('[limit, counter]'));
  });

  test('no modifica la original y conserva los datos de las flechas', () {
    final template = templates.firstWhere((t) => t.name.startsWith('11.'));
    final before = template.nodes.map((n) => n.text).toList();
    final translated = english(template);
    expect(template.nodes.map((n) => n.text), before);
    for (var i = 0; i < template.connections.length; i++) {
      final a = template.connections[i], b = translated.connections[i];
      expect(b.isLoopBack, a.isLoopBack);
      expect(b.sourceAnchor, a.sourceAnchor);
      expect(b.midPointOffset, a.midPointOffset);
      expect(translated.nodes, contains(same(b.source)));
      expect(translated.nodes, contains(same(b.target)));
    }
  });

  test('no junta dos variables si el nombre nuevo ya está en uso', () {
    DiagramNode node(String id, NodeType type, String text) =>
        DiagramNode(id: id, type: type, position: Offset.zero, text: text);
    final now = DateTime(2026);
    final translated = english(SavedDiagram(
      name: 'Mía',
      createdAt: now,
      updatedAt: now,
      isTemplate: true,
      nodes: [node('1', NodeType.process, 'suma = sum + numero')],
      connections: [],
    ));
    expect(translated.name, 'Mía');
    expect(translated.nodes.single.text, 'suma = sum + number');
  });

  test('guardar una plantilla crea un diagrama propio', () {
    final template = templates.first.copyWith(id: 7, isTemplate: true);
    final copy = template.copyFromTemplate();
    expect(copy.isStored, isFalse);
    expect(copy.isTemplate, isFalse);
    expect(copy.userId, isNull);
    expect(copy.toMap()['id'], isNull);
    expect(copy.name, template.name);
    expect(copy.nodes.length, template.nodes.length);
  });
}
