import 'package:flowdiagramapp/models/diagram_node.dart';
import 'package:flowdiagramapp/models/flow_keywords.dart';
import 'package:flowdiagramapp/models/terminal_info.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FlowKeywords', () {
    test('reconoce los verbos de todos los idiomas', () {
      for (final text in ['Leer x', 'ingresar x', 'Read x', 'ENTER x']) {
        expect(FlowKeywords.dataVerb(text), DataVerb.read, reason: text);
        expect(FlowKeywords.withoutDataVerb(text), 'x', reason: text);
      }
      for (final text in ['Mostrar x', 'Escribir "a"', 'Print x', 'Show: x']) {
        expect(FlowKeywords.dataVerb(text), DataVerb.write, reason: text);
      }
      for (final text in ['return x', 'Retornar x', 'return']) {
        expect(FlowKeywords.dataVerb(text), DataVerb.returns, reason: text);
      }
    });

    test('no confunde variables con verbos', () {
      for (final text in [
        'input = 5', 'output, x', 'show[2]', 'print++', 'input', //
        'lectura', 'mostrar_total', '',
      ]) {
        expect(FlowKeywords.dataVerb(text), isNull, reason: text);
      }
    });

    test('etiquetas de las decisiones', () {
      for (final label in ['Sí', 'si', 'SÍ', 'Verdadero', 'Yes', 'true']) {
        expect(FlowKeywords.isYesLabel(label), isTrue, reason: label);
        expect(FlowKeywords.isNoLabel(label), isFalse, reason: label);
      }
      for (final label in ['No', 'Falso', 'false']) {
        expect(FlowKeywords.isNoLabel(label), isTrue, reason: label);
      }
      expect(FlowKeywords.isNoLabel('nota'), isFalse);
    });

    test('cada texto que se escribe también se reconoce', () {
      for (final words in FlowKeywords.vocabularies.values) {
        expect(TerminalInfo.parse(words.startLabel).isMainStart, isTrue);
        expect(TerminalInfo.parse(words.endLabel).isMainEnd, isTrue);
        expect(FlowKeywords.dataVerb('${words.readLabel} x'), DataVerb.read);
        expect(FlowKeywords.dataVerb('${words.writeLabel} x'), DataVerb.write);
      }
    });
  });

  group('TerminalInfo', () {
    test('programa principal', () {
      for (final text in [
        '', 'Inicio', 'start', 'Inicio del programa', 'Start program', //
        'Inicio definir datos', 'Nodo de inicio', 'Inicio Principal',
      ]) {
        expect(TerminalInfo.parse(text).isMainStart, isTrue, reason: text);
      }
      for (final text in ['Fin', 'END', 'Terminar', 'Fin del programa']) {
        expect(TerminalInfo.parse(text).isMainEnd, isTrue, reason: text);
      }
    });

    test('funciones', () {
      final sum = TerminalInfo.parse('Inicio Suma(int x, int y)');
      expect(sum.isStart, isTrue);
      expect(sum.functionName, 'Suma');
      expect(sum.parameters, 'int x, int y');
      expect(TerminalInfo.parse('Fin Suma').functionName, 'Suma');
      expect(TerminalInfo.parse('Start area()').functionName, 'area');
    });

    test('el papel guardado manda sobre el texto', () {
      final node = DiagramNode(
        id: '1',
        type: NodeType.terminal,
        position: Offset.zero,
        text: 'Inicio',
        metadata: {TerminalInfo.roleKey: 'end'},
      );
      expect(TerminalInfo.of(node).isMainEnd, isTrue);
    });
  });
}
