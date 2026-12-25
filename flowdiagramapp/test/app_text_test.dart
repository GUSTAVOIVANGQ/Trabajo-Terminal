import 'dart:io';

import 'package:flowdiagramapp/l10n/app_text.dart';
import 'package:flowdiagramapp/l10n/english_texts.dart';
import 'package:flowdiagramapp/l10n/language_scope.dart';
import 'package:flowdiagramapp/models/flow_keywords.dart';
import 'package:flowdiagramapp/services/diagram_language_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Llamadas a `tr` con su texto, que puede estar partido en varias cadenas.
const _string = r'''(?:'(?:\\.|[^'\\])*'|"(?:\\.|[^"\\])*")''';
final _call = RegExp('\\btr\\(\\s*((?:$_string\\s*)+)');
final _literal = RegExp(_string);

String _unescape(String text) => text.replaceAllMapped(
    RegExp(r'\\(.)'), (m) => {'n': '\n', 't': '\t'}[m[1]] ?? m[1]!);

/// Textos de la app, y el archivo donde se usa cada uno.
Map<String, String> _usedTexts() {
  final used = <String, String>{};
  for (final file in Directory('lib').listSync(recursive: true)) {
    if (file is! File || !file.path.endsWith('.dart')) continue;
    for (final call in _call.allMatches(file.readAsStringSync())) {
      final text = _literal
          .allMatches(call[1]!)
          .map((m) => _unescape(m[0]!.substring(1, m[0]!.length - 1)))
          .join();
      used[text] = file.path;
    }
  }
  return used;
}

Set<String> _placeholders(String text) =>
    RegExp(r'\{\d+\}').allMatches(text).map((m) => m[0]!).toSet();

class _Label extends StatefulWidget {
  const _Label();

  @override
  State<_Label> createState() => _LabelState();
}

class _LabelState extends State<_Label> {
  int taps = 0;

  @override
  Widget build(BuildContext context) => TextButton(
        onPressed: () => setState(() => taps++),
        child: Text('${tr('Guardar')} $taps'),
      );
}

void main() {
  final service = DiagramLanguageService();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await service.setLanguage(FlowLanguage.es);
  });
  tearDown(() => service.setLanguage(FlowLanguage.es));

  test('cada texto de la app tiene traducción al inglés', () {
    final used = _usedTexts();
    expect(used.length, greaterThan(1000));
    expect({
      for (final MapEntry(key: text, value: path) in used.entries)
        if (!englishTexts.containsKey(text)) text: path,
    }, isEmpty);
  });

  test('no quedan traducciones sin usar', () {
    final used = _usedTexts();
    expect(englishTexts.keys.where((text) => !used.containsKey(text)), isEmpty);
  });

  test('las traducciones conservan los huecos de los valores', () {
    expect({
      for (final MapEntry(key: es, value: en) in englishTexts.entries)
        if (!setEquals(_placeholders(es), _placeholders(en))) es: en,
    }, isEmpty);
  });

  test('tr usa el idioma elegido y pone los valores en su lugar', () async {
    expect(tr('Paso {0} de {1}', [2, 5]), 'Paso 2 de 5');
    await service.setLanguage(FlowLanguage.en);
    expect(tr('Paso {0} de {1}', [2, 5]), 'Step 2 of 5');
    expect(tr('Error: {0}', ['{0} y {1}']), 'Error: {0} y {1}');
    expect(tr('texto sin traducir'), 'texto sin traducir');
  });

  testWidgets('cambiar el idioma actualiza la pantalla sin perder su estado',
      (tester) async {
    await tester.pumpWidget(const LanguageScope(
        child: MaterialApp(home: Scaffold(body: _Label()))));
    await tester.tap(find.text('Guardar 0'));
    await tester.pump();
    expect(find.text('Guardar 1'), findsOneWidget);

    await service.setLanguage(FlowLanguage.en);
    await tester.pump();
    expect(find.text('Save 1'), findsOneWidget);
  });
}
