import '../models/metric_model.dart';
import 'auth_service.dart';
import 'analytics_service.dart';
import '../l10n/app_text.dart';

class MetricsService {
  static final MetricsService _instance = MetricsService._internal();
  factory MetricsService() => _instance;
  MetricsService._internal();

  final AuthService _authService = AuthService();
  final AnalyticsService _analyticsService = AnalyticsService();

  /// Registra una métrica específica para el usuario actual
  Future<void> trackUserAction({
    required String action,
    required String category,
    Map<String, dynamic>? metadata,
  }) async {
    final user = _authService.currentUser;
    if (user == null) return;

    final metrics = Map<String, dynamic>.from(user.metrics);

    // Actualizar métricas básicas
    metrics['total_acciones'] = (metrics['total_acciones'] ?? 0) + 1;
    metrics['ultima_actividad'] = DateTime.now().toIso8601String();

    // Actualizar métrica específica por acción
    switch (action) {
      case 'diagrama_creado':
        metrics['diagramas_creados'] = (metrics['diagramas_creados'] ?? 0) + 1;
        break;
      case 'codigo_generado':
        metrics['codigo_generado'] = (metrics['codigo_generado'] ?? 0) + 1;
        break;
      case 'validacion_exitosa':
        metrics['validaciones_exitosas'] =
            (metrics['validaciones_exitosas'] ?? 0) + 1;
        metrics['total_validaciones'] =
            (metrics['total_validaciones'] ?? 0) + 1;
        break;
      case 'validacion_fallida':
        metrics['validaciones_fallidas'] =
            (metrics['validaciones_fallidas'] ?? 0) + 1;
        metrics['total_validaciones'] =
            (metrics['total_validaciones'] ?? 0) + 1;
        break;
      case 'plantilla_usada':
        metrics['plantillas_usadas'] = (metrics['plantillas_usadas'] ?? 0) + 1;
        if (metadata?['template_name'] != null) {
          metrics['ultima_plantilla'] = metadata!['template_name'];
        }
        break;
    }

    // Calcular métricas derivadas
    _calculateDerivedMetrics(metrics);

    // Actualizar en la base de datos y cache
    await _authService.updateUserMetrics(user.uid, metrics);

    // Publicar telemetría de uso (si existe consentimiento activo)
    await _analyticsService.logUserAction(
      action: action,
      category: category,
      metadata: metadata,
    );
  }

  /// Registra métricas educativas específicas
  Future<void> trackEducationalMetric({
    required String exerciseId,
    required Duration timeSpent,
    required bool successful,
    required int errorsFound,
    required int hintsUsed,
    int? confidenceLevel,
  }) async {
    final user = _authService.currentUser;
    if (user == null) return;

    final metrics = Map<String, dynamic>.from(user.metrics);

    // Métricas educativas específicas
    final educationalMetrics =
        Map<String, dynamic>.from(metrics['metricas_educativas'] ?? {});

    educationalMetrics['ejercicios_completados'] =
        (educationalMetrics['ejercicios_completados'] ?? 0) + 1;
    educationalMetrics['tiempo_total_minutos'] =
        (educationalMetrics['tiempo_total_minutos'] ?? 0) + timeSpent.inMinutes;
    educationalMetrics['errores_totales'] =
        (educationalMetrics['errores_totales'] ?? 0) + errorsFound;
    educationalMetrics['pistas_usadas'] =
        (educationalMetrics['pistas_usadas'] ?? 0) + hintsUsed;

    if (successful) {
      educationalMetrics['ejercicios_exitosos'] =
          (educationalMetrics['ejercicios_exitosos'] ?? 0) + 1;
    }

    // Calcular promedios
    final totalEjercicios = educationalMetrics['ejercicios_completados'];
    educationalMetrics['tiempo_promedio_minutos'] =
        educationalMetrics['tiempo_total_minutos'] / totalEjercicios;
    educationalMetrics['tasa_exito'] =
        (educationalMetrics['ejercicios_exitosos'] ?? 0) / totalEjercicios;
    educationalMetrics['promedio_errores'] =
        educationalMetrics['errores_totales'] / totalEjercicios;

    // Registrar nivel de confianza si se proporciona
    if (confidenceLevel != null) {
      final assessments = Map<String, dynamic>.from(
          educationalMetrics['autoevaluaciones'] ?? {});
      assessments[exerciseId] = {
        'nivel_confianza': confidenceLevel,
        'fecha': DateTime.now().toIso8601String(),
        'exitoso': successful,
      };
      educationalMetrics['autoevaluaciones'] = assessments;

      // Calcular confianza promedio
      final allAssessments = assessments.values.cast<Map<String, dynamic>>();
      if (allAssessments.isNotEmpty) {
        final sumConfidence = allAssessments
            .map((a) => a['nivel_confianza'] as int)
            .reduce((a, b) => a + b);
        educationalMetrics['confianza_promedio'] =
            sumConfidence / allAssessments.length;
      }
    }

    metrics['metricas_educativas'] = educationalMetrics;

    await _authService.updateUserMetrics(user.uid, metrics);

    await _analyticsService.logEducationalMetric(
      successful: successful,
      errorsFound: errorsFound,
      hintsUsed: hintsUsed,
      timeSpentSeconds: timeSpent.inSeconds,
    );
  }

  /// Obtiene el resumen de métricas del usuario actual
  Future<MetricsSummary> getUserMetricsSummary() async {
    final user = _authService.currentUser;
    if (user == null) {
      throw Exception(tr('Usuario no autenticado'));
    }

    return MetricsSummary.fromUserMetrics(user.metrics);
  }

  /// Calcula métricas derivadas a partir de las métricas básicas
  void _calculateDerivedMetrics(Map<String, dynamic> metrics) {
    // Calcular tasa de éxito en validaciones
    final totalValidaciones = metrics['total_validaciones'] ?? 0;
    if (totalValidaciones > 0) {
      final validacionesExitosas = metrics['validaciones_exitosas'] ?? 0;
      metrics['tasa_exito_validaciones'] =
          validacionesExitosas / totalValidaciones;
    }

    // Calcular productividad (acciones por día desde el registro)
    final totalAcciones = metrics['total_acciones'] ?? 0;
    final user = _authService.currentUser;
    if (user != null && totalAcciones > 0) {
      final daysSinceRegistration =
          DateTime.now().difference(user.createdAt).inDays + 1;
      metrics['productividad_diaria'] = totalAcciones / daysSinceRegistration;
    }
  }
}
