part of '../admin_metrics_screen.dart';

/// Pestaña de resumen: exportación, distribución de usuarios, rendimiento
/// e información del sistema.
mixin _AdminOverviewTabMixin on _AdminMetricsScreenStateBase {
  Widget _buildOverviewTab() {
    final metrics = _globalMetrics;
    if (metrics == null) {
      return Center(child: Text(tr('No hay datos disponibles')));
    }

    return RefreshIndicator(
      onRefresh: _loadAllMetrics,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Widget exportable envuelto en RepaintBoundary
            RepaintBoundary(
              key: _exportKey,
              child: ExportableMetricsWidget(
                metrics: metrics,
                usersMetrics: _usersMetrics ?? [],
              ),
            ),
            const SizedBox(height: 24),
            // Información adicional no exportable
            _buildExportInfo(),
            const SizedBox(height: 16),
            Text(
              tr('Información Detallada del Sistema'),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            _buildUserDistribution(metrics),
            const SizedBox(height: 24),
            _buildPerformanceMetrics(metrics),
            const SizedBox(height: 24),
            _buildSystemInfo(metrics),
          ],
        ),
      ),
    );
  }

  Widget _buildExportInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: Colors.blue.shade700),
              const SizedBox(width: 8),
              Text(
                tr('Información de Exportación'),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            tr('• Use el botón de descarga en la barra superior para exportar las métricas'),
            style: TextStyle(color: Colors.blue.shade600),
          ),
          const SizedBox(height: 4),
          Text(
            tr('• Los archivos se guardan en Downloads/FlowDiagramApp/ (o documentos internos)'),
            style: TextStyle(color: Colors.blue.shade600),
          ),
          const SizedBox(height: 4),
          Text(
            tr('• Funciona completamente sin conexión a internet'),
            style: TextStyle(color: Colors.blue.shade600),
          ),
          const SizedBox(height: 4),
          Text(
            tr('• Formatos: TXT (reporte completo), PNG/JPG (imagen visual)'),
            style: TextStyle(color: Colors.blue.shade600),
          ),
          if (_isExporting) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 8),
                Text(
                  tr('Generando archivo...'),
                  style: TextStyle(
                    color: Colors.blue.shade600,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildUserDistribution(GlobalMetrics metrics) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr('Distribución de Usuarios'),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            ...metrics.usersByRole.entries.map((entry) {
              final percentage = metrics.totalUsers > 0
                  ? (entry.value / metrics.totalUsers * 100)
                  : 0.0;
              return _buildRoleBar(
                entry.key == 'admin' ? tr('Administradores') : tr('Usuarios'),
                entry.value,
                percentage,
                entry.key == 'admin' ? Colors.purple : Colors.blue,
              );
            }).toList(),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  tr('Tasa de Actividad'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  '${((metrics.performanceMetrics['activity_rate'] ?? 0.0) * 100).toStringAsFixed(1)}%',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleBar(String role, int count, double percentage, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(role),
              Text('$count (${percentage.toStringAsFixed(1)}%)'),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: percentage / 100,
            backgroundColor: Colors.grey[200],
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 8,
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceMetrics(GlobalMetrics metrics) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr('Métricas de Rendimiento'),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            _buildPerformanceRow(
              tr('Diagramas por Usuario'),
              (metrics.performanceMetrics['diagrams_per_user'] ?? 0.0)
                  .toStringAsFixed(1),
              Icons.account_tree,
            ),
            _buildPerformanceRow(
              tr('Validaciones por Usuario'),
              (metrics.performanceMetrics['validations_per_user'] ?? 0.0)
                  .toStringAsFixed(1),
              Icons.check_circle,
            ),
            _buildPerformanceRow(
              tr('Progreso Promedio'),
              metrics.averageUserProgress.toStringAsFixed(1),
              Icons.trending_up,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPerformanceRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey[600], size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(label)),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildSystemInfo(GlobalMetrics metrics) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr('Información del Sistema'),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow(
              tr('Última Actualización'),
              DateFormat('dd/MM/yyyy HH:mm').format(metrics.generatedAt),
            ),
            _buildInfoRow(
              tr('Tiempo de Operación'),
              _calculateUptime(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
