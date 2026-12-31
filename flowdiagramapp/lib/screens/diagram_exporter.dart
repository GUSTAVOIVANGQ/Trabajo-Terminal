import 'dart:io';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../compiler/compiler.dart';
import '../l10n/app_text.dart';
import '../models/diagram_node.dart';
import '../models/diagram_validator.dart';
import '../services/diagram_export_service.dart';
import '../services/metrics_service.dart';
import '../widgets/validation_result_dialog.dart';

/// Formatos en los que se puede exportar un diagrama.
enum DiagramExportFormat {
  png(Icons.image, 'image/png'),
  jpg(Icons.photo, 'image/jpeg'),
  svg(Icons.polyline, 'image/svg+xml', metric: 'exportacion_svg'),
  pdf(Icons.picture_as_pdf, 'application/pdf', metric: 'exportacion_pdf'),
  c(Icons.description, 'text/x-csrc', metric: 'exportacion_codigo_c'),
  json(Icons.data_object, 'application/json',
      metric: 'exportacion_proyecto_json');

  const DiagramExportFormat(this.icon, this.mimeType, {this.metric});

  final IconData icon;
  final String mimeType;

  /// Acción que se registra en las métricas, si se cuenta.
  final String? metric;

  String get label => switch (this) {
        png => tr('Exportar como PNG'),
        jpg => tr('Exportar como JPG'),
        svg => tr('Exportar como SVG'),
        pdf => tr('Exportar como PDF'),
        c => tr('Exportar código .c'),
        json => tr('Exportar proyecto (.json)'),
      };

  String get _progress => switch (this) {
        png => tr('Exportando imagen PNG...'),
        jpg => tr('Exportando imagen JPG...'),
        svg => tr('Exportando imagen SVG...'),
        pdf => tr('Exportando PDF...'),
        c => tr('Exportando código .c...'),
        json => tr('Exportando proyecto .json...'),
      };

  String get _successTitle => switch (this) {
        png => tr('PNG exportado exitosamente'),
        jpg => tr('JPG exportado exitosamente'),
        svg => tr('SVG exportado exitosamente'),
        pdf => tr('PDF exportado exitosamente'),
        c => tr('Código C exportado exitosamente'),
        json => tr('Proyecto exportado exitosamente'),
      };

  String _savedIn(String path) => switch (this) {
        png || jpg => tr('El diagrama se guardó en:\n{0}', [path]),
        svg => tr('El archivo SVG se guardó en:\n{0}', [path]),
        pdf => tr('El archivo PDF se guardó en:\n{0}', [path]),
        c => tr('El archivo .c se guardó en:\n{0}', [path]),
        json => tr(
            'El archivo .json se guardó en:\n{0}\n\n'
            'Puedes importarlo en otro dispositivo con FlowCode.',
            [path]),
      };

  String _failed(Object error) => switch (this) {
        png => tr('Error al exportar PNG: {0}', [error]),
        jpg => tr('Error al exportar JPG: {0}', [error]),
        svg => tr('Error al exportar SVG: {0}', [error]),
        pdf => tr('Error al exportar PDF: {0}', [error]),
        c => tr('Error al exportar código .c: {0}', [error]),
        json => tr('Error al exportar proyecto: {0}', [error]),
      };
}

/// Exporta diagramas y avisa del resultado, desde el editor o desde el inicio.
class DiagramExporter {
  /// Guarda el diagrama en [format] y abre el panel de compartir.
  static Future<void> export(
    BuildContext context,
    DiagramExportFormat format, {
    required List<DiagramNode> nodes,
    required List<Connection> connections,
    required String name,
    String description = '',
  }) async {
    if (nodes.isEmpty) {
      _showSnackBar(context, tr('No hay nodos para exportar'));
      return;
    }

    String? code;
    if (format == DiagramExportFormat.c) {
      code = generateCode(context, nodes, connections);
      if (code == null) return;
    }

    final theme = Theme.of(context);
    final navigator = Navigator.of(context, rootNavigator: true);
    _showProgress(context, format._progress);

    final String filePath;
    try {
      filePath = await _save(format, theme,
          nodes: nodes,
          connections: connections,
          name: name,
          description: description,
          code: code);
    } catch (e) {
      navigator.pop();
      if (context.mounted) _showSnackBar(context, format._failed(e));
      return;
    }
    navigator.pop();

    if (format.metric case final metric?) {
      MetricsService().trackUserAction(
        action: metric,
        category: 'export',
        metadata: {
          'nodes_count': nodes.length,
          'connections_count': connections.length,
          if (code != null) 'code_lines': code.split('\n').length,
          'format': format.name,
        },
      );
    }

    // En el teléfono, el PDF lo guarda o comparte el propio sistema.
    if (!await File(filePath).exists() || !context.mounted) return;

    showDialog(
      context: context,
      builder: (context) => _SavedDialog(format: format, path: filePath),
    );
    await _share(context, filePath, format.mimeType, name);
  }

  /// Código C del diagrama, o null si tiene errores (y avisa de cuáles).
  static String? generateCode(BuildContext context, List<DiagramNode> nodes,
      List<Connection> connections) {
    final validation = DiagramValidator.validateDiagram(nodes, connections);
    if (!validation.isValid) {
      showDialog(
        context: context,
        builder: (context) => ValidationResultDialog(result: validation),
      );
      return null;
    }

    final result = nodes.compile(connections, options: CompilerOptions.app);
    if (result.success) return result.generatedCode;

    final errors = result.errors.all.where((e) =>
        e.severity == CompilerSeverity.error ||
        e.severity == CompilerSeverity.fatal);
    final reason = errors.isEmpty ? '' : ': ${errors.first.message}';
    _showSnackBar(context,
        tr('El diagrama tiene errores y no se generó el código{0}', [reason]));
    return null;
  }

  static Future<String> _save(
    DiagramExportFormat format,
    ThemeData theme, {
    required List<DiagramNode> nodes,
    required List<Connection> connections,
    required String name,
    required String description,
    required String? code,
  }) {
    final isDarkMode = theme.brightness == Brightness.dark;
    return switch (format) {
      DiagramExportFormat.png => DiagramExportService.exportDiagramToPNG(
          exportTheme: theme,
          isDarkMode: isDarkMode,
          nodes: nodes,
          connections: connections,
          diagramName: name,
        ),
      DiagramExportFormat.jpg => DiagramExportService.exportDiagramToJPG(
          exportTheme: theme,
          isDarkMode: isDarkMode,
          nodes: nodes,
          connections: connections,
          diagramName: name,
        ),
      DiagramExportFormat.svg => DiagramExportService.exportDiagramToSVG(
          nodes: nodes,
          connections: connections,
          diagramName: name,
        ),
      DiagramExportFormat.pdf => DiagramExportService.exportDiagramToPDF(
          exportTheme: theme,
          isDarkMode: isDarkMode,
          nodes: nodes,
          connections: connections,
          diagramName: name,
        ),
      DiagramExportFormat.c => DiagramExportService.exportCodeToCFile(
          code: code!,
          diagramName: name,
        ),
      DiagramExportFormat.json => DiagramExportService.exportProjectToJSON(
          nodes: nodes,
          connections: connections,
          diagramName: name,
          description: description,
        ),
    };
  }

  /// Si no se puede compartir no es grave: el archivo ya está guardado.
  static Future<void> _share(BuildContext context, String path, String mimeType,
      String diagramName) async {
    try {
      await Share.shareXFiles(
        [XFile(path, mimeType: mimeType)],
        text: tr('Diagrama de flujo: {0}', [diagramName]),
        subject: tr('FlowCode - {0}', [diagramName]),
      );
    } catch (e) {
      if (context.mounted) {
        _showSnackBar(
            context, tr('No se pudo abrir el panel de compartir: {0}', [e]));
      }
    }
  }

  static void _showProgress(BuildContext context, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        // Se cierra sola al terminar; cerrarla antes cerraría la pantalla.
        canPop: false,
        child: Center(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(message),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }
}

class _SavedDialog extends StatelessWidget {
  const _SavedDialog({required this.format, required this.path});

  final DiagramExportFormat format;
  final String path;

  @override
  Widget build(BuildContext context) {
    final isImage =
        format == DiagramExportFormat.png || format == DiagramExportFormat.jpg;
    return AlertDialog(
      icon: const Icon(Icons.check_circle, color: Colors.green, size: 48),
      title: Text(format._successTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(format._savedIn(path)),
            if (isImage) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.folder_open,
                        color: Colors.blue.shade700, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        tr('Puedes encontrar la imagen en:\n📁 Descargas (Download)\n📁 Archivos > Android > data > [app] > files'),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.blue.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('OK'),
        ),
      ],
    );
  }
}
