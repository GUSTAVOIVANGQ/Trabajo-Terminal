import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../models/diagram_node.dart';

/// Calcula el tamaño con el que el texto de un nodo cabe dentro de su figura.
class NodeSizing {
  NodeSizing._();

  static const double _maxWidth = 260;
  static const double _maxHeight = 160;
  static const double _commentWidth = 240;

  /// Tamaño para que quepa cualquiera de los [texts]: el mismo nodo puede
  /// mostrarse en español o en inglés.
  static Size fit(DiagramNode node, List<String> texts) {
    final normal = node.defaultSize;
    if (node.type == NodeType.comment) {
      return Size(_commentWidth, _heightFor(node, texts, _commentWidth)!);
    }

    Size? best;
    Size? tall;
    Size smaller(Size? a, Size b) =>
        a == null || b.width * b.height < a.width * a.height ? b : a;
    for (var width = normal.width; width <= 4 * _maxWidth; width += 10) {
      // Solo un texto que no se puede partir pasa del ancho máximo.
      if (width > _maxWidth && best != null) break;
      final needed = _heightFor(node, texts, width);
      if (needed == null) continue;
      final size = Size(width, math.max(needed, normal.height));
      if (needed <= _maxHeight) {
        best = smaller(best, size);
      } else {
        tall = smaller(tall, size);
      }
    }
    return best ?? tall ?? Size(_maxWidth, normal.height);
  }

  /// Altura necesaria con ese [width], o null si algún texto no cabe.
  static double? _heightFor(
      DiagramNode node, List<String> texts, double width) {
    var height = 0.0;
    for (final text in texts) {
      final needed = _heightForText(node.type, text, width);
      if (needed == null) return null;
      height = math.max(height, needed);
    }
    return (height / 10).ceil() * 10;
  }

  static double? _heightForText(NodeType type, String text, double width) {
    // El lienzo escribe el texto con este margen y tamaño de letra.
    final painter = TextPainter(
      text: TextSpan(text: text, style: const TextStyle(fontSize: 14)),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      textWidthBasis: TextWidthBasis.longestLine,
    )..layout(maxWidth: width - 10);
    final textWidth = painter.width + 8;
    final textHeight = painter.height;
    final splitsWords = type != NodeType.comment && _splitsWords(painter, text);
    painter.dispose();
    if (splitsWords) return null;

    // Lo que los lados inclinados le quitan al ancho del texto.
    final slant = width * 0.15;
    final (double free, double lost) = switch (type) {
      NodeType.terminal => (width - 24 - textWidth, 0),
      NodeType.predefinedProcess => (width - 24 - textWidth, 0),
      NodeType.data => (width - slant - textWidth, slant),
      NodeType.preparation => (width - textWidth, 2 * slant),
      NodeType.decision => (width - textWidth, width),
      _ => (width - textWidth, 0),
    };
    if (free < 0 || (free == 0 && lost > 0)) return null;
    final plain = textHeight + 16;
    return lost == 0 ? plain : math.max(plain, lost * textHeight / free);
  }

  static final RegExp _hyphen = RegExp(r'\w-$');
  static final RegExp _letter = RegExp(r'\w');

  /// Si algún renglón termina a la mitad de una palabra, como "i+" y "+".
  static bool _splitsWords(TextPainter painter, String text) {
    var start = 0;
    while (start < text.length) {
      final end = painter.getLineBoundary(TextPosition(offset: start)).end;
      if (end >= text.length || end <= start) return false;
      final isHyphen = _hyphen.hasMatch(text.substring(0, end)) &&
          _letter.hasMatch(text[end]);
      if (!isHyphen &&
          text[end - 1].trim().isNotEmpty &&
          text[end].trim().isNotEmpty) {
        return true;
      }
      start = text[end] == '\n' ? end + 1 : end;
    }
    return false;
  }
}
