part of '../editor_screen.dart';

/// Operaciones sobre nodos: agregar, editar, colorear, eliminar y zoom del lienzo.
mixin _EditorNodesMixin
    on _EditorScreenStateBase, _EditorHistoryMixin, _EditorConnectionsMixin {
  void _zoomCanvas({required bool zoomIn}) {
    if (isConnecting) return;

    final renderObject = _canvasKey.currentContext?.findRenderObject();
    if (renderObject is! RenderBox) return;

    final focalPointLocal = renderObject.size.center(Offset.zero);
    final targetScale =
        zoomIn ? (currentScale + _zoomStep) : (currentScale - _zoomStep);
    final newScale = targetScale.clamp(_minZoomScale, _maxZoomScale).toDouble();

    if ((newScale - currentScale).abs() < 0.0001) return;

    setState(() {
      // Mantener fijo el centro visible del canvas al aplicar zoom por botón.
      final focalPointCanvas = (focalPointLocal - panOffset) / currentScale;
      panOffset = focalPointLocal - focalPointCanvas * newScale;
      currentScale = newScale;
    });
  }

  void _addNode(NodeType nodeType, {bool autoSelect = true}) {
    final node = DiagramNode(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: nodeType,
      position: Offset(
        (MediaQuery.of(context).size.width / 2 - panOffset.dx) / currentScale,
        (MediaQuery.of(context).size.height / 2 - panOffset.dy) / currentScale,
      ),
    );

    setState(() {
      nodes.add(node);
      if (autoSelect) {
        selectedNode = node;
      }
      _hasUnsavedChanges = true;
    });
    _recordHistoryState();

    // Registrar métrica de creación de nodo
    _metricsService.trackUserAction(
      action: 'diagrama_creado',
      category: 'editor',
      metadata: {'node_type': nodeType.toString()},
    );

    // Mostrar diálogo para editar el nodo recién creado
    _editSelectedNode();
  }

  Future<void> _editSelectedNode() async {
    if (selectedNode == null) return;

    final dynamic result = await showDialog<dynamic>(
      context: context,
      builder: (context) => NodeEditorDialog(
        node: selectedNode!,
        // Si el diagrama ya tiene inicio, lo normal es que falte el fin.
        newTerminalRole: nodes.any((node) =>
                node != selectedNode && TerminalInfo.of(node).isMainStart)
            ? TerminalRole.end
            : TerminalRole.start,
      ),
    );

    if (result != null) {
      setState(() {
        // Si el resultado es un NodeDialogResult (condición de bucle o switch)
        if (result is NodeDialogResult) {
          selectedNode!.text = result.text;

          // Si se debe generar la estructura de bucle
          if (result.generateLoopStructure) {
            _generateLoopStructure(
              selectedNode!,
              result.loopVariable ?? '',
              result.loopLimit ?? '',
              result.loopCondition ?? '<',
            );
          }

          // Si se debe generar la estructura de switch-case
          if (result.generateSwitchStructure) {
            _generateSwitchStructure(
              selectedNode!,
              result.switchVariable ?? '',
              result.switchCases ?? [],
              result.hasDefaultCase,
            );
          }
        } else if (result is String) {
          // Si es solo un String, actualizar el texto normalmente
          selectedNode!.text = result;
        }
        _hasUnsavedChanges = true;
      });
      _recordHistoryState();
    }
  }

  Future<void> _showColorPicker() async {
    if (selectedNode == null) return;

    final List<Color> predefinedColors = [
      Colors.blue,
      Colors.red,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.teal,
      Colors.pink,
      Colors.indigo,
      Colors.brown,
      Colors.blueGrey,
    ];

    final Color? pickedColor = await showDialog<Color>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Elegir color'),
        content: Wrap(
          spacing: 8.0,
          runSpacing: 8.0,
          children: predefinedColors.map((color) {
            return GestureDetector(
              onTap: () => Navigator.of(context).pop(color),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.grey.shade300, width: 1),
                ),
              ),
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(Colors.transparent),
            child: const Text('Por defecto'),
          ),
        ],
      ),
    );

    if (pickedColor != null && mounted) {
      setState(() {
        if (pickedColor == Colors.transparent) {
          selectedNode!.metadata.remove('customColor');
        } else {
          selectedNode!.metadata['customColor'] = pickedColor.value;
        }
        _hasUnsavedChanges = true;
      });
      _recordHistoryState();
    }
  }

  /// Genera automáticamente la estructura básica de un bucle while
  ///
  /// Crea:
  /// 1. Nodo de decisión (rombo) - ya existe, es el selectedNode
  /// 2. Nodo de proceso (rectángulo) - cuerpo del bucle
  /// 3. Conexiones:
  ///    - Decisión -> Proceso (etiqueta "Verdadero" o "Sí")
  ///    - Proceso -> Decisión (flecha de retorno)
  void _generateLoopStructure(
    DiagramNode decisionNode,
    String loopVariable,
    String loopLimit,
    String condition,
  ) {
    // Calcular posición para el nodo de proceso (debajo del nodo de decisión)
    final processPosition = Offset(
      decisionNode.position.dx,
      decisionNode.position.dy + 150, // 150 píxeles debajo
    );

    // Crear el nodo de proceso (cuerpo del bucle)
    final processNode = DiagramNode(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: NodeType.process,
      position: processPosition,
      text: 'Cuerpo del bucle\n// Incrementar $loopVariable',
    );

    // Agregar el nodo de proceso
    nodes.add(processNode);

    // Crear conexión: Decisión -> Proceso (cuando la condición es verdadera)
    final trueConnection = Connection(
      source: decisionNode,
      target: processNode,
      label: 'Verdadero',
    );

    // Crear conexión: Proceso -> Decisión (retorno al inicio del bucle)
    final loopBackConnection = Connection(
      source: processNode,
      target: decisionNode,
      label: '',
      isLoopBack:
          true, // Marcar como conexión de retorno para dibujar en forma cuadrada
    );

    // Agregar las conexiones
    connections.add(trueConnection);
    connections.add(loopBackConnection);

    // Mostrar mensaje informativo
    // _showSnackBar(
    //   'Estructura de bucle creada. Conecta la salida "Falso" para continuar el flujo.',
    // );
  }

  /// Genera automáticamente la estructura básica de switch-case
  ///
  /// Transforma el nodo de decisión en un nodo de proceso que representa
  /// la expresión del switch, y crea múltiples nodos de decisión (rombos)
  /// conectados para representar cada caso.
  ///
  /// Estructura generada:
  /// 1. Nodo de proceso (rectángulo) - expresión switch(variable)
  /// 2. Múltiples nodos de decisión (rombos) - uno por cada caso
  /// 3. Conexiones desde el proceso a cada rombo case
  void _generateSwitchStructure(
    DiagramNode originalNode,
    String switchVariable,
    List<SwitchCaseData> switchCases,
    bool hasDefaultCase,
  ) {
    // Guardar la posición del nodo original
    final originalPosition = originalNode.position;

    // Crear un nuevo nodo de proceso para reemplazar el nodo de decisión original
    final processNode = DiagramNode(
      id: originalNode.id, // Mantener el mismo ID
      type: NodeType.process,
      position: originalPosition,
      text: 'switch($switchVariable)',
    );

    // Remover el nodo original y agregar el nuevo nodo de proceso
    nodes.remove(originalNode);
    nodes.add(processNode);

    // También necesitamos actualizar todas las conexiones que apuntaban al nodo original
    for (final connection in connections) {
      if (connection.source == originalNode) {
        // Reemplazar la referencia en la conexión
        final newConnection = Connection(
          source: processNode,
          target: connection.target,
          label: connection.label,
          isLoopBack: connection.isLoopBack,
        );
        connections.remove(connection);
        connections.add(newConnection);
      }
      if (connection.target == originalNode) {
        final newConnection = Connection(
          source: connection.source,
          target: processNode,
          label: connection.label,
          isLoopBack: connection.isLoopBack,
        );
        connections.remove(connection);
        connections.add(newConnection);
      }
    }

    // Actualizar selectedNode para que apunte al nuevo nodo
    selectedNode = processNode;

    // Espaciado entre nodos de caso
    const double horizontalSpacing = 180.0;
    const double verticalOffset = 150.0;

    // Calcular la posición inicial para centrar los casos
    final double totalWidth = (switchCases.length - 1) * horizontalSpacing;
    final double startX = originalPosition.dx - (totalWidth / 2);

    // Crear un nodo de decisión (rombo) para cada caso
    for (int i = 0; i < switchCases.length; i++) {
      final caseData = switchCases[i];

      // Calcular posición del rombo (distribuidos horizontalmente)
      final casePosition = Offset(
        startX + (i * horizontalSpacing),
        originalPosition.dy + verticalOffset,
      );

      // Crear nodo de decisión para el caso
      final caseNode = DiagramNode(
        id: '${DateTime.now().millisecondsSinceEpoch}_case_$i',
        type: NodeType.decision,
        position: casePosition,
        text: caseData.label.isNotEmpty
            ? caseData.label
            : 'case ${caseData.value}',
      );

      // Agregar el nodo de caso
      nodes.add(caseNode);

      // Crear conexión desde el nodo switch al nodo case
      final caseConnection = Connection(
        source: processNode,
        target: caseNode,
        label: 'case ${caseData.value}',
      );

      connections.add(caseConnection);
    }

    // Si hay caso default, crear un nodo adicional
    if (hasDefaultCase) {
      final defaultPosition = Offset(
        startX + (switchCases.length * horizontalSpacing),
        originalPosition.dy + verticalOffset,
      );

      final defaultNode = DiagramNode(
        id: '${DateTime.now().millisecondsSinceEpoch}_default',
        type: NodeType.decision,
        position: defaultPosition,
        text: 'default',
      );

      nodes.add(defaultNode);

      final defaultConnection = Connection(
        source: processNode,
        target: defaultNode,
        label: 'default',
      );

      connections.add(defaultConnection);
    }
  }

  void _deleteSelectedNode() {
    if (selectedNode == null) return;

    // Eliminar también todas las conexiones relacionadas con este nodo
    setState(() {
      connections.removeWhere(
        (connection) =>
            connection.source == selectedNode ||
            connection.target == selectedNode,
      );

      nodes.remove(selectedNode);
      selectedNode = null;
      _hasUnsavedChanges = true;
    });
    _recordHistoryState();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Métodos del tutorial automático
  // ─────────────────────────────────────────────────────────────────────────

  /// Agrega un nodo con ID fijo para que el script pueda referenciarlo.
  Future<void> _addTutorialNode({
    required AutoTutorialNodeType type,
    required String nodeId,
    required Offset position,
    String? content,
  }) async {
    final nodeType = _mapAutoNodeType(type);
    final text = content ?? _defaultTextForAutoType(type);
    final node = DiagramNode(
      id: nodeId,
      type: nodeType,
      position: position,
      text: text,
    );
    setState(() {
      nodes.add(node);
      _hasUnsavedChanges = true;
    });
    _recordHistoryState();
  }

  /// Crea una conexión buscando los nodos por sus IDs.
  Future<void> _createConnectionByIds({
    required String sourceId,
    required String targetId,
  }) async {
    final source = nodes.where((n) => n.id == sourceId).firstOrNull;
    final target = nodes.where((n) => n.id == targetId).firstOrNull;
    if (source == null || target == null) return;
    _createConnection(source, target);
  }

  /// Mapea AutoTutorialNodeType al NodeType de la app.
  NodeType _mapAutoNodeType(AutoTutorialNodeType type) {
    switch (type) {
      case AutoTutorialNodeType.start:
      case AutoTutorialNodeType.end:
        return NodeType.terminal;
      case AutoTutorialNodeType.process:
        return NodeType.process;
      case AutoTutorialNodeType.decision:
        return NodeType.decision;
      case AutoTutorialNodeType.dataInput:
      case AutoTutorialNodeType.dataOutput:
        return NodeType.data;
    }
  }

  /// Texto por defecto cuando el script no especifica content.
  String _defaultTextForAutoType(AutoTutorialNodeType type) {
    switch (type) {
      case AutoTutorialNodeType.start:
        return 'Inicio';
      case AutoTutorialNodeType.end:
        return 'Fin';
      case AutoTutorialNodeType.process:
        return 'Proceso';
      case AutoTutorialNodeType.decision:
        return 'Condición';
      case AutoTutorialNodeType.dataInput:
        return 'Entrada';
      case AutoTutorialNodeType.dataOutput:
        return 'Salida';
    }
  }
}
