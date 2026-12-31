part of '../editor_screen.dart';

/// Exportación y uso compartido del diagrama (PNG, JPG, SVG, PDF, .c, JSON).
mixin _EditorExportMixin on _EditorScreenStateBase, _EditorCompileMixin {
  /// Exporta el diagrama actual y abre el panel de compartir.
  Future<void> _exportDiagram(DiagramExportFormat format) =>
      DiagramExporter.export(
        context,
        format,
        nodes: nodes,
        connections: connections,
        name: currentDiagram?.name ?? 'diagrama',
        description: currentDiagram?.description ?? '',
      );

  // ──────────────────────────────────────────────────────────────────────────
  // Métodos de compartir independiente (desactivados).
  // El share ahora se activa automáticamente después de cada exportación
  // a través de DiagramExporter. Se mantienen comentados por referencia.
  // ──────────────────────────────────────────────────────────────────────────

  // ignore: unused_element
  Future<void> _shareDiagramAsImage() async {
    try {
      if (nodes.isEmpty) {
        _showSnackBar(tr('No hay nodos para compartir'));
        return;
      }

      final ThemeData exportTheme = Theme.of(context);
      final bool isDarkMode = exportTheme.brightness == Brightness.dark;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => Center(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(tr('Preparando imagen para compartir...')),
                ],
              ),
            ),
          ),
        ),
      );

      final String diagramName = currentDiagram?.name ?? 'diagrama';

      await DiagramExportService.shareImageAsPNG(
        exportTheme: exportTheme,
        isDarkMode: isDarkMode,
        nodes: nodes,
        connections: connections,
        diagramName: diagramName,
      );

      _metricsService.trackUserAction(
        action: 'compartir_imagen',
        category: 'export',
        metadata: {
          'nodes_count': nodes.length,
          'connections_count': connections.length,
          'format': 'png_share',
        },
      );

      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) Navigator.of(context).pop();
      _showSnackBar(tr('Error al compartir imagen: {0}', [e]));
    }
  }

  // ignore: unused_element
  Future<void> _shareCodeAsText() async {
    try {
      if (nodes.isEmpty) {
        _showSnackBar(tr('No hay nodos para compartir'));
        return;
      }

      final String? code =
          DiagramExporter.generateCode(context, nodes, connections);
      if (code == null) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => Center(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(tr('Preparando código para compartir...')),
                ],
              ),
            ),
          ),
        ),
      );

      final String diagramName = currentDiagram?.name ?? 'diagrama';

      await DiagramExportService.shareCodeAsText(
        code: code,
        diagramName: diagramName,
      );

      _metricsService.trackUserAction(
        action: 'compartir_codigo_c',
        category: 'export',
        metadata: {
          'nodes_count': nodes.length,
          'connections_count': connections.length,
          'code_lines': code.split('\n').length,
          'format': 'c_share',
        },
      );

      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) Navigator.of(context).pop();
      _showSnackBar(tr('Error al compartir código: {0}', [e]));
    }
  }
}
