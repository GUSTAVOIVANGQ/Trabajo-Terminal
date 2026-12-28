import 'package:flowdiagramapp/models/diagram_node.dart';
import 'package:flowdiagramapp/models/diagram_text.dart';
import 'package:flowdiagramapp/models/flow_keywords.dart';
import 'package:flowdiagramapp/models/saved_diagram.dart';
import 'package:flowdiagramapp/services/diagram_layout.dart';
import 'package:flowdiagramapp/services/template_definitions.dart';
import 'package:flowdiagramapp/services/template_translator.dart';
import 'package:flowdiagramapp/widgets/flow_diagram_canvas_final.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Size _measure(String text, double fontSize, [double width = double.infinity]) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: TextStyle(fontSize: fontSize)),
    textAlign: TextAlign.center,
    textDirection: TextDirection.ltr,
    textWidthBasis: TextWidthBasis.longestLine,
  )..layout(maxWidth: width);
  return painter.size;
}

/// Todo lo que se encima en [diagram], con palabras para entender la falla.
List<String> _overlaps(SavedDiagram diagram, FlowLanguage language) {
  final problems = <String>[];
  String name(DiagramNode node) => '"${node.text}"';
  Rect box(DiagramNode node) => node.position & node.size;
  final nodes = diagram.nodes;

  for (final (i, node) in nodes.indexed) {
    for (final other in nodes.skip(i + 1)) {
      if (box(node).inflate(5).overlaps(box(other))) {
        problems.add('${name(node)} y ${name(other)} están encimados');
      }
    }

    final text =
        _measure(DiagramText.ofNode(node, language), 14, node.size.width - 10);
    final area = Rect.fromCenter(
        center: node.size.center(Offset.zero),
        width: text.width,
        height: text.height);
    final shape = node.getPath();
    if (![area.topLeft, area.topRight, area.bottomLeft, area.bottomRight]
        .every(shape.contains)) {
      problems.add('el texto de ${name(node)} se sale de su figura');
    }
  }

  final labels = <Rect>[];
  for (final connection in diagram.connections) {
    final arrow = '${name(connection.source)} → ${name(connection.target)}';
    final path = connectionPath(connection);
    for (var i = 1; i < path.length; i++) {
      final from = path[i - 1];
      final to = path[i];
      if ((from.dx - to.dx).abs() > 0.1 && (from.dy - to.dy).abs() > 0.1) {
        problems.add('$arrow va en diagonal');
      }
      final segment = Rect.fromPoints(from, to).inflate(1);
      for (final node in nodes) {
        // Un extremo siempre toca el borde de su propio nodo.
        final isOwn = (node == connection.source && i == 1) ||
            (node == connection.target && i == path.length - 1);
        if (!isOwn && segment.overlaps(box(node))) {
          problems.add('$arrow pasa sobre ${name(node)}');
        }
      }
    }
    if (connection.label.isEmpty) continue;
    final size = _measure(DiagramText.ofLabel(connection.label, language), 12);
    final label = connectionLabelPosition(connection, size) & size;
    if (labels.any(label.overlaps)) {
      problems.add('la etiqueta de $arrow tapa otra');
    }
    labels.add(label);
  }
  return problems;
}

void main() {
  for (final language in FlowLanguage.values) {
    test('en las plantillas no se encima nada (${language.name})', () async {
      for (final template in await TemplateDefinitions.getAllTemplates()) {
        final shown = TemplateTranslator.translate(template, language);
        expect(_overlaps(shown, language), isEmpty, reason: template.name);
      }
    });
  }

  SavedDiagram diagram(Map<String, String> texts, String flow) {
    final nodes = {
      for (final entry in texts.entries)
        entry.key: DiagramNode(
          id: entry.key,
          type: switch (entry.key[0]) {
            't' => NodeType.terminal,
            'q' => NodeType.decision,
            'l' => NodeType.preparation,
            _ => NodeType.process,
          },
          position: const Offset(0, 0),
          text: entry.value,
        ),
    };
    final now = DateTime(2026);
    return SavedDiagram(
      name: 'prueba',
      description: '',
      createdAt: now,
      updatedAt: now,
      nodes: nodes.values.toList(),
      connections: [
        for (final arrow in flow.split(' ').where((a) => a.isNotEmpty))
          Connection(
            source: nodes[arrow.split(RegExp('[>:]'))[0]]!,
            target: nodes[arrow.split(RegExp('[>:]'))[1]]!,
            label: arrow.contains(':') ? arrow.split(':').last : '',
          ),
      ],
    );
  }

  test('conserva los nodos, los textos y las flechas', () async {
    final original = diagram({
      't1': 'Inicio', 'l1': 'i = 0; i < 3; i++', 'p1': 'x = x + i', 't2': 'Fin',
      //
    }, 't1>l1 l1>p1:Verdadero p1>l1 l1>t2:Falso');
    final tidy = DiagramLayout.tidy(original);
    expect(tidy.hasSameFlowAs(original), isTrue);
    expect(_overlaps(tidy, FlowLanguage.es), isEmpty);
  });

  test('una decisión que es lo último de un bucle regresa sin cruzar nodos',
      () {
    final tidy = DiagramLayout.tidy(diagram(
        {
          't1': 'Inicio', 'l1': 'i = 0; i < 3; i++', 'l2': 'j = 0; j < 3; j++',
          'q1': 'i > j', 'p1': 'x++', 'p2': 'x--', 't2': 'Fin', //
        },
        't1>l1 l1>l2:Verdadero l2>q1:Verdadero q1>p1:Sí q1>p2:No '
        'p1>l2 p2>l2 l2>l1:Falso l1>t2:Falso'));
    expect(_overlaps(tidy, FlowLanguage.es), isEmpty);
  });

  test('ordena también diagramas a medio hacer', () {
    final flows = {
      'sin flechas': '',
      'un ciclo suelto': 't1>t2 p1>p2 p2>p1',
      'nodos sueltos': 't1>p1 p1>t2',
      'dos caminos al mismo fin': 't1>p1 p1>t2 p2>t2',
      'una sola rama': 't1>q1 q1>p1:Sí',
      'tres salidas': 't1>p1 p1>p2 p1>q1 p1>t2',
      'una rama que regresa a la decisión':
          't1>q1 q1>p1:Sí q1>p2:No q1>t2 p1>q1 p2>q1',
    };
    for (final MapEntry(key: name, value: flow) in flows.entries) {
      final original = diagram({
        't1': 'Inicio', 'q1': 'x > 0', 'p1': 'x++', 'p2': 'x--', 't2': 'Fin', //
      }, flow);
      final tidy = DiagramLayout.tryTidy(original);
      expect(tidy, isNotNull, reason: name);
      expect(tidy!.hasSameFlowAs(original), isTrue, reason: name);
      expect(
          _overlaps(tidy, FlowLanguage.es)
              .where((problem) => problem.contains('encimados')),
          isEmpty,
          reason: name);
    }
  });

  test('un comentario se queda junto a su nodo', () {
    final original = diagram({
      't1': 'Inicio', 'p1': 'x = 1', 'p2': 'x = 2', 't2': 'Fin', //
    }, 't1>p1 p1>p2 p2>t2');
    for (final (i, node) in original.nodes.indexed) {
      node.position = Offset(100, i * 200);
    }
    DiagramNode comment(String text, double y) => DiagramNode(
        id: text, type: NodeType.comment, position: Offset(400, y), text: text);
    original.nodes.addAll([comment('general', 0), comment('del p2', 410)]);

    final tidy = DiagramLayout.tidy(original);
    final [start, _, p2, _, general, ofP2] = tidy.nodes;
    expect(
        general.position.dy + general.size.height, lessThan(start.position.dy));
    expect(ofP2.position.dy, p2.position.dy);
    expect(ofP2.position.dx, greaterThan(p2.position.dx + p2.size.width));
    expect(_overlaps(tidy, FlowLanguage.es), isEmpty);
  });

  test('un nodo repetido no se pierde: queda a la vista', () {
    final original =
        diagram({'t1': 'Inicio', 'p1': 'x = 1', 't2': 'Fin'}, 't1>p1 p1>t2');
    original.nodes.insert(1, original.nodes[1].copyWith());
    final tidy = DiagramLayout.tidy(original);
    expect(tidy.hasSameFlowAs(original), isTrue);
    expect(_overlaps(tidy, FlowLanguage.es), isEmpty);
  });

  test('un nodo agrandado a mano conserva su tamaño', () {
    final original =
        diagram({'t1': 'Inicio', 'p1': 'x = 1', 't2': 'Fin'}, 't1>p1 p1>t2');
    original.nodes[1].metadata
      ..['customWidth'] = 300.0
      ..['customHeight'] = 200.0;
    expect(DiagramLayout.tidy(original).nodes[1].size, const Size(300, 200));
  });

  test('reconoce si una plantilla guardada tiene cambios', () async {
    final template =
        (await TemplateDefinitions.getTemplateByName('05. Par o Impar'))!;
    final stored = SavedDiagram.fromMap(template.toMap());
    expect(stored.hasSameFlowAs(template), isTrue);

    stored.nodes[1].position += const Offset(40, 0);
    expect(stored.hasSameFlowAs(template), isTrue);

    stored.nodes[2].text = 'int otro';
    expect(stored.hasSameFlowAs(template), isFalse);
  });
}
