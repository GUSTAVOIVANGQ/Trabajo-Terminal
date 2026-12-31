import 'package:flowdiagramapp/models/diagram_node.dart';
import 'package:flowdiagramapp/models/flow_keywords.dart';
import 'package:flowdiagramapp/services/diagram_svg_writer.dart';
import 'package:flowdiagramapp/services/template_definitions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xml/xml.dart';

DiagramNode _node(String id, NodeType type, Offset position,
        [String text = '', Map<String, dynamic>? metadata]) =>
    DiagramNode(
        id: id, type: type, position: position, text: text, metadata: metadata);

XmlElement _svg(List<DiagramNode> nodes,
        {List<Connection> connections = const [],
        String title = 'Prueba',
        FlowLanguage language = FlowLanguage.es}) =>
    XmlDocument.parse(DiagramSvgWriter.write(
      nodes: nodes,
      connections: connections,
      title: title,
      language: language,
    )).rootElement;

/// Renglones de texto, en el orden en que se dibujan.
List<String> _lines(XmlElement svg) =>
    [for (final line in svg.findAllElements('tspan')) line.innerText];

double _number(XmlElement element, String attribute) =>
    double.parse(element.getAttribute(attribute)!);

List<Offset> _points(XmlElement element) => [
      for (final point in element.getAttribute('points')!.split(' '))
        Offset(double.parse(point.split(',')[0]),
            double.parse(point.split(',')[1])),
    ];

void main() {
  test('dibuja todos los tipos de nodo', () {
    for (final type in NodeType.values) {
      final path = _svg([_node('a', type, Offset.zero, 'x')])
          .findAllElements('path')
          .single;
      expect(path.getAttribute('d'), startsWith('M'), reason: type.name);
      expect(path.getAttribute('d'), isNot(contains('NaN')), reason: type.name);
      expect(path.getAttribute('stroke-dasharray'),
          type == NodeType.comment ? '5 5' : null,
          reason: type.name);
    }
  });

  test('no tiene fondo', () {
    final svg = _svg([_node('a', NodeType.process, Offset.zero, 'x = 1')]);
    expect(svg.findAllElements('rect'), isEmpty);
    expect(
        svg.findAllElements('path').single.getAttribute('fill-opacity'), '0.1');
  });

  test('conserva los caracteres especiales de C y del título', () {
    const text = 'a < b && c > "d"';
    final svg = _svg([
      _node('a', NodeType.process, Offset.zero, text, {'customWidth': 400.0})
    ], title: 'Mayor & <menor>');
    expect(_lines(svg), [text]);
    expect(svg.getElement('title')!.innerText, 'Mayor & <menor>');
  });

  test('quita los caracteres que XML no admite', () {
    final svg =
        _svg([_node('a', NodeType.process, Offset.zero, 'a\u0000\u001Bb')]);
    expect(_lines(svg), ['ab']);
  });

  test('parte el texto en renglones sin perder palabras', () {
    const text = 'Mostrar el resultado total de la suma\n\nfin';
    final svg = _svg([_node('a', NodeType.process, Offset.zero, text)]);
    final lines = _lines(svg);
    expect(lines.length, greaterThan(2));
    expect(lines.last, 'fin');
    expect(
        lines.join().replaceAll(' ', ''), text.replaceAll(RegExp(r'\s'), ''));
    final heights = [
      for (final line in svg.findAllElements('tspan')) _number(line, 'y')
    ];
    expect(heights, [...heights]..sort());
    expect(heights.toSet().length, heights.length);
  });

  test('usa el idioma elegido en nodos y etiquetas', () {
    final a = _node('a', NodeType.data, Offset.zero, 'Leer x');
    final b = _node('b', NodeType.terminal, const Offset(0, 200), 'Fin');
    final connections = [Connection(source: a, target: b, label: 'Sí')];
    expect(_lines(_svg([a, b], connections: connections)),
        ['Sí', 'Leer x', 'Fin']);
    expect(
        _lines(
            _svg([a, b], connections: connections, language: FlowLanguage.en)),
        ['Yes', 'Read x', 'End']);
  });

  test('respeta el color elegido para un nodo', () {
    final svg = _svg([
      _node('a', NodeType.process, Offset.zero, '', {'customColor': 0xFF0A0B0C})
    ]);
    expect(
        svg.findAllElements('path').single.getAttribute('stroke'), '#0a0b0c');
  });

  test('incluye las flechas que rodean por fuera y las cuadradas', () {
    final a = _node('a', NodeType.process, const Offset(-300, -50), 'a');
    final b = _node('b', NodeType.process, const Offset(-300, 300), 'b');
    for (final connection in [
      Connection(source: b, target: a, isLoopBack: true, label: 'Falso'),
      Connection(
          source: b,
          target: a,
          sourceAnchor: ConnectionAnchor.right,
          targetAnchor: ConnectionAnchor.right,
          midPointOffset: 900),
    ]) {
      final svg = _svg([a, b], connections: [connection]);
      final area =
          Offset.zero & Size(_number(svg, 'width'), _number(svg, 'height'));
      final points = [
        ..._points(svg.findAllElements('polyline').single),
        ..._points(svg.findAllElements('polygon').single),
        for (final line in svg.findAllElements('tspan'))
          Offset(_number(line, 'x'), _number(line, 'y')),
      ];
      expect(points.length, greaterThan(6));
      expect(points.where((point) => !area.contains(point)), isEmpty);
    }
  });

  test('exporta todas las plantillas', () async {
    for (final template in await TemplateDefinitions.getAllTemplates()) {
      final svg = _svg(template.nodes, connections: template.connections);
      expect(svg.findAllElements('path').length, template.nodes.length);
      expect(
          svg.findAllElements('polyline').length, template.connections.length);
    }
  });
}
