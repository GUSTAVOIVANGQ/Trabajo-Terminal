part of '../profile_screen.dart';

/// Preferencias del usuario: autoguardado y consentimientos de telemetría
/// y reportes de fallos.
mixin _ProfilePreferencesMixin on _ProfileScreenStateBase {
  Future<void> _loadAutoSavePreference() async {
    final userId = _authService.currentUser?.uid;
    final enabled =
        await _autoSaveSettingsService.isAutoSaveEnabled(userId: userId);

    if (!mounted) return;

    setState(() {
      _autoSaveEnabled = enabled;
    });
  }

  Future<void> _updateAutoSavePreference(bool enabled) async {
    if (_updatingAutoSavePreference) return;

    final userId = _authService.currentUser?.uid;
    final previousValue = _autoSaveEnabled;

    setState(() {
      _updatingAutoSavePreference = true;
      _autoSaveEnabled = enabled;
    });

    try {
      await _autoSaveSettingsService.setAutoSaveEnabled(
        enabled,
        userId: userId,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              enabled
                  ? tr('Autoguardado activado (cada 2 segundos)')
                  : tr('Autoguardado desactivado'),
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _autoSaveEnabled = previousValue;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text(tr('No se pudo actualizar el autoguardado: {0}', [e])),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _updatingAutoSavePreference = false;
        });
      }
    }
  }

  void _loadTelemetryConsent() {
    final user = _authService.currentUser;
    if (user == null || user.isGuest) {
      _telemetryConsent = false;
      return;
    }

    _telemetryConsent = user.metrics['telemetry_opt_in'] == true;
  }

  void _loadCrashReportsConsent() {
    final user = _authService.currentUser;
    if (user == null || user.isGuest) {
      _crashReportsConsent = false;
      return;
    }

    _crashReportsConsent = user.metrics['crash_reports_opt_in'] == true;
  }

  Future<void> _updateTelemetryConsent(bool enabled) async {
    if (_updatingTelemetryConsent) return;

    final user = _authService.currentUser;
    if (user == null || user.isGuest) return;

    final previousValue = _telemetryConsent;

    setState(() {
      _updatingTelemetryConsent = true;
      _telemetryConsent = enabled;
    });

    try {
      final updatedMetrics = Map<String, dynamic>.from(user.metrics);
      updatedMetrics['telemetry_opt_in'] = enabled;
      updatedMetrics['telemetry_updated_at'] = DateTime.now().toIso8601String();

      await _authService.updateUserMetrics(user.uid, updatedMetrics);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              enabled
                  ? tr('Telemetría de uso activada')
                  : tr('Telemetría de uso desactivada'),
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _telemetryConsent = previousValue;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text(tr('No se pudo actualizar el consentimiento: {0}', [e])),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _updatingTelemetryConsent = false;
        });
      }
    }
  }

  Future<void> _updateCrashReportsConsent(bool enabled) async {
    if (_updatingCrashReportsConsent) return;

    final user = _authService.currentUser;
    if (user == null || user.isGuest) return;

    final previousValue = _crashReportsConsent;

    setState(() {
      _updatingCrashReportsConsent = true;
      _crashReportsConsent = enabled;
    });

    try {
      final updatedMetrics = Map<String, dynamic>.from(user.metrics);
      updatedMetrics['crash_reports_opt_in'] = enabled;
      updatedMetrics['crash_reports_updated_at'] =
          DateTime.now().toIso8601String();

      await _authService.updateUserMetrics(user.uid, updatedMetrics);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              enabled
                  ? tr('Reporte de fallos activado')
                  : tr('Reporte de fallos desactivado'),
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _crashReportsConsent = previousValue;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text(tr('No se pudo actualizar el consentimiento: {0}', [e])),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _updatingCrashReportsConsent = false;
        });
      }
    }
  }
}
