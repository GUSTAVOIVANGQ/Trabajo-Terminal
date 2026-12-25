part of '../admin_metrics_screen.dart';

/// Pestaña de usuarios: tarjeta de métricas por usuario.
mixin _AdminUsersTabMixin on _AdminMetricsScreenStateBase {
  Widget _buildUsersTab() {
    final usersMetrics = _usersMetrics;
    if (usersMetrics == null || usersMetrics.isEmpty) {
      return Center(child: Text(tr('No hay datos de usuarios disponibles')));
    }

    return RefreshIndicator(
      onRefresh: _loadAllMetrics,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: usersMetrics.length,
        itemBuilder: (context, index) {
          final userMetrics = usersMetrics[index];
          return _buildUserMetricCard(userMetrics);
        },
      ),
    );
  }

  Widget _buildUserMetricCard(Map<String, dynamic> userMetrics) {
    final user = userMetrics['user'];
    final summary = userMetrics['summary'] as MetricsSummary?;

    // Verificar que user no sea null
    if (user == null) {
      return Card(
        child: ListTile(
          title: Text(tr('Usuario no válido')),
          subtitle: Text(tr('Datos de usuario corruptos')),
        ),
      );
    }

    // Verificar que summary no sea null
    if (summary == null) {
      return Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: user.isAdmin == true ? Colors.purple : Colors.blue,
            child: Text(
              (user.displayName?.isNotEmpty == true)
                  ? user.displayName[0].toUpperCase()
                  : 'U',
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
          title: Text(user.displayName ?? tr('Usuario sin nombre')),
          subtitle: Text(user.email ?? tr('Sin email')),
          trailing: Text(tr('Sin datos de métricas')),
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: user.isAdmin == true ? Colors.purple : Colors.blue,
          child: Text(
            (user.displayName?.isNotEmpty == true)
                ? user.displayName[0].toUpperCase()
                : 'U',
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          user.displayName ?? tr('Usuario sin nombre'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(user.email ?? tr('Sin email')),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: user.isAdmin == true ? Colors.purple : Colors.blue,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                user.isAdmin == true ? 'Admin' : tr('Usuario'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildUserMetricItem(
                        tr('Diagramas'),
                        summary.totalDiagrams.toString(),
                        Icons.account_tree,
                        Colors.green,
                      ),
                    ),
                    Expanded(
                      child: _buildUserMetricItem(
                        tr('Validaciones'),
                        summary.totalValidations.toString(),
                        Icons.check_circle,
                        Colors.blue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildUserMetricItem(
                        tr('Tasa Éxito'),
                        '${(summary.successRate * 100).toStringAsFixed(1)}%',
                        Icons.trending_up,
                        Colors.orange,
                      ),
                    ),
                    Expanded(
                      child: _buildUserMetricItem(
                        tr('Último Acceso'),
                        _formatLastLogin(user.lastLogin),
                        Icons.access_time,
                        Colors.purple,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserMetricItem(
      String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
