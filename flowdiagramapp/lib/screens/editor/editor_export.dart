part of '../editor_screen.dart';

/// Exportación y uso compartido del diagrama (PNG, JPG, PDF, .c, JSON).
mixin _EditorExportMixin on _EditorScreenStateBase, _EditorCompileMixin {
  // Métodos de exportación de diagramas

  /// Exporta el diagrama actual como imagen PNG
  Future<void> _exportDiagramAsPNG() async {
    try {
      if (nodes.isEmpty) {
        _showSnackBar(tr('No hay nodos para exportar'));
        return;
      }

      final ThemeData exportTheme = Theme.of(context);
      final bool isDarkMode = exportTheme.brightness == Brightness.dark;

      // Mostrar indicador de progreso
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
                  Text(tr('Exportando imagen PNG...')),
                ],
              ),
            ),
          ),
        ),
      );

      // Generar nombre del archivo
      final String diagramName = currentDiagram?.name ?? 'diagrama';

      // Exportar usando el servicio
      final String filePath = await DiagramExportService.exportDiagramToPNG(
        exportTheme: exportTheme,
        isDarkMode: isDarkMode,
        nodes: nodes,
        connections: connections,
        diagramName: diagramName,
      );

      // Cerrar el diálogo de progreso
      if (mounted) Navigator.of(context).pop();

      // Mostrar resultado exitoso y luego abrir el Share Sheet
      _showSuccessDialog(
        tr('PNG exportado exitosamente'),
        tr('El diagrama se guardó en:\n{0}', [filePath]),
      );
      // Abrir Share Sheet nativo para compartir la imagen guardada
      await _shareFileFromPath(filePath, 'image/png', diagramName);
    } catch (e) {
      // Cerrar el diálogo de progreso si está abierto
      if (mounted) Navigator.of(context).pop();

      // Mostrar error
      _showSnackBar(tr('Error al exportar PNG: {0}', [e]));
    }
  }

  /// Exporta el diagrama actual como imagen JPG
  Future<void> _exportDiagramAsJPG() async {
    try {
      if (nodes.isEmpty) {
        _showSnackBar(tr('No hay nodos para exportar'));
        return;
      }

      final ThemeData exportTheme = Theme.of(context);
      final bool isDarkMode = exportTheme.brightness == Brightness.dark;

      // Mostrar indicador de progreso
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
                  Text(tr('Exportando imagen JPG...')),
                ],
              ),
            ),
          ),
        ),
      );

      // Generar nombre del archivo
      final String diagramName = currentDiagram?.name ?? 'diagrama';

      // Exportar usando el servicio
      final String filePath = await DiagramExportService.exportDiagramToJPG(
        exportTheme: exportTheme,
        isDarkMode: isDarkMode,
        nodes: nodes,
        connections: connections,
        diagramName: diagramName,
      );

      // Cerrar el diálogo de progreso
      if (mounted) Navigator.of(context).pop();

      // Mostrar resultado exitoso y luego abrir el Share Sheet
      _showSuccessDialog(
        tr('JPG exportado exitosamente'),
        tr('El diagrama se guardó en:\n{0}', [filePath]),
      );
      // Abrir Share Sheet nativo para compartir la imagen guardada
      await _shareFileFromPath(filePath, 'image/jpeg', diagramName);
    } catch (e) {
      // Cerrar el diálogo de progreso si está abierto
      if (mounted) Navigator.of(context).pop();

      // Mostrar error
      _showSnackBar(tr('Error al exportar JPG: {0}', [e]));
    }
  }

  /// Exporta el diagrama actual como PDF básico
  Future<void> _exportDiagramAsPDF() async {
    try {
      if (nodes.isEmpty) {
        _showSnackBar(tr('No hay nodos para exportar'));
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
                  Text(tr('Exportando PDF...')),
                ],
              ),
            ),
          ),
        ),
      );

      final String diagramName = currentDiagram?.name ?? 'diagrama';

      final String filePath = await DiagramExportService.exportDiagramToPDF(
        exportTheme: exportTheme,
        isDarkMode: isDarkMode,
        nodes: nodes,
        connections: connections,
        diagramName: diagramName,
      );

      _metricsService.trackUserAction(
        action: 'exportacion_pdf',
        category: 'export',
        metadata: {
          'nodes_count': nodes.length,
          'connections_count': connections.length,
          'format': 'pdf',
        },
      );

      if (mounted) Navigator.of(context).pop();

      _showFileSuccessDialog(
        tr('PDF exportado exitosamente'),
        tr('El archivo PDF se guardó en:\n{0}', [filePath]),
      );
      // Abrir Share Sheet nativo para compartir el PDF
      await _shareFileFromPath(filePath, 'application/pdf', diagramName);
    } catch (e) {
      if (mounted) Navigator.of(context).pop();
      _showSnackBar(tr('Error al exportar PDF: {0}', [e]));
    }
  }

  /// Código C del diagrama, o null si tiene errores (y avisa de cuál).
  String? _generateCodeForExport() {
    final result = _compileDiagram();
    if (result.success) return result.generatedCode;

    final errors = result.errors.all.where((e) =>
        e.severity == CompilerSeverity.error ||
        e.severity == CompilerSeverity.fatal);
    final reason = errors.isEmpty ? '' : ': ${errors.first.message}';
    _showSnackBar(
        tr('El diagrama tiene errores y no se generó el código{0}', [reason]));
    return null;
  }

  /// Exporta el código C generado como archivo .c
  Future<void> _exportCodeAsCFile() async {
    try {
      if (nodes.isEmpty) {
        _showSnackBar(tr('No hay nodos para exportar'));
        return;
      }

      final validationResult = DiagramValidator.validateDiagram(
        nodes,
        connections,
      );

      if (!validationResult.isValid) {
        _showValidationDialog(validationResult);
        return;
      }

      final String? code = _generateCodeForExport();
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
                  Text(tr('Exportando código .c...')),
                ],
              ),
            ),
          ),
        ),
      );

      final String diagramName = currentDiagram?.name ?? 'diagrama';
      final String filePath = await DiagramExportService.exportCodeToCFile(
        code: code,
        diagramName: diagramName,
      );

      _metricsService.trackUserAction(
        action: 'exportacion_codigo_c',
        category: 'export',
        metadata: {
          'nodes_count': nodes.length,
          'connections_count': connections.length,
          'code_lines': code.split('\n').length,
          'format': 'c',
        },
      );

      if (mounted) Navigator.of(context).pop();

      _showFileSuccessDialog(
        tr('Código C exportado exitosamente'),
        tr('El archivo .c se guardó en:\n{0}', [filePath]),
      );
      // Abrir Share Sheet nativo para compartir el archivo .c
      await _shareFileFromPath(filePath, 'text/x-csrc', diagramName);
    } catch (e) {
      if (mounted) Navigator.of(context).pop();
      _showSnackBar(tr('Error al exportar código .c: {0}', [e]));
    }
  }

  /// Exporta el diagrama actual como archivo de proyecto .json
  Future<void> _exportProjectAsJSON() async {
    try {
      if (nodes.isEmpty) {
        _showSnackBar(tr('No hay nodos para exportar'));
        return;
      }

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
                  Text(tr('Exportando proyecto .json...')),
                ],
              ),
            ),
          ),
        ),
      );

      final String diagramName = currentDiagram?.name ?? 'diagrama';
      final String description = currentDiagram?.description ?? '';

      final String filePath = await DiagramExportService.exportProjectToJSON(
        nodes: nodes,
        connections: connections,
        diagramName: diagramName,
        description: description,
      );

      _metricsService.trackUserAction(
        action: 'exportacion_proyecto_json',
        category: 'export',
        metadata: {
          'nodes_count': nodes.length,
          'connections_count': connections.length,
          'format': 'json',
        },
      );

      if (mounted) Navigator.of(context).pop();

      _showFileSuccessDialog(
        tr('Proyecto exportado exitosamente'),
        tr(
            'El archivo .json se guardó en:\n{0}\n\n'
            'Puedes importarlo en otro dispositivo con FlowCode.',
            [filePath]),
      );
      // Abrir Share Sheet nativo para compartir el archivo .json
      await _shareFileFromPath(filePath, 'application/json', diagramName);
    } catch (e) {
      if (mounted) Navigator.of(context).pop();
      _showSnackBar(tr('Error al exportar proyecto: {0}', [e]));
    }
  }

  /// Abre el Share Sheet nativo para compartir un archivo ya guardado en disco.
  /// [filePath] debe ser la ruta absoluta al archivo.
  /// [mimeType] es el tipo MIME (e.g. 'image/png', 'application/pdf').
  /// [diagramName] se usa como texto descriptivo en el Share Sheet.
  Future<void> _shareFileFromPath(
    String filePath,
    String mimeType,
    String diagramName,
  ) async {
    try {
      final xFile = XFile(filePath, mimeType: mimeType);
      await Share.shareXFiles(
        [xFile],
        text: tr('Diagrama de flujo: {0}', [diagramName]),
        subject: tr('FlowCode - {0}', [diagramName]),
      );
    } catch (e) {
      // Si el share falla, no es crítico: el archivo ya fue guardado.
      // Solo mostramos un aviso discreto.
      if (mounted) {
        _showSnackBar(tr('No se pudo abrir el panel de compartir: {0}', [e]));
      }
    }
  }

  // ──────────────────────────────────────────────────────────────────────────
  // Métodos de compartir independiente (desactivados).
  // El share ahora se activa automáticamente después de cada exportación
  // a través de _shareFileFromPath(). Se mantienen comentados por referencia.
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

      final validationResult = DiagramValidator.validateDiagram(
        nodes,
        connections,
      );

      if (!validationResult.isValid) {
        _showValidationDialog(validationResult);
        return;
      }

      final String? code = _generateCodeForExport();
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

  /// Muestra un diálogo genérico para archivos exportados
  void _showFileSuccessDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: Colors.green, size: 48),
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  /// Muestra un diálogo de éxito con información detallada
  void _showSuccessDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: Colors.green, size: 48),
        title: Text(title),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(message),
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
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
