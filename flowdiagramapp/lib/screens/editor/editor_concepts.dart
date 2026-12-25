part of '../editor_screen.dart';

/// Plantillas de conceptos de programación (scanf, printf, ciclos, if/else, switch)
/// que se insertan en el diagrama como grupos de nodos ya conectados.
mixin _EditorConceptsMixin
    on _EditorScreenStateBase, _EditorHistoryMixin, _EditorNodesMixin {
  void _addConcept(ProgrammingConceptType conceptType) {
    // Calcular posición central para el nuevo nodo
    final centerPosition = Offset(
      (MediaQuery.of(context).size.width / 2 - panOffset.dx) / currentScale,
      (MediaQuery.of(context).size.height / 2 - panOffset.dy) / currentScale,
    );

    final words = DiagramLanguageService().words;

    switch (conceptType) {
      // ==========================================
      // FASE 1: Nodos simples (1 símbolo)
      // ==========================================
      case ProgrammingConceptType.scanf:
        _addSimpleConcept(
            conceptType, NodeType.data, centerPosition, '${words.readLabel} x');
        break;
      case ProgrammingConceptType.printf:
        _addSimpleConcept(conceptType, NodeType.data, centerPosition,
            tr('{0} "Resultado:", x', [words.writeLabel]));
        break;
      case ProgrammingConceptType.declareInt:
        _addSimpleConcept(
            conceptType, NodeType.process, centerPosition, 'int x = 0');
        break;
      case ProgrammingConceptType.assignment:
        _addSimpleConcept(
            conceptType, NodeType.process, centerPosition, tr('x = valor'));
        break;
      case ProgrammingConceptType.function:
        _addSimpleConcept(conceptType, NodeType.predefinedProcess,
            centerPosition, tr('miFuncion()'));
        break;
      case ProgrammingConceptType.struct:
        _addSimpleConcept(conceptType, NodeType.process, centerPosition,
            tr('struct Punto { int x; int y; }'));
        break;
      case ProgrammingConceptType.pointer:
        _addSimpleConcept(
            conceptType, NodeType.process, centerPosition, 'int *ptr = NULL');
        break;

      // ==========================================
      // FASE 2: Estructuras compuestas
      // ==========================================
      case ProgrammingConceptType.loopFor:
        _addForLoopConcept(centerPosition);
        break;
      case ProgrammingConceptType.loopWhile:
        _addWhileLoopConcept(centerPosition);
        break;
      case ProgrammingConceptType.loopDoWhile:
        _addDoWhileLoopConcept(centerPosition);
        break;
      case ProgrammingConceptType.ifElse:
        _addIfElseConcept(centerPosition);
        break;
      case ProgrammingConceptType.switchStructure:
        _addSwitchConcept(centerPosition);
        break;
    }
  }

  // ==========================================
  // FASE 1: Implementación de conceptos simples
  // ==========================================

  /// Agrega un concepto de un solo símbolo, después de personalizarlo.
  Future<void> _addSimpleConcept(
    ProgrammingConceptType concept,
    NodeType nodeType,
    Offset position,
    String text,
  ) async {
    final added = await _addNewNode(DiagramNode(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: nodeType,
      position: position,
      text: text,
    ));
    if (!added) return;

    _metricsService.trackUserAction(
      action: 'concepto_agregado',
      category: 'editor',
      metadata: {'concept_type': concept.name, 'node_type': nodeType.name},
    );
  }

  // ==========================================
  // FASE 2: Implementación de estructuras compuestas
  // ==========================================

  /// Agrega estructura For Loop (2 nodos + conexiones)
  /// Basado en diagrama ISO 5807 y plantilla 11 (Tabla de Multiplicar):
  /// - 1 nodo preparación/hexágono (for con init, condición, incremento)
  /// - 1 nodo proceso (cuerpo del for)
  /// - Conexión "Verdadero" del for al cuerpo
  /// - Conexión de retorno del cuerpo al for (isLoopBack)
  /// - Salida "Falso" para conectar al siguiente nodo
  void _addForLoopConcept(Offset position) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;

    // Nodo 1: Preparación/Hexágono (estructura for completa)
    final forNode = DiagramNode(
      id: '${timestamp}_for_loop',
      type: NodeType.preparation,
      position: position,
      text: 'for (i = 0; i < 10; i++)',
      metadata: {
        'structureType': 'loop',
        'loopType': 'for',
        'forInit': 'int i = 0',
        'forCondition': 'i < 10',
        'forIncrement': 'i++',
        'role': 'loop-header',
      },
    );

    // Nodo 2: Proceso (cuerpo del for) - posicionado a la derecha
    final bodyNode = DiagramNode(
      id: '${timestamp}_for_body',
      type: NodeType.process,
      position: Offset(position.dx + 220, position.dy),
      text: tr('// Cuerpo del for'),
      metadata: {
        'structureType': 'loop',
        'loopType': 'for',
        'role': 'loop-body',
      },
    );

    // Conexión "Verdadero" del for al cuerpo
    final trueConnection = Connection(
      source: forNode,
      target: bodyNode,
      label: 'Verdadero',
    );

    // Conexión de retorno (loop back) del cuerpo al for
    final loopBackConnection = Connection(
      source: bodyNode,
      target: forNode,
      label: '',
      isLoopBack: true,
    );

    setState(() {
      nodes.addAll([forNode, bodyNode]);
      connections.addAll([trueConnection, loopBackConnection]);
      selectedNode = forNode;
      _hasUnsavedChanges = true;
    });
    _recordHistoryState();

    _metricsService.trackUserAction(
      action: 'concepto_agregado',
      category: 'editor',
      metadata: {'concept_type': 'forLoop', 'nodes_created': 2},
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr(
            'Estructura For creada. Conecta la salida "{0}" para continuar el flujo después del bucle.',
            [DiagramLanguageService().words.falseLabel])),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// Agrega estructura While Loop (2 nodos + conexiones)
  /// Basado en diagrama ISO 5807:
  /// - 1 nodo decisión (Test Condition)
  /// - 1 nodo proceso (while loop body)
  /// - Conexión de retorno del proceso al nodo de decisión
  void _addWhileLoopConcept(Offset position) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;

    // Nodo 1: Decisión (condición del while)
    final decisionNode = DiagramNode(
      id: '${timestamp}_while_decision',
      type: NodeType.decision,
      position: position,
      text: tr('condicion'),
      metadata: {
        'structureType': 'loop',
        'loopType': 'while',
        'role': 'loop-condition',
      },
    );

    // Nodo 2: Proceso (cuerpo del while)
    final bodyNode = DiagramNode(
      id: '${timestamp}_while_body',
      type: NodeType.process,
      position: Offset(position.dx, position.dy + 150),
      text: tr('// Cuerpo del while'),
      metadata: {
        'structureType': 'loop',
        'loopType': 'while',
        'role': 'loop-body',
      },
    );

    // Crear conexiones
    final trueConnection = Connection(
      source: decisionNode,
      target: bodyNode,
      label: 'Verdadero',
    );

    // Conexión de retorno (loop back)
    final loopBackConnection = Connection(
      source: bodyNode,
      target: decisionNode,
      label: '',
      isLoopBack: true,
    );

    setState(() {
      nodes.addAll([decisionNode, bodyNode]);
      connections.addAll([trueConnection, loopBackConnection]);
      selectedNode = decisionNode;
      _hasUnsavedChanges = true;
    });
    _recordHistoryState();

    _metricsService.trackUserAction(
      action: 'concepto_agregado',
      category: 'editor',
      metadata: {'concept_type': 'whileLoop', 'nodes_created': 2},
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr(
            'Estructura While creada. Conecta la salida "{0}" para continuar el flujo.',
            [DiagramLanguageService().words.falseLabel])),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// Agrega estructura Do-While Loop (2 nodos + conexiones)
  /// Basado en diagrama de flujo estándar para do-while:
  /// - 1 nodo proceso (cuerpo del do-while, se ejecuta primero)
  /// - 1 nodo decisión (condición al final)
  /// - Conexión "Verdadero/True" de la condición regresa al cuerpo
  /// - Conexión "Falso/False" sale del bucle
  void _addDoWhileLoopConcept(Offset position) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;

    // Nodo 1: Proceso (cuerpo del do-while, se ejecuta primero)
    final bodyNode = DiagramNode(
      id: '${timestamp}_dowhile_body',
      type: NodeType.process,
      position: position,
      text: tr('// Cuerpo del do-while'),
      metadata: {
        'structureType': 'loop',
        'loopType': 'do-while',
        'role': 'loop-body',
      },
    );

    // Nodo 2: Decisión (condición evaluada después del cuerpo)
    final conditionNode = DiagramNode(
      id: '${timestamp}_dowhile_condition',
      type: NodeType.decision,
      position: Offset(position.dx, position.dy + 150),
      text: tr('condicion'),
      metadata: {
        'structureType': 'loop',
        'loopType': 'do-while',
        'role': 'loop-condition',
      },
    );

    // Conexión del cuerpo a la condición
    final bodyToConditionConnection = Connection(
      source: bodyNode,
      target: conditionNode,
      label: '',
    );

    // Conexión de retorno (loop back): True/Verdadero regresa al cuerpo
    final loopBackConnection = Connection(
      source: conditionNode,
      target: bodyNode,
      label: 'Verdadero',
      isLoopBack: true,
    );

    setState(() {
      nodes.addAll([bodyNode, conditionNode]);
      connections.addAll([bodyToConditionConnection, loopBackConnection]);
      selectedNode = bodyNode;
      _hasUnsavedChanges = true;
    });
    _recordHistoryState();

    _metricsService.trackUserAction(
      action: 'concepto_agregado',
      category: 'editor',
      metadata: {'concept_type': 'doWhileLoop', 'nodes_created': 2},
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr(
            'Estructura Do-While creada. Conecta un nodo de entrada al cuerpo y la salida "{0}" para salir del bucle.',
            [DiagramLanguageService().words.falseLabel])),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  /// Agrega estructura If-Else (3 nodos + conexiones)
  /// Basado en diagrama ISO 5807:
  /// - 1 nodo decisión (condición)
  /// - 1 nodo proceso (rama if/verdadero)
  /// - 1 nodo proceso (rama else/falso)
  void _addIfElseConcept(Offset position) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;

    // Nodo 1: Decisión (condición)
    final decisionNode = DiagramNode(
      id: '${timestamp}_if_decision',
      type: NodeType.decision,
      position: position,
      text: 'x > 0',
    );

    // Nodo 2: Proceso (rama if - verdadero)
    final ifNode = DiagramNode(
      id: '${timestamp}_if_true',
      type: NodeType.process,
      position: Offset(position.dx - 120, position.dy + 150),
      text: tr('// Bloque if'),
    );

    // Nodo 3: Proceso (rama else - falso)
    final elseNode = DiagramNode(
      id: '${timestamp}_if_false',
      type: NodeType.process,
      position: Offset(position.dx + 120, position.dy + 150),
      text: tr('// Bloque else'),
    );

    // Crear conexiones
    final trueConnection = Connection(
      source: decisionNode,
      target: ifNode,
      label: 'Sí',
    );

    final falseConnection = Connection(
      source: decisionNode,
      target: elseNode,
      label: 'No',
    );

    setState(() {
      nodes.addAll([decisionNode, ifNode, elseNode]);
      connections.addAll([trueConnection, falseConnection]);
      selectedNode = decisionNode;
      _hasUnsavedChanges = true;
    });
    _recordHistoryState();

    _metricsService.trackUserAction(
      action: 'concepto_agregado',
      category: 'editor',
      metadata: {'concept_type': 'ifElse', 'nodes_created': 3},
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr(
            'Estructura If-Else creada. Puedes conectar las salidas a los siguientes nodos.')),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// Agrega estructura Switch (8 nodos + conexiones)
  /// Basado en diagrama ISO 5807:
  /// - 1 nodo proceso (switch expression)
  /// - 3 nodos decisión (case 1, case 2, case n/default check)
  /// - 4 nodos proceso (statement blocks para cada caso + default)
  void _addSwitchConcept(Offset position) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;

    // Espaciado vertical entre niveles
    const double verticalSpacing = 120.0;
    const double horizontalOffset = 200.0;

    // Nodo 1: Proceso (expresión del switch)
    final switchExprNode = DiagramNode(
      id: '${timestamp}_switch_expr',
      type: NodeType.process,
      position: position,
      text: 'switch(opcion)',
      metadata: {
        'structureType': 'switch',
        'role': 'switch-header',
        'variable': tr('opcion'),
      },
    );

    // Nodo 2: Decisión case 1
    final case1Decision = DiagramNode(
      id: '${timestamp}_case1_decision',
      type: NodeType.decision,
      position: Offset(position.dx, position.dy + verticalSpacing),
      text: tr('opcion == 1'),
      metadata: {
        'structureType': 'switch',
        'role': 'switch-case',
        'caseValue': '1',
        'parentSwitch': tr('opcion'),
      },
    );

    // Nodo 3: Proceso case 1
    final case1Process = DiagramNode(
      id: '${timestamp}_case1_process',
      type: NodeType.process,
      position:
          Offset(position.dx + horizontalOffset, position.dy + verticalSpacing),
      text: tr('// Caso 1'),
      metadata: {
        'structureType': 'switch',
        'role': 'switch-case-body',
        'caseValue': '1',
      },
    );

    // Nodo 4: Decisión case 2
    final case2Decision = DiagramNode(
      id: '${timestamp}_case2_decision',
      type: NodeType.decision,
      position: Offset(position.dx, position.dy + verticalSpacing * 2),
      text: tr('opcion == 2'),
      metadata: {
        'structureType': 'switch',
        'role': 'switch-case',
        'caseValue': '2',
        'parentSwitch': tr('opcion'),
      },
    );

    // Nodo 5: Proceso case 2
    final case2Process = DiagramNode(
      id: '${timestamp}_case2_process',
      type: NodeType.process,
      position: Offset(
          position.dx + horizontalOffset, position.dy + verticalSpacing * 2),
      text: tr('// Caso 2'),
      metadata: {
        'structureType': 'switch',
        'role': 'switch-case-body',
        'caseValue': '2',
      },
    );

    // Nodo 6: Decisión case n (o verificación default)
    final caseNDecision = DiagramNode(
      id: '${timestamp}_caseN_decision',
      type: NodeType.decision,
      position: Offset(position.dx, position.dy + verticalSpacing * 3),
      text: tr('opcion == n'),
      metadata: {
        'structureType': 'switch',
        'role': 'switch-case',
        'caseValue': 'n',
        'parentSwitch': tr('opcion'),
      },
    );

    // Nodo 7: Proceso case n
    final caseNProcess = DiagramNode(
      id: '${timestamp}_caseN_process',
      type: NodeType.process,
      position: Offset(
          position.dx + horizontalOffset, position.dy + verticalSpacing * 3),
      text: tr('// Caso n'),
      metadata: {
        'structureType': 'switch',
        'role': 'switch-case-body',
        'caseValue': 'n',
      },
    );

    // Nodo 8: Proceso default
    final defaultProcess = DiagramNode(
      id: '${timestamp}_default_process',
      type: NodeType.process,
      position: Offset(position.dx, position.dy + verticalSpacing * 4),
      text: '// Default',
      metadata: {
        'structureType': 'switch',
        'role': 'switch-default',
        'parentSwitch': tr('opcion'),
      },
    );

    // Crear conexiones
    final List<Connection> switchConnections = [
      // switch expr -> case 1 decision
      Connection(source: switchExprNode, target: case1Decision, label: ''),

      // case 1 decision -> case 1 process (true)
      Connection(source: case1Decision, target: case1Process, label: 'Sí'),

      // case 1 decision -> case 2 decision (false)
      Connection(source: case1Decision, target: case2Decision, label: 'No'),

      // case 2 decision -> case 2 process (true)
      Connection(source: case2Decision, target: case2Process, label: 'Sí'),

      // case 2 decision -> case n decision (false)
      Connection(source: case2Decision, target: caseNDecision, label: 'No'),

      // case n decision -> case n process (true)
      Connection(source: caseNDecision, target: caseNProcess, label: 'Sí'),

      // case n decision -> default process (false)
      Connection(source: caseNDecision, target: defaultProcess, label: 'No'),
    ];

    setState(() {
      nodes.addAll([
        switchExprNode,
        case1Decision,
        case1Process,
        case2Decision,
        case2Process,
        caseNDecision,
        caseNProcess,
        defaultProcess,
      ]);
      connections.addAll(switchConnections);
      selectedNode = switchExprNode;
      _hasUnsavedChanges = true;
    });
    _recordHistoryState();

    _metricsService.trackUserAction(
      action: 'concepto_agregado',
      category: 'editor',
      metadata: {'concept_type': 'switch', 'nodes_created': 8},
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(tr(
            'Estructura Switch creada con 8 nodos. Puedes editar cada nodo y conectar las salidas.')),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}
