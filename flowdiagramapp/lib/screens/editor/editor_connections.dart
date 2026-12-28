part of '../editor_screen.dart';

/// Creación, validación y edición de conexiones entre nodos.
mixin _EditorConnectionsMixin on _EditorScreenStateBase, _EditorHistoryMixin {
  void _createConnection(DiagramNode source, DiagramNode target) {
    // No crear conexión si es el mismo nodo
    if (source == target) {
      connectionStart = null;
      isConnecting = false;
      return;
    }

    // Verificar que la conexión sea válida según el tipo de nodo
    if (_isValidConnection(source, target)) {
      // Detectar automáticamente si esta conexión debe ser de tipo cuadrada
      // (conexión de retorno a un nodo de decisión)
      bool shouldBeLoopBack = _isReturnToDecisionNode(source, target);

      // Establecer etiqueta predeterminada según el tipo de nodo
      String defaultLabel = '';

      // Si el nodo fuente es una decisión, mostrar diálogo para elegir etiqueta
      if (source.type == NodeType.decision) {
        _showConnectionLabelDialog(source, target,
            isLoopBack: shouldBeLoopBack);
      } else {
        final connection = Connection(
          source: source,
          target: target,
          label: defaultLabel,
          isLoopBack: shouldBeLoopBack,
        );
        setState(() {
          connections.add(connection);
          _hasUnsavedChanges = true;
          connectionStart = null;
          isConnecting = false;
        });
        _recordHistoryState();

        // if (shouldBeLoopBack) {
        //   _showSnackBar(
        //       'Conexión creada (flecha cuadrada detectada automáticamente)');
        // } else {
        //   _showSnackBar('Conexión creada');
        // }
      }
    } else {
      setState(() {
        connectionStart = null;
        isConnecting = false;
      });
    }
  }

  /// Une un extremo de [connection] con [node] por su lado [anchor], con las
  /// mismas reglas que al crear una flecha. Si no es válido, no cambia nada.
  void _reconnectEndpoint(
    Connection connection,
    DiagramNode node, {
    required bool isSource,
    required ConnectionAnchor anchor,
  }) {
    final source = isSource ? node : connection.source;
    final target = isSource ? connection.target : node;
    if (connections.any((c) => c.source == source && c.target == target)) {
      _showSnackBar(tr('Ya hay una flecha entre esos dos nodos'));
      return;
    }
    if (!_isValidConnection(source, target)) return;

    // Las conexiones no pueden cambiar de nodos: se reemplaza por otra igual.
    final moved = connection.between(source, target)
      ..moveEndpoint(anchor, isSource: isSource);
    if (isSource) moved.label = _labelFrom(source, connection);

    setState(() {
      final index = connections.indexOf(connection);
      connections.removeAt(index);
      if (moved.isLoopBack) {
        moved.isLoopBack = _isReturnToDecisionNode(source, target);
      }
      if (!moved.isLoopBack) {
        routeAround(moved, nodes, connections, keepsSource: isSource);
      }
      connections.insert(index, moved);
      selectedConnection = moved;
      _hasUnsavedChanges = true;
    });
    _recordHistoryState();
  }

  /// Etiqueta de [connection] si saliera de [source].
  ///
  /// Una decisión necesita saber cuál de sus dos ramas es; en los nodos con una
  /// sola salida, "Sí" y "No" no significan nada.
  String _labelFrom(DiagramNode source, Connection connection) {
    final label = connection.label;
    final isYes = FlowKeywords.isYesLabel(label);
    final isNo = FlowKeywords.isNoLabel(label);
    if (source.type != NodeType.decision) {
      final hasBranches = source.type == NodeType.preparation ||
          source.type == NodeType.loopLimit;
      return (isYes || isNo) && !hasBranches ? '' : label;
    }

    final others = [
      for (final c in connections)
        if (c.source == source && c != connection) c.label,
    ];
    final hasYes = others.any(FlowKeywords.isYesLabel);
    final hasNo = others.any(FlowKeywords.isNoLabel);
    final isFree = isYes ? !hasYes : (isNo ? !hasNo : label.isNotEmpty);
    if (isFree || (hasYes && hasNo)) return label;
    final words = DiagramLanguageService().words;
    return hasYes ? words.falseLabel : words.trueLabel;
  }

  // Detectar si una conexión crea un ciclo (back-edge) en el grafo.
  // Detecta conexiones de retorno para ciclos while, do-while, etc.
  // Si ya existe un camino del target al source, crear esta conexión
  // formaría un ciclo, indicando que es una conexión de retorno (loopback).
  bool _isReturnToDecisionNode(DiagramNode source, DiagramNode target) {
    // Verificar si ya existe una ruta del target al source
    // Si existe, esta conexión crearía un ciclo (es un back-edge)
    return _hasPathBetweenNodes(target, source, {});
  }

  // Verificar si hay un camino entre dos nodos
  bool _hasPathBetweenNodes(
    DiagramNode from,
    DiagramNode to,
    Set<String> visited,
  ) {
    if (from.id == to.id) return true;
    if (visited.contains(from.id)) return false;

    visited.add(from.id);

    final outConnections =
        connections.where((conn) => conn.source.id == from.id).toList();

    for (final conn in outConnections) {
      if (_hasPathBetweenNodes(conn.target, to, visited)) {
        return true;
      }
    }

    return false;
  }

  // Diálogo para editar la etiqueta de una conexión
  Future<void> _showConnectionLabelDialog(
    DiagramNode source,
    DiagramNode target, {
    bool isLoopBack = false,
  }) async {
    final TextEditingController labelController = TextEditingController();
    final words = DiagramLanguageService().words;

    // Establecer etiqueta predeterminada para nodos de decisión
    if (source.type == NodeType.decision) {
      // Verificar si ya hay otras conexiones desde este nodo de decisión
      final existingConnections =
          connections.where((c) => c.source == source).toList();
      if (existingConnections.isEmpty) {
        // Primera conexión, sugerimos la rama verdadera
        labelController.text = words.trueLabel;
      } else if (existingConnections.length == 1) {
        // Segunda conexión, sugerimos la rama falsa
        labelController.text = words.falseLabel;
      }
    }

    final String? label = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr('Etiqueta de conexión')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: labelController,
              decoration: InputDecoration(
                labelText: tr('Etiqueta'),
                hintText: tr(
                    'ej: {0}, {1}, '
                    '{2}, {3}',
                    [
                      words.trueLabel,
                      words.falseLabel,
                      words.yesLabel,
                      words.noLabel
                    ]),
              ),
              autofocus: true,
            ),
            if (isLoopBack)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline,
                        size: 20, color: Colors.blue),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        tr('Esta conexión se dibujará con flecha cuadrada (retorno de bucle)'),
                        style:
                            const TextStyle(fontSize: 12, color: Colors.blue),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(null),
            child: Text(tr('Cancelar')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(labelController.text),
            child: Text(tr('Guardar')),
          ),
        ],
      ),
    );

    if (label != null) {
      final connection = Connection(
        source: source,
        target: target,
        label: label,
        isLoopBack: isLoopBack,
      );
      setState(() {
        connections.add(connection);
        _hasUnsavedChanges = true;
        connectionStart = null;
        isConnecting = false;
      });
      _recordHistoryState();

      // if (isLoopBack) {
      //   _showSnackBar(
      //       'Conexión creada con flecha cuadrada y etiqueta "$label"');
      // } else {
      //   _showSnackBar('Conexión creada con etiqueta "$label"');
      // }
    } else {
      // Si se canceló el diálogo, cancelar la creación de la conexión
      setState(() {
        connectionStart = null;
        isConnecting = false;
      });
    }
  }

  // Método para eliminar una conexión seleccionada
  void _deleteConnection(Connection connection) {
    setState(() {
      connections.remove(connection);
      _hasUnsavedChanges = true;
    });
    _recordHistoryState();
    // _showSnackBar('Conexión eliminada');
  }

  // Mostrar menú de opciones para una conexión
  Future<void> _showConnectionOptionsDialog(Connection connection) async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr('Opciones de Conexión')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr('Origen: {0}', [_getNodeTypeName(connection.source.type)]),
              style: const TextStyle(fontSize: 14),
            ),
            Text(
              tr('Destino: {0}', [_getNodeTypeName(connection.target.type)]),
              style: const TextStyle(fontSize: 14),
            ),
            if (connection.label.isNotEmpty)
              Text(
                tr('Etiqueta: "{0}"', [
                  DiagramText.ofLabel(
                      connection.label, DiagramLanguageService().language)
                ]),
                style: const TextStyle(fontSize: 14),
              ),
            const SizedBox(height: 8),
            Text(
              tr('Tipo: {0}', [
                connection.isLoopBack
                    ? tr('Flecha cuadrada')
                    : tr('Flecha recta')
              ]),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              tr('Salida: {0}', [_getAnchorName(connection.sourceAnchor)]),
              style: const TextStyle(fontSize: 14),
            ),
            Text(
              tr('Entrada: {0}', [_getAnchorName(connection.targetAnchor)]),
              style: const TextStyle(fontSize: 14),
            ),
          ],
        ),
        actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                onPressed: () => Navigator.of(context).pop('rotate_source'),
                icon: const Icon(Icons.rotate_left),
                tooltip: tr('Rotar punto de salida'),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop('rotate_target'),
                icon: const Icon(Icons.rotate_right),
                tooltip: tr('Rotar punto de entrada'),
              ),
            ],
          ),
          TextButton.icon(
            onPressed: () => Navigator.of(context).pop('edit_label'),
            icon: const Icon(Icons.label),
            label: Text(tr('Etiqueta')),
          ),
          TextButton.icon(
            onPressed: () => Navigator.of(context).pop('toggle_type'),
            icon:
                Icon(connection.isLoopBack ? Icons.timeline : Icons.turn_left),
            label: Text(
              connection.isLoopBack ? tr('Recta') : tr('Cuadrada'),
            ),
          ),
          TextButton.icon(
            onPressed: () => Navigator.of(context).pop('delete'),
            icon: const Icon(Icons.delete, color: Colors.red),
            label:
                Text(tr('Eliminar'), style: const TextStyle(color: Colors.red)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop('cancel'),
            child: Text(tr('Cancelar')),
          ),
        ],
      ),
    );

    if (result != null && mounted) {
      switch (result) {
        case 'edit_label':
          await _editConnectionLabel(connection);
          break;
        case 'toggle_type':
          _toggleConnectionType(connection);
          break;
        case 'rotate_source':
          setState(() {
            connection.sourceAnchor = _getNextAnchor(connection.sourceAnchor);
            _hasUnsavedChanges = true;
          });
          _recordHistoryState();
          _showConnectionOptionsDialog(connection);
          break;
        case 'rotate_target':
          setState(() {
            connection.targetAnchor = _getNextAnchor(connection.targetAnchor);
            _hasUnsavedChanges = true;
          });
          _recordHistoryState();
          _showConnectionOptionsDialog(connection);
          break;
        case 'delete':
          _deleteConnection(connection);
          break;
        case 'cancel':
          // No hacer nada
          break;
      }
    }
  }

  ConnectionAnchor _getNextAnchor(ConnectionAnchor current) {
    switch (current) {
      case ConnectionAnchor.auto:
        return ConnectionAnchor.top;
      case ConnectionAnchor.top:
        return ConnectionAnchor.right;
      case ConnectionAnchor.right:
        return ConnectionAnchor.bottom;
      case ConnectionAnchor.bottom:
        return ConnectionAnchor.left;
      case ConnectionAnchor.left:
        return ConnectionAnchor.auto;
    }
  }

  String _getAnchorName(ConnectionAnchor anchor) {
    switch (anchor) {
      case ConnectionAnchor.auto:
        return 'Auto';
      case ConnectionAnchor.top:
        return tr('Arriba');
      case ConnectionAnchor.bottom:
        return tr('Abajo');
      case ConnectionAnchor.left:
        return tr('Izquierda');
      case ConnectionAnchor.right:
        return tr('Derecha');
    }
  }

  // Editar etiqueta de una conexión existente
  Future<void> _editConnectionLabel(Connection connection) async {
    final words = DiagramLanguageService().words;
    final TextEditingController labelController = TextEditingController(
      text: DiagramText.ofLabel(
          connection.label, DiagramLanguageService().language),
    );

    final String? newLabel = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr('Editar Etiqueta')),
        content: TextField(
          controller: labelController,
          decoration: InputDecoration(
            labelText: tr('Etiqueta'),
            hintText: tr(
                'ej: {0}, {1}, '
                '{2}, {3}',
                [
                  words.yesLabel,
                  words.noLabel,
                  words.trueLabel,
                  words.falseLabel
                ]),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(null),
            child: Text(tr('Cancelar')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(labelController.text),
            child: Text(tr('Guardar')),
          ),
        ],
      ),
    );

    if (newLabel != null) {
      setState(() {
        connection.label = newLabel;
        _hasUnsavedChanges = true;
      });
      _recordHistoryState();
      // _showSnackBar('Etiqueta actualizada');
    }
  }

  // Cambiar tipo de conexión entre recta y cuadrada
  void _toggleConnectionType(Connection connection) {
    setState(() {
      connection.isLoopBack = !connection.isLoopBack;
      _hasUnsavedChanges = true;
    });
    _recordHistoryState();
    // _showSnackBar(
    //   connection.isLoopBack
    //       ? 'Conexión cambiada a flecha cuadrada'
    //       : 'Conexión cambiada a flecha recta',
    // );
  }

  bool _isValidConnection(DiagramNode source, DiagramNode target) {
    // Un nodo terminal de fin no puede tener salidas
    if (TerminalInfo.of(source).isEnd) {
      _showSnackBar(
          tr('Un nodo terminal de fin no puede tener conexiones de salida'));
      return false;
    }

    // Un nodo terminal de inicio no puede tener entradas
    if (TerminalInfo.of(target).isStart) {
      _showSnackBar(tr(
          'Un nodo terminal de inicio no puede tener conexiones de entrada'));
      return false;
    }

    // Evitar conexiones duplicadas
    bool isDuplicate = connections.any(
      (conn) => conn.source == source && conn.target == target,
    );

    if (isDuplicate) {
      // _showSnackBar('Esta conexión ya existe');
      return false;
    }

    // Si pasó todas las validaciones, la conexión es válida
    return true;
  }
}
