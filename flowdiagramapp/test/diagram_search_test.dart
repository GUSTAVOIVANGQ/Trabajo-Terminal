import 'package:flowdiagramapp/services/template_definitions.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<List<String>> search(String query) async => [
        for (final template in await TemplateDefinitions.getAllTemplates())
          if (template.matchesSearch(query)) template.name
      ];

  test('busca sin importar mayúsculas ni acentos', () async {
    const functions = ['17. Función Suma', '18. Función Factorial'];
    expect(await search('función'), functions);
    expect(await search('FUNCION'), functions);
  });

  test('acepta palabras sueltas en cualquier orden', () async {
    expect(await search(' menu  calculadora '), ['07. Calculadora con Menú']);
  });

  test('vacío muestra todo y sin coincidencias no muestra nada', () async {
    final all = TemplateDefinitions.expectedTemplateNames;
    expect(await search(''), all);
    expect(await search('   '), all);
    expect(await search('zzz'), isEmpty);
  });
}
