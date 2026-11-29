part of '../editor_screen.dart';

/// Compilación del diagrama a código C y presentación de resultados.
mixin _EditorCompileMixin on _EditorScreenStateBase {
  // Mostrar el diálogo con los resultados de la validación
  void _showValidationDialog(ValidationResult result) {
    showDialog(
      context: context,
      builder: (context) => ValidationResultDialog(result: result),
    );
  }

  // Método para convertir con el pipeline completo (todas las fases).
  // Este método es el único punto de entrada para compilar: ejecuta primero
  // la validación estructural (Fase 0 / E-SYN) y luego el pipeline completo.
  // El botón "Generar código" del AppBar llama directamente a este método.
  void _compileWithFullPipeline() {
    // Verificar que hay nodos en el diagrama
    if (nodes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('El diagrama está vacío'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // ── Fase 0: Validación estructural del grafo (E-SYN) ────────────────────
    // Se ejecuta siempre, antes que cualquier fase del compilador.
    // El resultado se pasa al diálogo para mostrarse en la primera pestaña.
    final ValidationResult structuralResult = DiagramValidator.validateDiagram(
      nodes,
      connections,
    );

    // ── Fases 1-5: Pipeline del conversor ──────────────────────────────────
    // Crear el conversor con opciones estándar
    final compiler = DiagramCompilerPipeline(
      options: const CompilerOptions(
        optimizationLevel: 2, // Nivel estándar de optimización
        generateComments: true,
        strictTypeChecking: false,
      ),
    );

    // Ejecutar el pipeline completo (léxico → sintáctico → semántico → RI → código)
    final result = compiler.compile(nodes, connections);

    // Generar código con el generador legacy para la pestaña de código del diálogo
    String? legacyCode;
    if (result.success || result.errors.errorCount == 0) {
      legacyCode = CodeGenerator.generateCode(
        nodes,
        connections,
        ProgrammingLanguage.c,
      );
    }

    // Registrar métrica de conversión
    _metricsService.trackUserAction(
      action: 'compilacion_completa',
      category: 'code_generation',
      metadata: {
        'nodes_count': nodes.length,
        'connections_count': connections.length,
        'structural_valid': structuralResult.isValid,
        'success': result.success,
        'errors': result.errors.errorCount,
        'warnings': result.errors.warningCount,
        'compilation_time_ms': result.metrics.compilationTimeMs,
        'tokens_generated': result.metrics.tokensGenerated,
        'symbols_in_table': result.metrics.symbolsInTable,
        'generator': 'compiler_pipeline',
      },
    );

    // Mostrar el diálogo de resultados del conversor.
    // structuralResult se pasa para que la primera pestaña muestre
    // la validación estructural (E-SYN) antes que las fases del compilador.
    showDialog(
      context: context,
      builder: (context) => CompilerResultsDialog(
        result: result,
        legacyCode: legacyCode,
        structuralResult: structuralResult, // Resultado Fase 0 (E-SYN)
      ),
    );
  }
}
