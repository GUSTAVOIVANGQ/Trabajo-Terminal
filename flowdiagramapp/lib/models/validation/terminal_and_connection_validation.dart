part of '../diagram_validator.dart';

// Validación de nodos de inicio y fin, de las conexiones y de nodos desconectados.

/// Validar que exista un nodo terminal de inicio
ValidationResult _validateStartNode(List<DiagramNode> nodes) {
  // Filtrar nodos de inicio del programa principal (excluir subprocesos)
  // Los subprocesos tienen texto como "Inicio Suma(x, y)" o "Inicio NombreFuncion"
  final startNodes = nodes
      .where((node) =>
          node.type == NodeType.terminal && _isMainProgramStartNode(node.text))
      .toList();

  if (startNodes.isEmpty) {
    return ValidationResult.withError(
      "El diagrama debe tener un nodo terminal de inicio (con texto 'Inicio', 'Start' o vacío).",
    );
  }

  if (startNodes.length > 1) {
    return ValidationResult.withError(
      "El diagrama solo puede tener un nodo terminal de inicio.",
    );
  }

  return ValidationResult();
}

/// Determina si un nodo terminal es el inicio del programa principal
/// (no un subproceso/función)
bool _isMainProgramStartNode(String text) {
  final lowerText = text.toLowerCase().trim();

  // Un nodo vacío se considera inicio del programa principal
  if (lowerText.isEmpty) return true;

  // Verificar si contiene palabras clave de inicio
  final isStart = lowerText.contains('inicio') ||
      lowerText.contains('start') ||
      lowerText.contains('comenzar');

  if (!isStart) return false;

  // Si contiene paréntesis, es un subproceso (ej: "Inicio Suma(x, y)")
  if (text.contains('(') && text.contains(')')) return false;

  // Si el texto tiene más de una palabra después de "inicio/start",
  // probablemente sea un subproceso (ej: "Inicio Suma", "Inicio MiFuncion")
  final words = lowerText.split(RegExp(r'\s+'));
  if (words.length > 1) {
    // Verificar si la segunda palabra parece un nombre de función
    final secondWord = words.length > 1 ? words[1] : '';
    // Si la segunda palabra empieza con mayúscula en el texto original
    // o es un identificador válido, es un subproceso
    if (secondWord.isNotEmpty &&
        !['de', 'del', 'programa', 'principal', 'main'].contains(secondWord)) {
      // Obtener la palabra original para verificar si empieza con mayúscula
      final originalWords = text.trim().split(RegExp(r'\s+'));
      if (originalWords.length > 1) {
        final originalSecond = originalWords[1];
        // Si la segunda palabra empieza con mayúscula, es nombre de función
        if (originalSecond.isNotEmpty &&
            originalSecond[0] == originalSecond[0].toUpperCase() &&
            originalSecond[0] != originalSecond[0].toLowerCase()) {
          return false;
        }
      }
    }
  }

  return true;
}

/// Validar que exista al menos un nodo terminal de fin del programa principal
ValidationResult _validateEndNode(List<DiagramNode> nodes) {
  // Filtrar nodos de fin del programa principal (excluir subprocesos)
  final endNodes = nodes
      .where((node) =>
          node.type == NodeType.terminal && _isMainProgramEndNode(node.text))
      .toList();

  if (endNodes.isEmpty) {
    return ValidationResult.withError(
      "El diagrama debe tener al menos un nodo terminal de fin (con texto 'Fin', 'End' o 'Terminar').",
    );
  }

  return ValidationResult();
}

/// Determina si un nodo terminal es el fin del programa principal
/// (no un subproceso/función)
bool _isMainProgramEndNode(String text) {
  final lowerText = text.toLowerCase().trim();

  // Verificar si contiene palabras clave de fin
  final isEnd = lowerText.contains('fin') ||
      lowerText.contains('end') ||
      lowerText.contains('terminar');

  if (!isEnd) return false;

  // Si contiene paréntesis, es un subproceso
  if (text.contains('(') && text.contains(')')) return false;

  // Si el texto tiene más de una palabra después de "fin/end",
  // probablemente sea un subproceso (ej: "Fin Suma", "Fin MiFuncion")
  final words = lowerText.split(RegExp(r'\s+'));
  if (words.length > 1) {
    final secondWord = words.length > 1 ? words[1] : '';
    if (secondWord.isNotEmpty &&
        !['de', 'del', 'programa', 'principal', 'main'].contains(secondWord)) {
      // Obtener la palabra original para verificar si empieza con mayúscula
      final originalWords = text.trim().split(RegExp(r'\s+'));
      if (originalWords.length > 1) {
        final originalSecond = originalWords[1];
        // Si la segunda palabra empieza con mayúscula, es nombre de función
        if (originalSecond.isNotEmpty &&
            originalSecond[0] == originalSecond[0].toUpperCase() &&
            originalSecond[0] != originalSecond[0].toLowerCase()) {
          return false;
        }
      }
    }
  }

  return true;
}

/// Validar conexiones lógicas entre nodos
ValidationResult _validateConnections(
  List<DiagramNode> nodes,
  List<Connection> connections,
) {
  ValidationResult result = ValidationResult();

  // Validar que el nodo terminal de inicio del programa principal tenga al menos una salida
  final startNodes = nodes
      .where((node) =>
          node.type == NodeType.terminal && _isMainProgramStartNode(node.text))
      .toList();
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
  final endNodes = nodes
      .where((node) =>
          node.type == NodeType.terminal && _isMainProgramEndNode(node.text))
      .toList();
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
    if (node.type == NodeType.terminal &&
        (node.text.toLowerCase().contains('inicio') ||
            node.text.toLowerCase().contains('start') ||
            node.text.isEmpty)) {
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
    final isEndTerminal = node.type == NodeType.terminal &&
        (node.text.toLowerCase().contains('fin') ||
            node.text.toLowerCase().contains('end') ||
            node.text.toLowerCase().contains('terminar'));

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
