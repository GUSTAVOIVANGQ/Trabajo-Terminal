import 'package:flowdiagramapp/l10n/language_scope.dart';
import 'package:flowdiagramapp/main.dart';
import 'package:flowdiagramapp/models/flow_keywords.dart';
import 'package:flowdiagramapp/services/diagram_language_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Los textos que trae Flutter, como el menú de copiar y pegar, siguen el
/// idioma elegido en Ajustes y no el del teléfono.
void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => DiagramLanguageService().setLanguage(FlowLanguage.es));

  testWidgets('cambian con el idioma de la app', (tester) async {
    await tester.pumpWidget(const LanguageScope(child: FlowDiagramApp()));
    String copyLabel() => MaterialLocalizations.of(
            tester.element(find.byType(Navigator).first))
        .copyButtonLabel;

    expect(copyLabel(), 'Copiar');
    await DiagramLanguageService().setLanguage(FlowLanguage.en);
    await tester.pump();
    expect(copyLabel(), 'Copy');

    // Termina la espera de la pantalla de inicio.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
  });
}
