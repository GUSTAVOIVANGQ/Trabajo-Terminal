part of '../compiler_results_dialog.dart';

/// Pestaña de resumen general de la compilación.
mixin _ResultsOverviewTabMixin
    on _CompilerResultsDialogStateBase, _ResultsSharedWidgetsMixin {
  Widget _buildOverviewTab(ThemeData theme, bool isDark) {
    final metrics = widget.result.metrics;
    final errors = widget.result.errors;

    // Mostrar resumen de validación estructural si está disponible
    final structural = widget.structuralResult;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Structural validation summary (Fase 0) - Expandible
          if (structural != null) ...[
            _buildSectionTitle(tr('🔎 Validación Estructural (Fase 0)'), theme),
            const SizedBox(height: 8),
            ExpansionTile(
              tilePadding: const EdgeInsets.symmetric(horizontal: 8),
              childrenPadding: const EdgeInsets.only(bottom: 8),
              initiallyExpanded: !structural.isValid, // Expandir si hay errores
              leading: Icon(
                structural.isValid ? Icons.check_circle : Icons.error,
                color: structural.isValid ? Colors.green : Colors.red,
                size: 28,
              ),
              title: Text(
                structural.isValid
                    ? tr('Validación estructural ✓')
                    : '${tr('Validación estructural ✗')} (${errorCountText(structural.errors.length)})',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color:
                      structural.isValid ? Colors.green[700] : Colors.red[700],
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: structural.warnings.isNotEmpty
                  ? Text(
                      warningCountText(structural.warnings.length),
                      style: TextStyle(color: Colors.orange[600]),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    )
                  : null,
              children: [
                if (structural.errors.isNotEmpty) ...[
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.error_outline,
                                color: Colors.red, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              tr('Errores ({0})', [structural.errors.length]),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.red[700],
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ...structural.errors.asMap().entries.map((entry) {
                          final index = entry.key;
                          final error = entry.value;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8, left: 28),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${index + 1}.',
                                  style: TextStyle(
                                    color: Colors.red[600],
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    error,
                                    style: TextStyle(
                                      color: isDark
                                          ? Colors.grey[200]
                                          : Colors.grey[800],
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ],
                if (structural.warnings.isNotEmpty) ...[
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.warning_amber,
                                color: Colors.orange, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              tr('Advertencias ({0})',
                                  [structural.warnings.length]),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.orange[700],
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ...structural.warnings.asMap().entries.map((entry) {
                          final index = entry.key;
                          final warning = entry.value;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8, left: 28),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${index + 1}.',
                                  style: TextStyle(
                                    color: Colors.orange[600],
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    warning,
                                    style: TextStyle(
                                      color: isDark
                                          ? Colors.grey[200]
                                          : Colors.grey[800],
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
          ],

          // Primero los errores: es lo que hay que corregir.
          if (errors.hasErrors) ...[
            _buildSectionTitle(tr('❌ Errores'), theme),
            const SizedBox(height: 12),
            ...errors
                .getBySeverity(CompilerSeverity.error)
                .map((e) => _buildErrorCard(e, isDark)),
            const SizedBox(height: 24),
          ],

          // Metrics cards
          _buildSectionTitle(tr('📊 Métricas de Compilación'), theme),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _buildMetricCard(
                tr('Nodos'),
                '${metrics.nodesProcessed}',
                Icons.widgets,
                Colors.blue,
                isDark,
              ),
              _buildMetricCard(
                'Tokens',
                '${metrics.tokensGenerated}',
                Icons.text_fields,
                Colors.purple,
                isDark,
              ),
              _buildMetricCard(
                tr('Símbolos'),
                '${metrics.symbolsInTable}',
                Icons.table_chart,
                Colors.teal,
                isDark,
              ),
              _buildMetricCard(
                tr('Errores'),
                '${metrics.errorCount}',
                Icons.error_outline,
                metrics.errorCount > 0 ? Colors.red : Colors.green,
                isDark,
              ),
              _buildMetricCard(
                tr('Advertencias'),
                '${metrics.warningCount}',
                Icons.warning_amber,
                metrics.warningCount > 0 ? Colors.orange : Colors.green,
                isDark,
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Timing breakdown
          _buildSectionTitle(tr('⏱️ Tiempos por Fase'), theme),
          const SizedBox(height: 12),
          _buildTimingBar(metrics, isDark),

          const SizedBox(height: 24),

          // Messages log
          _buildSectionTitle(tr('📋 Log de Compilación'), theme),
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
              children: widget.result.messages.map((msg) {
                IconData icon = Icons.info_outline;
                Color color = Colors.grey;

                if (msg.contains('Error') || msg.contains('error')) {
                  icon = Icons.error_outline;
                  color = Colors.red;
                } else if (msg.contains(tr('Advertencia')) ||
                    msg.contains('warning')) {
                  icon = Icons.warning_amber;
                  color = Colors.orange;
                } else if (msg.contains('✓') ||
                    msg.contains(tr('completada'))) {
                  icon = Icons.check_circle_outline;
                  color = Colors.green;
                } else if (msg.startsWith(tr('Fase'))) {
                  icon = Icons.play_circle_outline;
                  color = Colors.blue;
                }

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(icon, size: 16, color: color),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          msg,
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12,
                            color: isDark ? Colors.grey[300] : Colors.grey[800],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),

          // Warnings section
          if (errors.warningCount > 0) ...[
            const SizedBox(height: 24),
            _buildSectionTitle(tr('⚠️ Advertencias'), theme),
            const SizedBox(height: 12),
            ...errors
                .getBySeverity(CompilerSeverity.warning)
                .map((w) => _buildErrorCard(w, isDark)),
          ],
        ],
      ),
    );
  }
}
