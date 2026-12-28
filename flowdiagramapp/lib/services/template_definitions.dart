import 'package:flutter/material.dart';
import '../models/saved_diagram.dart';
import '../models/diagram_node.dart';
import 'template_translator.dart';

part 'templates/basic_templates.dart';
part 'templates/decision_templates.dart';
part 'templates/loop_templates.dart';
part 'templates/array_templates.dart';
part 'templates/function_templates.dart';
part 'templates/benchmark_small_templates.dart';
part 'templates/benchmark_large_templates.dart';

/// Definiciones de las 20 plantillas educativas basadas en el temario
/// de Fundamentos de Programación (ESCOM - ISC 2020)
///
/// UNIDAD I: Programación Estructurada (16 plantillas)
/// UNIDAD II: Apuntadores y Funciones (4 plantillas)

class TemplateDefinitions {
  /// Lista de nombres de todas las plantillas esperadas
  static List<String> get expectedTemplateNames => [
        // UNIDAD I - Nivel 1: Básico - Secuencia
        '01. Hola Mundo',
        '02. Declaración y Tipos de Datos',
        '03. Calculadora Básica',
        '04. Conversión de Temperatura',
        // UNIDAD I - Nivel 2: Decisiones - Selección
        '05. Par o Impar',
        '06. Mayor de Tres Números',
        '07. Calculadora con Menú',
        '08. Clasificación de Triángulos',
        // UNIDAD I - Nivel 3: Iteración - Bucles
        '09. Contador While',
        '10. Validación de Entrada (Do-While)',
        '11. Tabla de Multiplicar (For)',
        '12. Factorial Iterativo',
        // UNIDAD I - Nivel 4: Arreglos
        '13. Suma de Arreglo',
        '14. Búsqueda Secuencial',
        '15. Ordenamiento Burbuja',
        '16. Ordenamiento Selección',
        // UNIDAD II - Nivel 5: Funciones y Apuntadores
        '17. Función Suma',
        '18. Función Factorial',
        '19. Intercambio (Swap)',
        '20. Apuntadores y Arreglos',
        // BENCHMARK - Plantillas de medición de rendimiento
        'BM-10. Benchmark 10 Nodos',
        'BM-25. Benchmark 25 Nodos',
        'BM-50. Benchmark 50 Nodos',
        'BM-75. Benchmark 75 Nodos',
        'BM-100. Benchmark 100 Nodos',
      ];

  /// Obtiene una plantilla por su nombre
  static Future<SavedDiagram?> getTemplateByName(String name) async {
    final template = await _define(name);
    return template == null ? null : TemplateTranslator.tidy(template);
  }

  /// La plantilla como está escrita, sin acomodar.
  static Future<SavedDiagram?> _define(String name) async {
    switch (name) {
      case '01. Hola Mundo':
        return createHolaMundoTemplate();
      case '02. Declaración y Tipos de Datos':
        return createTiposDatosTemplate();
      case '03. Calculadora Básica':
        return createCalculadoraBasicaTemplate();
      case '04. Conversión de Temperatura':
        return createConversionTemperaturaTemplate();
      case '05. Par o Impar':
        return createParImparTemplate();
      case '06. Mayor de Tres Números':
        return createMayorDeTresTemplate();
      case '07. Calculadora con Menú':
        return createCalculadoraMenuTemplate();
      case '08. Clasificación de Triángulos':
        return createClasificacionTriangulosTemplate();
      case '09. Contador While':
        return createContadorWhileTemplate();
      case '10. Validación de Entrada (Do-While)':
        return createValidacionDoWhileTemplate();
      case '11. Tabla de Multiplicar (For)':
        return createTablaMultiplicarForTemplate();
      case '12. Factorial Iterativo':
        return createFactorialIterativoTemplate();
      case '13. Suma de Arreglo':
        return createSumaArregloTemplate();
      case '14. Búsqueda Secuencial':
        return createBusquedaSecuencialTemplate();
      case '15. Ordenamiento Burbuja':
        return createBubbleSortTemplate();
      case '16. Ordenamiento Selección':
        return createSelectionSortTemplate();
      case '17. Función Suma':
        return createFuncionSumaTemplate();
      case '18. Función Factorial':
        return createFuncionFactorialTemplate();
      case '19. Intercambio (Swap)':
        return createSwapTemplate();
      case '20. Apuntadores y Arreglos':
        return createApuntadoresArreglosTemplate();
      // BENCHMARK
      case 'BM-10. Benchmark 10 Nodos':
        return createBenchmark10Template();
      case 'BM-25. Benchmark 25 Nodos':
        return createBenchmark25Template();
      case 'BM-50. Benchmark 50 Nodos':
        return createBenchmark50Template();
      case 'BM-75. Benchmark 75 Nodos':
        return createBenchmark75Template();
      case 'BM-100. Benchmark 100 Nodos':
        return createBenchmark100Template();
      default:
        return null;
    }
  }

  /// Obtiene todas las plantillas
  static Future<List<SavedDiagram>> getAllTemplates() async {
    final templates = <SavedDiagram>[];
    for (final name in expectedTemplateNames) {
      final template = await getTemplateByName(name);
      if (template != null) {
        templates.add(template);
      }
    }
    return templates;
  }
}
