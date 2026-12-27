part of '../editor_screen.dart';

/// Secciones visuales de la pantalla del editor, extraídas del método build.
mixin _EditorLayoutMixin
    on
        _EditorScreenStateBase,
        _EditorHistoryMixin,
        _EditorConnectionsMixin,
        _EditorNodesMixin,
        _EditorConceptsMixin,
        _EditorCompileMixin,
        _EditorPersistenceMixin,
        _EditorExportMixin,
        _EditorTourMixin {
  /// Acciones de la barra superior: deshacer, rehacer, guardar, compilar y exportar.
  List<Widget> _buildAppBarActions() {
    return [
      IconButton(
        key: EditorTutorialKeys.undoButton,
        icon: const Icon(Icons.undo),
        tooltip: tr('Deshacer'),
        onPressed: _canUndo ? _undo : null,
      ),
      IconButton(
        key: EditorTutorialKeys.redoButton,
        icon: const Icon(Icons.redo),
        tooltip: tr('Rehacer'),
        onPressed: _canRedo ? _redo : null,
      ),
      // Botón para guardar diagrama
      Container(
        key: _editorSaveKey,
        child: IconButton(
          key: EditorTutorialKeys.saveButton,
          icon: _hasUnsavedChanges
              ? const Icon(Icons.save, color: Colors.amber)
              : const Icon(Icons.save),
          tooltip: tr('Guardar diagrama'),
          onPressed: _showSaveDiagramDialog,
        ),
      ),
      // Botón para cargar diagrama
      IconButton(
        key: EditorTutorialKeys.loadButton,
        icon: const Icon(Icons.folder_open),
        tooltip: tr('Cargar diagrama'),
        onPressed: () => _navigateToLoadDiagram(context),
      ),
      // Botón de compilación: ejecuta el conversor completo (validación + análisis + generación)
      Container(
        key: _editorCompileKey,
        child: IconButton(
          key: EditorTutorialKeys.compileButton,
          icon: const Icon(Icons.code),
          tooltip: tr('Generar código'),
          onPressed: _compileWithFullPipeline,
        ),
      ),
      // MENÚ COMENTADO — opciones separadas (Generador Simple / Conversor Avanzado)
      // PopupMenuButton<String>(
      //   icon: const Icon(Icons.code),
      //   tooltip: 'Generar código',
      //   onSelected: (value) {
      //     if (value == 'simple') {
      //       _generateCode();           // Generador Simple: traducción directa a C
      //     } else if (value == 'compiler') {
      //       _compileWithFullPipeline(); // Conversor Avanzado: análisis completo + optimización
      //     }
      //   },
      //   itemBuilder: (context) => [
      //     const PopupMenuItem(
      //       value: 'simple',
      //       child: Row(
      //         children: [
      //           Icon(Icons.flash_on, color: Colors.orange),
      //           SizedBox(width: 8),
      //           Column(
      //             crossAxisAlignment: CrossAxisAlignment.start,
      //             children: [
      //               Text('Generador Simple'),
      //               Text(
      //                 'Traducción directa a C',
      //                 style: TextStyle(fontSize: 11, color: Colors.grey),
      //               ),
      //             ],
      //           ),
      //         ],
      //       ),
      //     ),
      //     const PopupMenuItem(
      //       value: 'compiler',
      //       child: Row(
      //         children: [
      //           Icon(Icons.precision_manufacturing, color: Colors.blue),
      //           SizedBox(width: 8),
      //           Column(
      //             crossAxisAlignment: CrossAxisAlignment.start,
      //             children: [
      //               Text('Conversor Avanzado'),
      //               Text(
      //                 'Análisis completo + Optimización',
      //                 style: TextStyle(fontSize: 11, color: Colors.grey),
      //               ),
      //             ],
      //           ),
      //         ],
      //       ),
      //     ),
      //   ],
      // ),
      // Menú de exportación
      PopupMenuButton<String>(
        key: EditorTutorialKeys.exportButton,
        icon: const Icon(Icons.file_download),
        tooltip: tr('Exportar diagrama'),
        onSelected: (value) {
          if (value == 'png') {
            _exportDiagramAsPNG();
          } else if (value == 'jpg') {
            _exportDiagramAsJPG();
          } else if (value == 'pdf') {
            _exportDiagramAsPDF();
          } else if (value == 'c') {
            _exportCodeAsCFile();
            // Opciones de compartir independiente (desactivadas: ahora
            // el share se abre automáticamente después de cada exportación)
            // } else if (value == 'share_img') {
            //   _shareDiagramAsImage();
            // } else if (value == 'share_c') {
            //   _shareCodeAsText();
          } else if (value == 'json') {
            _exportProjectAsJSON();
          }
        },
        itemBuilder: (context) => [
          PopupMenuItem(
            value: 'png',
            child: Row(
              children: [
                const Icon(Icons.image),
                const SizedBox(width: 8),
                Text(tr('Exportar como PNG')),
              ],
            ),
          ),
          PopupMenuItem(
            value: 'jpg',
            child: Row(
              children: [
                const Icon(Icons.photo),
                const SizedBox(width: 8),
                Text(tr('Exportar como JPG')),
              ],
            ),
          ),
          PopupMenuItem(
            value: 'pdf',
            child: Row(
              children: [
                const Icon(Icons.picture_as_pdf),
                const SizedBox(width: 8),
                Text(tr('Exportar como PDF')),
              ],
            ),
          ),
          PopupMenuItem(
            value: 'c',
            child: Row(
              children: [
                const Icon(Icons.description),
                const SizedBox(width: 8),
                Text(tr('Exportar código .c')),
              ],
            ),
          ),
          PopupMenuItem(
            value: 'json',
            child: Row(
              children: [
                const Icon(Icons.data_object, color: Colors.teal),
                const SizedBox(width: 8),
                Text(
                  tr('Exportar proyecto (.json)'),
                  style: const TextStyle(color: Colors.teal),
                ),
              ],
            ),
          ),
          // Opciones de compartir independiente desactivadas:
          // ahora el share se abre automáticamente tras cada exportación.
          // const PopupMenuDivider(),
          // const PopupMenuItem(
          //   value: 'share_img',
          //   child: Row(
          //     children: [
          //       Icon(Icons.share, color: Colors.deepPurple),
          //       SizedBox(width: 8),
          //       Text('Compartir imagen'),
          //     ],
          //   ),
          // ),
          // const PopupMenuItem(
          //   value: 'share_c',
          //   child: Row(
          //     children: [
          //       Icon(Icons.ios_share, color: Colors.deepPurple),
          //       SizedBox(width: 8),
          //       Text('Compartir código .c'),
          //     ],
          //   ),
          // ),
        ],
      ),
    ];
  }

  /// Lienzo del diagrama con todos sus manejadores de gestos.
  Widget _buildCanvas() {
    return FlowDiagramCanvas(
      key: EditorTutorialKeys.canvas,
      nodes: nodes,
      connections: connections,
      selectedNode: selectedNode,
      selectedConnection: selectedConnection,
      panOffset: panOffset,
      scale: currentScale,
      showPageBoundary: _showPageBoundary,
      canvasKey: _canvasKey, // Agregar el GlobalKey
      onPanUpdate: (details) {
        if (!isConnecting) {
          setState(() {
            panOffset += details.delta;
          });
        }
      },
      onScaleStart: (details) {
        // Guardar estado inicial del zoom para cálculo correcto
        _scaleStart = currentScale;
        _focalPointStart = details.localFocalPoint;
        _panOffsetStart = panOffset;
      },
      onScaleUpdate: (details) {
        if (!isConnecting) {
          setState(() {
            // Calcular la nueva escala basada en la escala inicial
            final newScale = (_scaleStart * details.scale)
                .clamp(_minZoomScale, _maxZoomScale)
                .toDouble();

            // Calcular el punto focal en coordenadas del canvas (antes de la transformación)
            // focalPoint = panOffset + focalPointLocal / scale
            final focalPointCanvas =
                (_focalPointStart - _panOffsetStart) / _scaleStart;

            // Calcular el nuevo panOffset para mantener el punto focal en la misma posición
            // Queremos que: focalPointLocal = panOffset + focalPointCanvas * scale
            // Por lo tanto: panOffset = focalPointLocal - focalPointCanvas * scale
            final newPanOffset =
                details.localFocalPoint - focalPointCanvas * newScale;

            currentScale = newScale;
            panOffset = newPanOffset;
          });
        }
      },
      onNodeTap: (node) {
        print('Editor recibió tap en nodo: ${node?.type}');
        setState(() {
          if (node == null) {
            // Si se toca un área vacía, deseleccionamos todo
            if (!isConnecting) {
              print('Deseleccionando nodo');
              selectedNode = null;
              selectedConnection = null;
            }
          } else if (isConnecting && connectionStart != null) {
            // Si estamos en modo conexión y ya tenemos un nodo de origen,
            // este tap es para seleccionar el nodo destino y crear la conexión
            if (connectionStart != node) {
              // Evitar conectar un nodo consigo mismo
              _createConnection(connectionStart!, node);
              // Después de crear la conexión, salimos del modo conexión
              isConnecting = false;
              connectionStart = null;
            } else {
              _showSnackBar(tr('No puedes conectar un nodo consigo mismo'));
            }
          } else {
            // Si no estamos en modo conexión, simplemente seleccionamos el nodo
            print('Seleccionando nodo: ${node.type}');
            selectedNode = node;
            selectedConnection = null; // Deseleccionar cualquier conexión
          }
        });

        // Mostrar indicación visual de que el nodo fue seleccionado
        // if (node != null && !isConnecting) {
        //   String nodeName = "";
        //   switch (node.type) {
        //     case NodeType.start:
        //       nodeName = "Inicio";
        //       break;
        //     case NodeType.end:
        //       nodeName = "Fin";
        //       break;
        //     case NodeType.process:
        //       nodeName = "Proceso";
        //       break;
        //     case NodeType.decision:
        //       nodeName = "Decisión";
        //       break;
        //     case NodeType.loop:
        //       nodeName = "Bucle";
        //       break;
        //     case NodeType.input:
        //       nodeName = "Entrada";
        //       break;
        //     case NodeType.output:
        //       nodeName = "Salida";
        //       break;
        //     case NodeType.variable:
        //       nodeName = "Variable";
        //       break;
        //     case NodeType.connector:
        //       nodeName = "Conector";
        //       break;
        //     case NodeType.comment:
        //       nodeName = "Comentario";
        //       break;
        //     case NodeType.subprocess:
        //       nodeName = "Subproceso";
        //       break;
        //   }
        //   _showSnackBar('Nodo ${nodeName} seleccionado');
        // }
      },
      onNodeLongPress: (node) {
        setState(() {
          // Solo iniciar conexión si no estamos ya en ese modo
          if (!isConnecting) {
            connectionStart = node;
            selectedNode = node;
            isConnecting = true;
            // _showSnackBar('Selecciona otro nodo para conectarlos');
          }
        });
      },
      onNodeDragUpdate: (node, offset) {
        setState(() {
          node.position = offset;
        });
      },
      onNodeDragEnd: (didMove) {
        if (!didMove) return;

        setState(() {
          _hasUnsavedChanges = true;
        });
        _recordHistoryState();
      },
      onConnectionDragEnd: () {
        setState(() {
          _hasUnsavedChanges = true;
        });
        _recordHistoryState();
      },
      onConnectionTap: (connection) {
        // Single-tap: solo seleccionar la conexión (sin abrir diálogo)
        setState(() {
          selectedConnection = connection;
          selectedNode = null;
        });
      },
      onConnectionLongPress: (connection) {
        // Long-press: abrir opciones avanzadas de la conexión
        setState(() {
          selectedConnection = connection;
          selectedNode = null;
        });
        _showConnectionOptionsDialog(connection);
      },
    );
  }

  /// Aviso que se muestra mientras se está creando una conexión.
  Widget _buildConnectingIndicator() {
    return Positioned(
      top: 16,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.8),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            tr('Modo conexión: Toca otro nodo para conectar'),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  /// Barra flotante con las acciones del nodo seleccionado.
  Widget _buildSelectedNodeToolbar() {
    return Positioned(
      bottom: 16 + MediaQuery.of(context).padding.bottom,
      left: 0,
      right: 0,
      child: Center(
        child: Material(
          elevation: 6,
          borderRadius: BorderRadius.circular(28),
          color: Theme.of(context).colorScheme.surface,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Nombre del tipo de nodo
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      _getNodeTypeName(selectedNode!.type),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.7),
                      ),
                    ),
                  ),
                  const SizedBox(
                      width: 4, child: VerticalDivider(thickness: 1)),
                  // Editar nodo
                  IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    tooltip: tr('Editar nodo'),
                    onPressed: () => _editSelectedNode(),
                  ),
                  // Cambiar color
                  IconButton(
                    icon: const Icon(Icons.palette_outlined),
                    tooltip: tr('Cambiar color'),
                    onPressed: () => _showColorPicker(),
                  ),
                  // Crear conexión
                  IconButton(
                    icon: const Icon(Icons.link),
                    tooltip: tr('Crear conexión'),
                    onPressed: () {
                      setState(() {
                        connectionStart = selectedNode;
                        isConnecting = true;
                      });
                    },
                  ),
                  const SizedBox(
                      width: 4, child: VerticalDivider(thickness: 1)),
                  // Eliminar nodo
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    tooltip: tr('Eliminar nodo'),
                    onPressed: () => _deleteSelectedNode(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Barra flotante con las acciones de la conexión seleccionada.
  Widget _buildSelectedConnectionToolbar() {
    return Positioned(
      bottom: 16 + MediaQuery.of(context).padding.bottom,
      left: 0,
      right: 0,
      child: Center(
        child: Material(
          elevation: 4,
          borderRadius: BorderRadius.circular(28),
          color: Theme.of(context).colorScheme.surface,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Etiqueta
                IconButton(
                  icon: const Icon(Icons.label_outline),
                  tooltip: tr('Editar etiqueta'),
                  onPressed: () async {
                    final conn = selectedConnection!;
                    await _editConnectionLabel(conn);
                    setState(() {});
                  },
                ),
                // Tipo (recta / cuadrada)
                IconButton(
                  icon: Icon(selectedConnection!.isLoopBack
                      ? Icons.timeline
                      : Icons.turn_left),
                  tooltip: selectedConnection!.isLoopBack
                      ? tr('Cambiar a recta')
                      : tr('Cambiar a cuadrada'),
                  onPressed: () {
                    _toggleConnectionType(selectedConnection!);
                  },
                ),
                // Más opciones (abre el diálogo completo)
                IconButton(
                  icon: const Icon(Icons.tune),
                  tooltip: tr('Más opciones'),
                  onPressed: () =>
                      _showConnectionOptionsDialog(selectedConnection!),
                ),
                const SizedBox(width: 4, child: VerticalDivider(thickness: 1)),
                // Eliminar
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  tooltip: tr('Eliminar flecha'),
                  onPressed: () {
                    final conn = selectedConnection!;
                    setState(() {
                      selectedConnection = null;
                    });
                    _deleteConnection(conn);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Botones flotantes de zoom, centrado y cancelación de conexión.
  Widget _buildZoomControls() {
    return ListenableBuilder(
      listenable: _tutorialController,
      builder: (context, _) {
        final isToolbarVisible = (!isConnecting &&
            (selectedNode != null || selectedConnection != null));
        final isTutorialVisible = _tutorialController.state.isActive;
        final bottomPadding = isTutorialVisible
            ? 140.0
            : (isToolbarVisible ? _selectionToolbarSpace : 0.0);

        return AnimatedPadding(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.only(bottom: bottomPadding),
          child: Column(
            key: _editorZoomKey,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isConnecting)
                FloatingActionButton(
                  onPressed: () {
                    setState(() {
                      connectionStart = null;
                      isConnecting = false;
                    });
                    // _showSnackBar('Conexión cancelada');
                  },
                  heroTag: 'cancel',
                  mini: true,
                  tooltip: tr('Cancelar conexión'),
                  backgroundColor: Colors.red,
                  child: const Icon(Icons.close),
                ),
              const SizedBox(height: 8),
              FloatingActionButton(
                onPressed: currentScale >= _maxZoomScale
                    ? null
                    : () => _zoomCanvas(zoomIn: true),
                heroTag: 'zoom_in',
                mini: true,
                tooltip: tr('Acercar (+)'),
                child: const Icon(Icons.zoom_in),
              ),
              const SizedBox(height: 8),
              FloatingActionButton(
                onPressed: currentScale <= _minZoomScale
                    ? null
                    : () => _zoomCanvas(zoomIn: false),
                heroTag: 'zoom_out',
                mini: true,
                tooltip: tr('Alejar (-)'),
                child: const Icon(Icons.zoom_out),
              ),
              const SizedBox(height: 8),
              FloatingActionButton(
                onPressed: _fitDiagram,
                heroTag: 'center',
                tooltip: tr('Centrar diagrama'),
                child: const Icon(Icons.center_focus_strong),
              ),
            ],
          ),
        );
      },
    );
  }
}
