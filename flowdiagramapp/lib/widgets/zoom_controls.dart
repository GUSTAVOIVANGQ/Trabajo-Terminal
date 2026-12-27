import 'package:flutter/material.dart';
import '../l10n/app_text.dart';

/// Barra compacta para acercar, alejar y centrar el diagrama.
class ZoomControls extends StatelessWidget {
  /// Null cuando ya no se puede acercar o alejar más.
  final VoidCallback? onZoomIn;
  final VoidCallback? onZoomOut;
  final VoidCallback onCenter;

  /// Solo mientras se está creando una conexión.
  final VoidCallback? onCancelConnection;

  const ZoomControls({
    super.key,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onCenter,
    this.onCancelConnection,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (onCancelConnection != null) ...[
          FloatingActionButton(
            onPressed: onCancelConnection,
            heroTag: 'cancel',
            mini: true,
            tooltip: tr('Cancelar conexión'),
            backgroundColor: Colors.red,
            child: const Icon(Icons.close),
          ),
          const SizedBox(height: 8),
        ],
        Material(
          elevation: 4,
          color: colors.surface.withOpacity(0.92),
          // El borde la distingue del lienzo en el tema oscuro.
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: colors.primary.withOpacity(0.35)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: onZoomIn,
                tooltip: tr('Acercar (+)'),
                color: colors.primary,
                icon: const Icon(Icons.zoom_in),
              ),
              IconButton(
                onPressed: onZoomOut,
                tooltip: tr('Alejar (-)'),
                color: colors.primary,
                icon: const Icon(Icons.zoom_out),
              ),
              IconButton(
                onPressed: onCenter,
                tooltip: tr('Centrar diagrama'),
                color: colors.primary,
                icon: const Icon(Icons.center_focus_strong),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
