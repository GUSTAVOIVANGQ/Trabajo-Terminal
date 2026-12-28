import 'package:flutter/material.dart';
import '../l10n/app_text.dart';

/// Barra compacta para acercar, alejar, centrar y ordenar el diagrama.
class ZoomControls extends StatelessWidget {
  /// Null cuando ya no se puede acercar o alejar más.
  final VoidCallback? onZoomIn;
  final VoidCallback? onZoomOut;
  final VoidCallback onCenter;

  /// Null cuando no hay nada que ordenar.
  final VoidCallback? onTidy;

  /// Solo mientras se está creando una conexión.
  final VoidCallback? onCancelConnection;

  const ZoomControls({
    super.key,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onCenter,
    required this.onTidy,
    this.onCancelConnection,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    // Un poco más bajos de lo normal, para tapar menos el diagrama.
    Widget button(IconData icon, String tooltip, VoidCallback? onPressed) =>
        IconButton(
          onPressed: onPressed,
          tooltip: tooltip,
          color: colors.primary,
          constraints: const BoxConstraints.tightFor(width: 48, height: 40),
          style: const ButtonStyle(
              tapTargetSize: MaterialTapTargetSize.shrinkWrap),
          icon: Icon(icon),
        );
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
              button(Icons.zoom_in, tr('Acercar (+)'), onZoomIn),
              button(Icons.zoom_out, tr('Alejar (-)'), onZoomOut),
              button(
                  Icons.center_focus_strong, tr('Centrar diagrama'), onCenter),
              button(
                  Icons.account_tree_outlined, tr('Ordenar diagrama'), onTidy),
            ],
          ),
        ),
      ],
    );
  }
}
