part of '../editor_screen.dart';

/// Operaciones sobre nodos: agregar, editar, colorear, eliminar y zoom del lienzo.
mixin _EditorNodesMixin
    on _EditorScreenStateBase, _EditorHistoryMixin, _EditorConnectionsMixin {
  /// Si abajo está la barra de lo seleccionado o el aviso de conexión.
  bool get _hasBottomBar =>
      isConnecting || selectedNode != null || selectedConnection != null;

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

  /// Acomoda la vista para que se vea el diagrama.
  void _fitDiagram() {
    final canvas = _canvasKey.currentContext?.size;
    if (canvas == null) return;

    // El lienzo sigue por debajo de la barra de navegación del teléfono.
    final hidden = MediaQuery.of(context).padding.bottom;
    final size = Size(canvas.width, canvas.height - hidden);
    final controls = _controlsOver(size, withToolbar: _hasBottomBar);
    final view = DiagramView.fit(
      nodes,
      Size(size.width, controls.bottom),
      minScale: _minZoomScale,
      buttons: controls.buttons,
    );
    setState(() {
      panOffset = view.pan;
      currentScale = view.scale;
    });
  }

  /// Acomoda todo el diagrama igual que las plantillas. Se puede deshacer.
  void _tidyDiagram() {
    final date = DateTime.now();
    final current = SavedDiagram(
      name: '',
      createdAt: date,
      updatedAt: date,
      nodes: nodes,
      connections: connections,
    );
    final tidy = DiagramLayout.tryTidy(current, textsOf: (node) {
      return [
        for (final language in FlowLanguage.values)
          DiagramText.ofNode(node, language),
      ];
    });
    if (tidy == null) {
      _showSnackBar(tr('Este diagrama no se pudo ordenar'));
      return;
    }

    // Las flechas entre partes separadas pueden quedar sobre algún nodo.
    for (final connection in tidy.connections) {
      if (connectionCrossings(connection, tidy.nodes) > 0) {
        routeAround(connection, tidy.nodes, tidy.connections,
            keepsSource: true);
      }
    }

    final before = current.toMap();
    final after = tidy.toMap();
    final isSame = ['nodes_data', 'connections_data']
        .every((key) => before[key] == after[key]);
    if (!isSame) {
      setState(() {
        nodes
          ..clear()
          ..addAll(tidy.nodes);
        connections
          ..clear()
          ..addAll(tidy.connections);
        selectedNode = null;
        selectedConnection = null;
        _hasUnsavedChanges = true;
      });
      _recordHistoryState();
    }
    _fitDiagramAfterLayout();
  }

  /// Igual que [_fitDiagram], cuando el lienzo ya tenga su tamaño nuevo.
  void _fitDiagramAfterLayout() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _fitDiagram();
    });
  }

  /// Tamaño visible del lienzo, sin contar la barra de navegación. El teclado
  /// no se descuenta: ya se está cerrando cuando se agrega un nodo.
  Size? get _visibleCanvasSize {
    final canvas = _canvasKey.currentContext?.size;
    if (canvas == null) return null;
    final media = MediaQuery.of(context);
    return Size(
      canvas.width,
      canvas.height + media.viewInsets.bottom - media.viewPadding.bottom,
    );
  }

  /// Zona que ocupan los botones de zoom en un lienzo de tamaño [canvas], y
  /// hasta dónde se ve el diagrama. Los botones suben cuando está la barra del
  /// nodo o la flecha seleccionada.
  ({Rect buttons, double bottom}) _controlsOver(Size canvas,
      {required bool withToolbar}) {
    const margin = kFloatingActionButtonMargin;
    final bottom = canvas.height - (withToolbar ? _selectionToolbarSpace : 0);
    final size = _editorZoomKey.currentContext?.size ?? Size.zero;
    final corner = Offset(
        canvas.width - margin - size.width, bottom - margin - size.height);
    return (buttons: corner & size, bottom: bottom);
  }

  /// Coloca los nodos que no estaban en [before] donde no pisen a ninguno y
  /// mueve la vista para que se vean. Si [continuing], van a continuación del
  /// nodo seleccionado; si no, lo más cerca posible de donde ya están.
  void _placeNewNodes(List<DiagramNode> before, {bool continuing = true}) {
    final known = {for (final node in before) node.id};
    final added = nodes.where((node) => !known.contains(node.id)).toList();
    if (added.isEmpty) return;

    final view = DiagramView(panOffset, currentScale);
    final canvas = _visibleCanvasSize;
    if (continuing && canvas != null) {
      final visible = view.visibleRect(canvas);
      NodePlacement.place(
        added,
        existing: before,
        anchor: NodePlacement.anchorIn(visible, before, selected: selectedNode),
        visible: visible,
      );
    } else {
      NodePlacement.avoidOverlap(
          added, nodes.where((node) => known.contains(node.id)));
    }
    if (canvas == null) return;

    // Lo nuevo queda seleccionado, así que aparecerá su barra.
    final controls = _controlsOver(canvas, withToolbar: true);
    final shown = view.reveal(
      NodePlacement.boundsOf(added),
      canvas: canvas,
      buttons: controls.buttons,
      bottom: controls.bottom,
    );
    panOffset = shown.pan;
    currentScale = shown.scale;
  }

  Future<void> _addNode(NodeType nodeType, {bool autoSelect = true}) async {
    final node = DiagramNode(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: nodeType,
      position: Offset.zero, // Se coloca al agregarlo
    );

    if (!await _addNewNode(node, select: autoSelect)) return;

    // Registrar métrica de creación de nodo
    _metricsService.trackUserAction(
      action: 'diagrama_creado',
      category: 'editor',
      metadata: {'node_type': nodeType.toString()},
    );
  }

  /// Muestra el diálogo de un nodo nuevo y lo agrega al diagrama solo si se
  /// guarda. Devuelve si se agregó.
  Future<bool> _addNewNode(DiagramNode node, {bool select = true}) async {
    final result = await _showNodeDialog(node);
    if (result == null || !mounted) return false;

    setState(() {
      final before = nodes.toList();
      final previous = selectedNode;
      nodes.add(node);
      _applyNodeDialogResult(node, result);
      // Un switch reemplaza el nodo por otro con el mismo id.
      final added = nodes.firstWhere((other) => other.id == node.id);
      selectedNode = previous;
      _placeNewNodes(before);
      if (select) {
        selectedNode = added;
        selectedConnection = null;
      }
      _hasUnsavedChanges = true;
    });
    _recordHistoryState();
    return true;
  }

  Future<void> _editSelectedNode() async {
    final node = selectedNode;
    if (node == null) return;

    final result = await _showNodeDialog(node);
    if (result == null || !mounted) return;

    setState(() {
      final before = nodes.toList();
      _applyNodeDialogResult(node, result);
      _placeNewNodes(before, continuing: false);
      _hasUnsavedChanges = true;
    });
    _recordHistoryState();
  }

  Future<dynamic> _showNodeDialog(DiagramNode node) {
    return showDialog<dynamic>(
      context: context,
      builder: (context) => NodeEditorDialog(
        node: node,
        // Si el diagrama ya tiene inicio, lo normal es que falte el fin.
        newTerminalRole: nodes.any(
                (other) => other != node && TerminalInfo.of(other).isMainStart)
            ? TerminalRole.end
            : TerminalRole.start,
      ),
    );
  }

  void _applyNodeDialogResult(DiagramNode node, dynamic result) {
    // Si el resultado es un NodeDialogResult (condición de bucle o switch)
    if (result is NodeDialogResult) {
      node.text = result.text;

      // Si se debe generar la estructura de bucle
      if (result.generateLoopStructure) {
        _generateLoopStructure(
          node,
          result.loopVariable ?? '',
          result.loopLimit ?? '',
          result.loopCondition ?? '<',
        );
      }

      // Si se debe generar la estructura de switch-case
      if (result.generateSwitchStructure) {
        _generateSwitchStructure(
          node,
          result.switchVariable ?? '',
          result.switchCases ?? [],
          result.hasDefaultCase,
        );
      }
    } else if (result is String) {
      // Si es solo un String, actualizar el texto normalmente
      node.text = result;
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
        title: Text(tr('Elegir color')),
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
            child: Text(tr('Cancelar')),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(Colors.transparent),
            child: Text(tr('Por defecto')),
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
      text: tr('Cuerpo del bucle\n// Incrementar {0}', [loopVariable]),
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
    for (var i = 0; i < connections.length; i++) {
      final source = connections[i].source;
      final target = connections[i].target;
      if (source != originalNode && target != originalNode) continue;

      connections[i] = connections[i].between(
        source == originalNode ? processNode : source,
        target == originalNode ? processNode : target,
      );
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

  /// Acomoda la vista para que el diagrama que va a armar [tutorial] se vea
  /// completo en la mitad de arriba: el globo ocupa la de abajo.
  void _fitTutorialDiagram(AutoTutorialDefinition tutorial) {
    final canvas = _canvasKey.currentContext?.findRenderObject();
    if (canvas is! RenderBox) return;

    final view = DiagramView.fit(
      [
        for (final step in tutorial.steps)
          if (step.autoAction == AutoTutorialAutoAction.addNode)
            _tutorialNode(
              type: step.nodeType!,
              nodeId: step.nodeId!,
              position: step.nodePosition!,
              content: step.nodeContent,
            ),
      ],
      Size(
        canvas.size.width,
        MediaQuery.of(context).size.height / 2 -
            canvas.localToGlobal(Offset.zero).dy,
      ),
      minScale: _minZoomScale,
    );
    setState(() {
      panOffset = view.pan;
      currentScale = view.scale;
    });
  }

  /// Nodo con ID fijo para que el script pueda referenciarlo.
  DiagramNode _tutorialNode({
    required AutoTutorialNodeType type,
    required String nodeId,
    required Offset position,
    String? content,
  }) =>
      DiagramNode(
        id: nodeId,
        type: _mapAutoNodeType(type),
        position: position,
        text: content ?? _defaultTextForAutoType(type),
      );

  Future<void> _addTutorialNode({
    required AutoTutorialNodeType type,
    required String nodeId,
    required Offset position,
    String? content,
  }) async {
    setState(() {
      nodes.add(_tutorialNode(
        type: type,
        nodeId: nodeId,
        position: position,
        content: content,
      ));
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
        return tr('Inicio');
      case AutoTutorialNodeType.end:
        return tr('Fin');
      case AutoTutorialNodeType.process:
        return tr('Proceso');
      case AutoTutorialNodeType.decision:
        return tr('Condición');
      case AutoTutorialNodeType.dataInput:
        return tr('Entrada');
      case AutoTutorialNodeType.dataOutput:
        return tr('Salida');
    }
  }
}
