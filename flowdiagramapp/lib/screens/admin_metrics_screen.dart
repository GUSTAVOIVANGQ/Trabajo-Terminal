import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/metrics_service.dart';
import '../services/auth_service.dart';
import '../services/export_service_simple.dart';
import '../models/metric_model.dart';
import '../widgets/exportable_metrics_widget.dart';
import '../l10n/app_text.dart';

part 'admin_metrics/admin_overview_tab.dart';
part 'admin_metrics/admin_users_tab.dart';
part 'admin_metrics/admin_analytics_tab.dart';
part 'admin_metrics/admin_export.dart';

class AdminMetricsScreen extends StatefulWidget {
  const AdminMetricsScreen({super.key});

  @override
  State<AdminMetricsScreen> createState() => _AdminMetricsScreenState();
}

abstract class _AdminMetricsScreenStateBase extends State<AdminMetricsScreen>
    with SingleTickerProviderStateMixin {
  final MetricsService _metricsService = MetricsService();
  final AuthService _authService = AuthService();
  final GlobalKey _exportKey = GlobalKey();

  late TabController _tabController;
  GlobalMetrics? _globalMetrics;
  List<Map<String, dynamic>>? _usersMetrics;
  bool _isLoading = true;
  bool _isExporting = false;
  String? _error;

  String _formatLastLogin(DateTime lastLogin) {
    final now = DateTime.now();
    final difference = now.difference(lastLogin);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d';
    } else {
      return DateFormat('dd/MM').format(lastLogin);
    }
  }

  String _calculateUptime() {
    // Simulación de uptime - en una implementación real, esto vendría del servidor
    return tr('99.5% (30 días)');
  }

  /// Muestra un SnackBar con un mensaje
  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _loadAllMetrics() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final globalMetrics = await _metricsService.getGlobalMetrics();
      final usersMetrics = await _metricsService.getUsersWithMetrics();

      setState(() {
        _globalMetrics = globalMetrics;
        _usersMetrics = usersMetrics;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }
}

class _AdminMetricsScreenState extends _AdminMetricsScreenStateBase
    with
        _AdminOverviewTabMixin,
        _AdminUsersTabMixin,
        _AdminAnalyticsTabMixin,
        _AdminExportMixin {
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _checkAdminAccess();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _checkAdminAccess() {
    final user = _authService.currentUser;
    if (user == null || !user.isAdmin) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(tr(
                'Acceso denegado: Solo administradores pueden ver esta sección')),
            backgroundColor: Colors.red,
          ),
        );
      });
      return;
    }
    _loadAllMetrics();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('Panel de Administrador')),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: [
            Tab(icon: const Icon(Icons.dashboard), text: tr('Resumen')),
            Tab(icon: const Icon(Icons.people), text: tr('Usuarios')),
            Tab(icon: const Icon(Icons.analytics), text: tr('Análisis')),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAllMetrics,
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.download),
            onSelected: _onExportSelected,
            itemBuilder: (BuildContext context) => [
              PopupMenuItem<String>(
                value: 'txt',
                child: Row(
                  children: [
                    const Icon(Icons.description, color: Colors.purple),
                    const SizedBox(width: 8),
                    Text(tr('Exportar TXT')),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'png',
                child: Row(
                  children: [
                    const Icon(Icons.image, color: Colors.green),
                    const SizedBox(width: 8),
                    Text(tr('Exportar PNG')),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'jpg',
                child: Row(
                  children: [
                    const Icon(Icons.photo, color: Colors.blue),
                    const SizedBox(width: 8),
                    Text(tr('Exportar JPG')),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(tr('Cargando métricas del sistema...')),
          ],
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              tr('Error al cargar métricas'),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                _error!,
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadAllMetrics,
              child: Text(tr('Reintentar')),
            ),
          ],
        ),
      );
    }

    return TabBarView(
      controller: _tabController,
      children: [
        _buildOverviewTab(),
        _buildUsersTab(),
        _buildAnalyticsTab(),
      ],
    );
  }
}
