import 'dart:convert';

import 'package:flutter/material.dart';

import '../models/diagram_node.dart';
import '../models/diagram_text.dart';
import '../models/flow_keywords.dart';
import '../themes/app_themes.dart';
import '../widgets/flow_diagram_canvas_final.dart';

/// Escribe un diagrama como SVG: las mismas figuras y flechas que el lienzo,
/// con los colores del tema claro, sin fondo ni cuadrícula.
class DiagramSvgWriter {
  DiagramSvgWriter._();

  static const double _margin = 24;
  static const double _nodeStroke = 2;
  static const double _lineStroke = 1.5;
  static const double _lineOpacity = 0.85;

  /// Documento SVG de un diagrama con al menos un nodo.
  static String write({
    required List<DiagramNode> nodes,
    required List<Connection> connections,
    required String title,
    required FlowLanguage language,
  }) {
    final textColor = AppThemes.lightTheme.colorScheme.onSurface;
    final shapes = [
      for (final node in nodes)
        (
          node: node,
          text: _SvgText(
            DiagramText.ofNode(node, language),
            TextStyle(fontSize: 14, color: textColor),
            maxWidth: node.size.width - 10,
          ),
        ),
    ];
    final arrows = [
      for (final connection in connections)
        (
          connection: connection,
          path: paintedConnectionPath(connection),
          label: _SvgText(
            DiagramText.ofLabel(connection.label, language),
            const TextStyle(fontSize: 12, color: Colors.black),
          ),
        ),
    ];

    // Todo se escribe respecto a la esquina de lo dibujado, para que ninguna
    // flecha, etiqueta o texto largo quede cortado.
    var bounds = nodes.first.position & nodes.first.size;
    final body = <void Function(StringBuffer, Offset)>[];

    for (final (:connection, :path, :label) in arrows) {
      final head = connectionArrowHead(path);
      for (final point in [...path, ...head]) {
        bounds = bounds.expandToInclude(point & Size.zero);
      }
      final labelPosition = paintedLabelPosition(connection, label.size);
      if (connection.label.isNotEmpty) {
        bounds = bounds.expandToInclude(labelPosition & label.size);
      }
      body.add((out, origin) {
        final color = _paint('stroke', Colors.black.withOpacity(_lineOpacity));
        final fill = _paint('fill', Colors.black.withOpacity(_lineOpacity));
        out
          ..writeln('<polyline points="${_points(path, origin)}" fill="none" '
              '$color stroke-width="$_lineStroke"/>')
          ..writeln('<polygon points="${_points(head, origin)}" $fill/>');
        label.write(out, labelPosition - origin);
      });
    }

    for (final (:node, :text) in shapes) {
      final textPosition =
          node.position + node.size.center(-text.size.center(Offset.zero));
      bounds = bounds
          .expandToInclude(node.getPath().getBounds().shift(node.position))
          .expandToInclude(textPosition & text.size);
      body.add((out, origin) {
        final shape = _SvgPath();
        node.traceShape(shape);
        final color = paintedNodeColor(node, isDarkMode: false);
        final position = node.position - origin;
        final dashes = node.usesDashedStroke ? ' stroke-dasharray="5 5"' : '';
        out
          ..writeln('<g transform="translate(${_number(position.dx)} '
              '${_number(position.dy)})">')
          ..writeln(
              '<path d="$shape" ${_paint('fill', color.withOpacity(0.1))} '
              '${_paint('stroke', color)} stroke-width="$_nodeStroke"$dashes/>');
        text.write(out, textPosition - node.position);
        out.writeln('</g>');
      });
    }

    bounds = bounds.inflate(_margin);
    final width = _number(bounds.width);
    final height = _number(bounds.height);
    final out = StringBuffer()
      ..writeln('<?xml version="1.0" encoding="UTF-8"?>')
      ..writeln('<svg xmlns="http://www.w3.org/2000/svg" width="$width" '
          'height="$height" viewBox="0 0 $width $height">')
      ..writeln('<title>${_escape(title)}</title>');
    for (final write in body) {
      write(out, bounds.topLeft);
    }
    out.writeln('</svg>');
    return out.toString();
  }

  static String _points(List<Offset> points, Offset origin) => [
        for (final point in points)
          '${_number(point.dx - origin.dx)},${_number(point.dy - origin.dy)}'
      ].join(' ');
}

/// Caracteres que XML no admite ni escapados.
final RegExp _invalidInXml =
    RegExp('[\u0000-\u0008\u000B\u000C\u000E-\u001F\uFFFE\uFFFF]');

String _escape(String text) => const HtmlEscape(HtmlEscapeMode.element)
    .convert(text.replaceAll(_invalidInXml, ''));

/// [value] con dos decimales como máximo: "12", "0.5".
String _number(double value) {
  final text = value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  return text == '-0' ? '0' : text;
}

/// Atributos de [color] para "fill" o "stroke", con su opacidad aparte: no
/// todos los programas entienden los colores con transparencia.
String _paint(String attribute, Color color) {
  final rgb = (color.value & 0xFFFFFF).toRadixString(16).padLeft(6, '0');
  final opacity = color.opacity == 1
      ? ''
      : ' $attribute-opacity="${_number(color.opacity)}"';
  return '$attribute="#$rgb"$opacity';
}

/// Texto partido en los mismos renglones que en el lienzo. En SVG el texto no
/// se parte solo, así que cada renglón va en su lugar.
class _SvgText {
  _SvgText(this._text, this._style, {double maxWidth = double.infinity}) {
    final painter = TextPainter(
      text: TextSpan(text: _text, style: _style),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: maxWidth);
    size = painter.size;

    var start = 0;
    for (final line in painter.computeLineMetrics()) {
      if (start >= _text.length) break;
      final end = painter.getLineBoundary(TextPosition(offset: start)).end;
      final content = _text.substring(start, end).trim();
      if (content.isNotEmpty) {
        _lines.add((
          text: content,
          middle: Offset(line.left + line.width / 2, line.baseline),
        ));
      }
      start = end < _text.length && _text[end] == '\n' ? end + 1 : end;
    }
    painter.dispose();
  }

  final String _text;
  final TextStyle _style;
  final List<({String text, Offset middle})> _lines = [];
  late final Size size;

  /// Lo escribe con su esquina superior izquierda en [position].
  void write(StringBuffer out, Offset position) {
    if (_lines.isEmpty) return;
    out.write('<text font-family="Roboto, Arial, Helvetica, sans-serif" '
        'font-size="${_number(_style.fontSize!)}" text-anchor="middle" '
        'xml:space="preserve" ${_paint('fill', _style.color!)}>');
    for (final (:text, :middle) in _lines) {
      final point = position + middle;
      out.write('<tspan x="${_number(point.dx)}" y="${_number(point.dy)}">'
          '${_escape(text)}</tspan>');
    }
    out.writeln('</text>');
  }
}

/// [Path] que, en lugar de dibujar, anota los trazos con la sintaxis de SVG.
///
/// Solo entiende los que usa [DiagramNode.traceShape]; cualquier otro falla en
/// vez de dejar la figura incompleta.
class _SvgPath implements Path {
  final List<String> _commands = [];

  void _add(String command, List<double> values) =>
      _commands.add('$command${values.map(_number).join(' ')}');

  @override
  void moveTo(double x, double y) => _add('M', [x, y]);

  @override
  void lineTo(double x, double y) => _add('L', [x, y]);

  @override
  void quadraticBezierTo(double x1, double y1, double x2, double y2) =>
      _add('Q', [x1, y1, x2, y2]);

  @override
  void arcToPoint(
    Offset arcEnd, {
    Radius radius = Radius.zero,
    double rotation = 0.0,
    bool largeArc = false,
    bool clockwise = true,
  }) =>
      _add('A', [
        radius.x,
        radius.y,
        rotation,
        largeArc ? 1 : 0,
        clockwise ? 1 : 0,
        arcEnd.dx,
        arcEnd.dy,
      ]);

  @override
  void close() => _add('Z', []);

  @override
  void addRect(Rect rect) {
    moveTo(rect.left, rect.top);
    lineTo(rect.right, rect.top);
    lineTo(rect.right, rect.bottom);
    lineTo(rect.left, rect.bottom);
    close();
  }

  @override
  void addOval(Rect oval) {
    final radius = Radius.elliptical(oval.width / 2, oval.height / 2);
    moveTo(oval.right, oval.center.dy);
    arcToPoint(oval.centerLeft, radius: radius);
    arcToPoint(oval.centerRight, radius: radius);
    close();
  }

  @override
  void addRRect(RRect rrect) {
    // Con los radios reducidos, como al dibujar, si no caben en el rectángulo.
    final r = rrect.scaleRadii();
    moveTo(r.left + r.tlRadiusX, r.top);
    lineTo(r.right - r.trRadiusX, r.top);
    arcToPoint(Offset(r.right, r.top + r.trRadiusY), radius: r.trRadius);
    lineTo(r.right, r.bottom - r.brRadiusY);
    arcToPoint(Offset(r.right - r.brRadiusX, r.bottom), radius: r.brRadius);
    lineTo(r.left + r.blRadiusX, r.bottom);
    arcToPoint(Offset(r.left, r.bottom - r.blRadiusY), radius: r.blRadius);
    lineTo(r.left, r.top + r.tlRadiusY);
    arcToPoint(Offset(r.left + r.tlRadiusX, r.top), radius: r.tlRadius);
    close();
  }

  @override
  String toString() => _commands.join(' ');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
