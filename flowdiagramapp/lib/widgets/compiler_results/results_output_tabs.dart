part of '../compiler_results_dialog.dart';

/// Pestañas de salida: optimización y código C generado.
mixin _ResultsOutputTabsMixin
    on _CompilerResultsDialogStateBase, _ResultsSharedWidgetsMixin {
  Widget _buildOptimizationTab(ThemeData theme, bool isDark) {
    if (widget.structuralResult != null && !widget.structuralResult!.isValid) {
      return _buildEmptyState(
        'La validación estructural falló. Corrige los errores antes de ejecutar las optimizaciones.',
        Icons.error,
        isDark,
      );
    }
    final optimizationResult = widget.result.optimizationResult;

    if (optimizationResult == null) {
      return _buildEmptyState(
        'Optimización no ejecutada\n(nivel de optimización = 0)',
        Icons.speed,
        isDark,
      );
    }

    final metrics = optimizationResult.metrics;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Summary
          _buildSectionTitle('📊 Resumen de Optimización', theme),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _buildMetricCard(
                'Total',
                '${optimizationResult.totalOptimizations}',
                Icons.auto_fix_high,
                Colors.purple,
                isDark,
              ),
              _buildMetricCard(
                'Const. Plegadas',
                '${metrics.constantsFolded}',
                Icons.compress,
                Colors.blue,
                isDark,
              ),
              _buildMetricCard(
                'Cód. Muerto',
                '${metrics.deadCodeRemoved}',
                Icons.delete_sweep,
                Colors.red,
                isDark,
              ),
              _buildMetricCard(
                'Simplificadas',
                '${metrics.expressionsSimplified}',
                Icons.straighten,
                Colors.green,
                isDark,
              ),
              _buildMetricCard(
                'Flujo Ctrl.',
                '${metrics.controlFlowOptimized}',
                Icons.alt_route,
                Colors.orange,
                isDark,
              ),
              _buildMetricCard(
                'Reducción',
                '${metrics.sizeReductionPercent.toStringAsFixed(1)}%',
                Icons.trending_down,
                metrics.sizeReductionPercent > 0 ? Colors.green : Colors.grey,
                isDark,
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Optimization passes
          _buildSectionTitle('🔄 Pasadas de Optimización', theme),
          const SizedBox(height: 12),
          ...optimizationResult.passResults.map((pass) {
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: pass.optimizationsApplied > 0
                      ? Colors.green.withValues(alpha: 0.2)
                      : Colors.grey.withValues(alpha: 0.2),
                  child: Text(
                    '${pass.optimizationsApplied}',
                    style: TextStyle(
                      color: pass.optimizationsApplied > 0
                          ? Colors.green
                          : Colors.grey,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                title: Text(pass.passName),
                subtitle: Text('${pass.timeMs}ms'),
                trailing: pass.optimizationsApplied > 0
                    ? const Icon(Icons.check_circle, color: Colors.green)
                    : const Icon(Icons.remove_circle_outline,
                        color: Colors.grey),
              ),
            );
          }),

          const SizedBox(height: 24),

          // Changes log
          if (optimizationResult.passResults
              .any((p) => p.changes.isNotEmpty)) ...[
            _buildSectionTitle('📋 Cambios Aplicados', theme),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[900] : Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: optimizationResult.passResults
                    .expand((p) => p.changes)
                    .map((change) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.chevron_right,
                            size: 16, color: Colors.green),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            change,
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12,
                              color:
                                  isDark ? Colors.grey[300] : Colors.grey[800],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCodeTab(ThemeData theme, bool isDark) {
    if (widget.structuralResult != null && !widget.structuralResult!.isValid) {
      return Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            child: const Text(
              'Generación de código detenida debido a errores en la validación estructural.',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: Center(
              child: Icon(Icons.error, size: 64, color: Colors.red[400]),
            ),
          ),
        ],
      );
    }
    // Mostrar código generado avanzado, con fallback a legacy si no está disponible
    final code = widget.result.generatedCode ??
        widget.legacyCode ??
        'Generación de código pendiente (Fase 5)';

    return Column(
      children: [
        // Code header
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark ? Colors.grey[850] : Colors.grey[100],
            border: Border(
              bottom: BorderSide(
                color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
              ),
            ),
          ),
          child: Row(
            children: [
              const Icon(Icons.code, size: 20),
              const SizedBox(width: 8),
              const Text(
                'Código C Generado',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: code));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Código copiado al portapapeles'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
                icon: const Icon(Icons.copy, size: 18),
                label: const Text('Copiar'),
              ),
            ],
          ),
        ),

        // Code content
        Expanded(
          child: Container(
            color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: SelectableText(
                code,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 13,
                  height: 1.5,
                  color: isDark ? Colors.grey[300] : Colors.grey[900],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
