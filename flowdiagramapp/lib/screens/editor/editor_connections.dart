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
      if (_hasPathBetweenNodes(conn.target, to, Set.from(visited))) {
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

    // Establecer etiqueta predeterminada para nodos de decisión
    if (source.type == NodeType.decision) {
      // Verificar si ya hay otras conexiones desde este nodo de decisión
      final existingConnections =
          connections.where((c) => c.source == source).toList();
      if (existingConnections.isEmpty) {
        // Primera conexión, sugerimos "Verdadero" como etiqueta
        labelController.text = "Verdadero";
      } else if (existingConnections.length == 1) {
        // Segunda conexión, sugerimos "Falso" como etiqueta
        labelController.text = "Falso";
      }
    }

    final String? label = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Etiqueta de conexión'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: labelController,
              decoration: const InputDecoration(
                labelText: 'Etiqueta',
                hintText: 'ej: Verdadero, Falso, Sí, No',
              ),
              autofocus: true,
            ),
            if (isLoopBack)
              const Padding(
                padding: EdgeInsets.only(top: 12),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, size: 20, color: Colors.blue),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Esta conexión se dibujará con flecha cuadrada (retorno de bucle)',
                        style: TextStyle(fontSize: 12, color: Colors.blue),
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
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(labelController.text),
            child: const Text('Guardar'),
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
        title: const Text('Opciones de Conexión'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Origen: ${_getNodeTypeName(connection.source.type)}',
              style: const TextStyle(fontSize: 14),
            ),
            Text(
              'Destino: ${_getNodeTypeName(connection.target.type)}',
              style: const TextStyle(fontSize: 14),
            ),
            if (connection.label.isNotEmpty)
              Text(
                'Etiqueta: "${connection.label}"',
                style: const TextStyle(fontSize: 14),
              ),
            const SizedBox(height: 8),
            Text(
              'Tipo: ${connection.isLoopBack ? "Flecha Cuadrada" : "Flecha Recta"}',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Salida: ${_getAnchorName(connection.sourceAnchor)}',
              style: const TextStyle(fontSize: 14),
            ),
            Text(
              'Entrada: ${_getAnchorName(connection.targetAnchor)}',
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
                tooltip: 'Rotar punto de salida',
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop('rotate_target'),
                icon: const Icon(Icons.rotate_right),
                tooltip: 'Rotar punto de entrada',
              ),
            ],
          ),
          TextButton.icon(
            onPressed: () => Navigator.of(context).pop('edit_label'),
            icon: const Icon(Icons.label),
            label: const Text('Etiqueta'),
          ),
          TextButton.icon(
            onPressed: () => Navigator.of(context).pop('toggle_type'),
            icon:
                Icon(connection.isLoopBack ? Icons.timeline : Icons.turn_left),
            label: Text(
              connection.isLoopBack ? 'Recta' : 'Cuadrada',
            ),
          ),
          TextButton.icon(
            onPressed: () => Navigator.of(context).pop('delete'),
            icon: const Icon(Icons.delete, color: Colors.red),
            label: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop('cancel'),
            child: const Text('Cancelar'),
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
        return 'Arriba';
      case ConnectionAnchor.bottom:
        return 'Abajo';
      case ConnectionAnchor.left:
        return 'Izquierda';
      case ConnectionAnchor.right:
        return 'Derecha';
    }
  }

  // Editar etiqueta de una conexión existente
  Future<void> _editConnectionLabel(Connection connection) async {
    final TextEditingController labelController =
        TextEditingController(text: connection.label);

    final String? newLabel = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar Etiqueta'),
        content: TextField(
          controller: labelController,
          decoration: const InputDecoration(
            labelText: 'Etiqueta',
            hintText: 'ej: Sí, No, Verdadero, Falso',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(null),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(labelController.text),
            child: const Text('Guardar'),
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
    final sourceIsEnd = source.type == NodeType.terminal &&
        (source.text.toLowerCase().contains('fin') ||
            source.text.toLowerCase().contains('end') ||
            source.text.toLowerCase().contains('terminar'));

    if (sourceIsEnd) {
      _showSnackBar(
          'Un nodo terminal de fin no puede tener conexiones de salida');
      return false;
    }

    // Un nodo terminal de inicio no puede tener entradas
    final targetIsStart = target.type == NodeType.terminal &&
        (target.text.toLowerCase().contains('inicio') ||
            target.text.toLowerCase().contains('start') ||
            target.text.isEmpty);

    if (targetIsStart) {
      _showSnackBar(
          'Un nodo terminal de inicio no puede tener conexiones de entrada');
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
