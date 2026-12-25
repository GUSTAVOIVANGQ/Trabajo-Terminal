part of '../admin_metrics_screen.dart';

/// Exportación de métricas y diálogo con la ubicación del archivo generado.
mixin _AdminExportMixin on _AdminMetricsScreenStateBase {
  /// Maneja la selección del tipo de exportación
  void _onExportSelected(String format) async {
    if (_globalMetrics == null || _usersMetrics == null) {
      _showSnackBar(tr('No hay datos para exportar'), Colors.orange);
      return;
    }

    setState(() {
      _isExporting = true;
    });

    try {
      // Solicitar permisos de almacenamiento
      final hasPermission = await ExportService.requestStoragePermission();
      if (!hasPermission) {
        _showSnackBar(tr('Permisos de almacenamiento denegados'), Colors.red);
        return;
      }

      String filePath;
      switch (format) {
        case 'txt':
          filePath = await ExportService.generateMetricsText(
              _globalMetrics!, _usersMetrics!);
          break;
        case 'png':
          filePath = await ExportService.generateMetricsPNG(_exportKey);
          break;
        case 'jpg':
          filePath = await ExportService.generateMetricsJPG(_exportKey);
          break;
        default:
          throw Exception(tr('Formato no soportado: {0}', [format]));
      }

      _showSnackBar(tr('Archivo exportado: {0}', [filePath.split('/').last]),
          Colors.green);

      // Mostrar información adicional sobre la ubicación
      _showExportLocationDialog(filePath);
    } catch (e) {
      _showSnackBar(tr('Error al exportar: {0}', [e.toString()]), Colors.red);
    } finally {
      setState(() {
        _isExporting = false;
      });
    }
  }

  /// Muestra un diálogo con información sobre dónde se guardó el archivo
  void _showExportLocationDialog(String filePath) {
    final fileName = filePath.split('/').last;
    final directory = filePath.substring(0, filePath.lastIndexOf('/'));

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.green),
              const SizedBox(width: 8),
              Text(tr('Archivo Exportado')),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr('El archivo se ha guardado exitosamente:'),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr('Archivo:'),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    Text(
                      fileName,
                      style: const TextStyle(fontFamily: 'monospace'),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      tr('Ubicación:'),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    Text(
                      directory,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                tr('💡 Puedes encontrar este archivo en tu gestor de archivos o en la carpeta de Descargas.'),
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(tr('Entendido')),
            ),
          ],
        );
      },
    );
  }
}
