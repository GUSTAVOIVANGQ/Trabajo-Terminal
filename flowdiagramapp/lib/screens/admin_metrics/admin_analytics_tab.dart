part of '../admin_metrics_screen.dart';

/// Pestaña de analítica: usuarios destacados, tendencias y recomendaciones.
mixin _AdminAnalyticsTabMixin on _AdminMetricsScreenStateBase {
  Widget _buildAnalyticsTab() {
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
            Text(
              tr('Análisis Detallado'),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            _buildTopUsersCard(metrics),
            const SizedBox(height: 16),
            _buildTrendsCard(),
            const SizedBox(height: 16),
            _buildRecommendationsCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopUsersCard(GlobalMetrics metrics) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr('Top 10 Usuarios'),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            ...metrics.topUsers.take(10).toList().asMap().entries.map((entry) {
              final index = entry.key;
              final user = entry.value;
              return _buildTopUserItem(index + 1, user);
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopUserItem(int rank, Map<String, dynamic> user) {
    Color rankColor;
    switch (rank) {
      case 1:
        rankColor = Colors.amber;
        break;
      case 2:
        rankColor = Colors.grey;
        break;
      case 3:
        rankColor = Colors.brown;
        break;
      default:
        rankColor = Colors.blue;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: rankColor,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                rank.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user['displayName'] ?? tr('Usuario'),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  tr('{0} diagramas, {1} validaciones',
                      [user['diagramas'], user['validaciones']]),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Text(
            tr('{0} pts', [(user['progreso'] as double).toStringAsFixed(0)]),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: rankColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrendsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr('Tendencias del Sistema'),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            _buildTrendItem(
              tr('Crecimiento de Usuarios'),
              '+12%',
              tr('Última semana'),
              Icons.trending_up,
              Colors.green,
            ),
            _buildTrendItem(
              tr('Actividad de Diagramas'),
              '+8%',
              tr('Último mes'),
              Icons.account_tree,
              Colors.blue,
            ),
            _buildTrendItem(
              tr('Uso de Plantillas'),
              '+15%',
              tr('Última semana'),
              Icons.description,
              Colors.orange,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrendItem(
    String title,
    String change,
    String period,
    IconData icon,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                Text(
                  period,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              change,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationsCard() {
    return Card(
      color: Colors.amber.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.lightbulb, color: Colors.amber),
                const SizedBox(width: 8),
                Text(
                  tr('Recomendaciones del Sistema'),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildRecommendationItem(
              tr('Añadir más plantillas de ejercicios para mantener el engagement'),
              Icons.add_circle_outline,
            ),
            _buildRecommendationItem(
              tr('Implementar sistema de logros para aumentar la motivación'),
              Icons.emoji_events,
            ),
            _buildRecommendationItem(
              tr('Crear tutoriales para usuarios con baja actividad'),
              Icons.school,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendationItem(String text, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.amber.shade700, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
