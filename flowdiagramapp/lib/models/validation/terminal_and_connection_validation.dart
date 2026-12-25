part of '../diagram_validator.dart';

// Validación de nodos de inicio y fin, de las conexiones y de nodos desconectados.

/// Validar que exista un nodo terminal de inicio
ValidationResult _validateStartNode(List<DiagramNode> nodes) {
  // Filtrar nodos de inicio del programa principal (excluir subprocesos)
  // Los subprocesos tienen texto como "Inicio Suma(x, y)" o "Inicio NombreFuncion"
  final startNodes =
      nodes.where((node) => TerminalInfo.of(node).isMainStart).toList();

  if (startNodes.isEmpty) {
    return ValidationResult.withError(
      "El diagrama debe tener un nodo terminal de inicio (Inicio o Start).",
    );
  }

  if (startNodes.length > 1) {
    return ValidationResult.withError(
      "El diagrama solo puede tener un nodo terminal de inicio.",
    );
  }

  return ValidationResult();
}

/// Validar que exista al menos un nodo terminal de fin del programa principal
ValidationResult _validateEndNode(List<DiagramNode> nodes) {
  // Filtrar nodos de fin del programa principal (excluir subprocesos)
  final endNodes =
      nodes.where((node) => TerminalInfo.of(node).isMainEnd).toList();

  if (endNodes.isEmpty) {
    return ValidationResult.withError(
      "El diagrama debe tener al menos un nodo terminal de fin (Fin o End).",
    );
  }

  return ValidationResult();
}

/// Validar conexiones lógicas entre nodos
ValidationResult _validateConnections(
  List<DiagramNode> nodes,
  List<Connection> connections,
) {
  ValidationResult result = ValidationResult();

  // Validar que el nodo terminal de inicio del programa principal tenga al menos una salida
  final startNodes =
      nodes.where((node) => TerminalInfo.of(node).isMainStart).toList();
  if (startNodes.isNotEmpty) {
    final startNode = startNodes.first;
    final startNodeOutputs =
        connections.where((conn) => conn.source == startNode).toList();

    if (startNodeOutputs.isEmpty) {
      result = result.merge(
        ValidationResult.withError(
          "El nodo terminal de inicio debe tener al menos una conexión de salida.",
        ),
      );
    }
  }

  // Validar que los nodos terminales de fin del programa principal no tengan salidas
  // (los subprocesos pueden tener sus propios nodos de fin)
  final endNodes =
      nodes.where((node) => TerminalInfo.of(node).isMainEnd).toList();
  for (final endNode in endNodes) {
    final endNodeOutputs =
        connections.where((conn) => conn.source == endNode).toList();

    if (endNodeOutputs.isNotEmpty) {
      result = result.merge(
        ValidationResult.withError(
          "Un nodo terminal de fin no puede tener conexiones de salida.",
        ),
      );
      break;
    }
  }

  // Validar que los nodos de decisión tengan al menos dos salidas
  final decisionNodes =
      nodes.where((node) => node.type == NodeType.decision).toList();
  for (final decisionNode in decisionNodes) {
    final outputs =
        connections.where((conn) => conn.source == decisionNode).toList();

    if (outputs.isEmpty) {
      result = result.merge(
        ValidationResult.withWarning(
          "El nodo de decisión '${decisionNode.text}' no tiene conexiones de salida.",
        ),
      );
    } else if (outputs.length < 2) {
      result = result.merge(
        ValidationResult.withWarning(
          "El nodo de decisión '${decisionNode.text}' debe tener al menos dos salidas (verdadero/falso).",
        ),
      );
    }
  }

  // Validar que los nodos de preparación tengan estructura correcta
  final loopNodes =
      nodes.where((node) => node.type == NodeType.preparation).toList();
  for (final loopNode in loopNodes) {
    final inputs =
        connections.where((conn) => conn.target == loopNode).toList();
    final outputs =
        connections.where((conn) => conn.source == loopNode).toList();

    if (inputs.isEmpty) {
      result = result.merge(
        ValidationResult.withWarning(
          "El nodo de bucle '${loopNode.text}' debe tener al menos una conexión de entrada.",
        ),
      );
    }

    if (outputs.isEmpty) {
      result = result.merge(
        ValidationResult.withWarning(
          "El nodo de bucle '${loopNode.text}' debe tener al menos una conexión de salida.",
        ),
      );
    }

    // Validar que haya una conexión de retorno (bucle)
    bool hasLoopback = false;
    for (final output in outputs) {
      // Buscar si hay un camino de retorno al bucle
      if (_hasPathBack(output.target, loopNode, connections, Set<String>())) {
        hasLoopback = true;
        break;
      }
    }

    if (!hasLoopback && outputs.isNotEmpty) {
      result = result.merge(
        ValidationResult.withWarning(
          "El nodo de bucle '${loopNode.text}' debería tener una conexión de retorno para formar un ciclo.",
        ),
      );
    }
  }

  return result;
}

/// Validar que no haya nodos desconectados (excepto posiblemente el de inicio)
ValidationResult _validateNoDisconnectedNodes(
  List<DiagramNode> nodes,
  List<Connection> connections,
) {
  ValidationResult result = ValidationResult();

  for (final node in nodes) {
    // Skip nodes that don't participate in flow (annotations, comments)
    if (!ISO5807ConnectionRules.participatesInFlow(node.type)) {
      continue;
    }

    // Skip connectors as they have special validation rules
    if (node.type == NodeType.connector ||
        node.type == NodeType.offPageConnector) {
      continue;
    }

    // Verificar si el nodo tiene conexiones entrantes
    final incomingConnections =
        connections.where((conn) => conn.target == node).toList();

    // Verificar si el nodo tiene conexiones salientes (excepto para los nodos de fin)
    final outgoingConnections =
        connections.where((conn) => conn.source == node).toList();

    // Special validation for collate and summing junction: need at least 1 connection (in OR out)
    if (ISO5807ConnectionRules.requiresAtLeastOneConnection(node.type)) {
      if (incomingConnections.isEmpty && outgoingConnections.isEmpty) {
        result = result.merge(
          ValidationResult.withWarning(
            "El nodo '${node.text.isEmpty ? _getNodeTypeName(node.type) : node.text}' (${node.type.isoName}) debe tener al menos una conexión entrante o saliente.",
          ),
        );
      }
      continue; // Skip regular validation for these types
    }

    // Ignorar los nodos terminales de inicio en esta validación
    if (TerminalInfo.of(node).isStart) {
      continue;
    }

    if (incomingConnections.isEmpty) {
      result = result.merge(
        ValidationResult.withWarning(
          "El nodo '${node.text.isEmpty ? _getNodeTypeName(node.type) : node.text}' no tiene conexiones entrantes.",
        ),
      );
    }

    // Los nodos terminales de fin no requieren conexiones salientes
    final isEndTerminal = TerminalInfo.of(node).isEnd;

    // Data storage symbols might only have inputs (write) or outputs (read)
    final isDataStorage = ISO5807ConnectionRules.isDataStorageSymbol(node.type);

    if (outgoingConnections.isEmpty && !isEndTerminal && !isDataStorage) {
      result = result.merge(
        ValidationResult.withWarning(
          "El nodo '${node.text.isEmpty ? _getNodeTypeName(node.type) : node.text}' no tiene conexiones salientes.",
        ),
      );
    }
  }

  return result;
}

String _getNodeTypeName(NodeType type) {
  switch (type) {
    case NodeType.terminal:
      return 'Terminal';
    case NodeType.process:
      return 'Proceso';
    case NodeType.decision:
      return 'Decisión';
    case NodeType.data:
      return 'Dato';
    case NodeType.preparation:
      return 'Preparación/Inicialización';
    case NodeType.predefinedProcess:
      return 'Subproceso/Función';
    case NodeType.collate:
      return 'Collate (Intercalar)';
    case NodeType.summingJunction:
      return 'Summing Junction (Unión)';
    default:
      return type.isoName;
  }
}
