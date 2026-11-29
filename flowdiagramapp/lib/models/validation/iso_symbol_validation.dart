part of '../diagram_validator.dart';

// Validación de símbolos específicos de ISO 5807 (conectores, modo paralelo,
// límites de ciclo, operación manual, proceso predefinido y almacenamiento).

/// Validar símbolos ISO 5807 específicos
ValidationResult _validateISO5807Symbols(
  List<DiagramNode> nodes,
  List<Connection> connections,
) {
  ValidationResult result = ValidationResult();

  for (final node in nodes) {
    // Skip nodes that don't participate in flow (annotations/comments)
    if (!ISO5807ConnectionRules.participatesInFlow(node.type)) {
      continue;
    }

    // Validate connectors
    if (node.type == NodeType.connector ||
        node.type == NodeType.offPageConnector) {
      result = result.merge(_validateConnector(node, nodes, connections));
    }

    // Validate parallel mode
    if (node.type == NodeType.parallelMode) {
      result = result.merge(_validateParallelMode(node, connections));
    }

    // Validate loop limit
    if (node.type == NodeType.loopLimit) {
      result = result.merge(_validateLoopLimit(node, connections));
    }

    // Validate manual operation
    if (node.type == NodeType.manualOperation) {
      result = result.merge(_validateManualOperation(node, connections));
    }

    // Validate predefined process (subproceso)
    if (node.type == NodeType.predefinedProcess) {
      result = result.merge(_validatePredefinedProcess(node, connections));
    }

    // Validate data storage symbols
    if (ISO5807ConnectionRules.isDataStorageSymbol(node.type)) {
      result = result.merge(_validateDataStorage(node, connections));
    }
  }

  return result;
}

/// Validate connector nodes (in-page and off-page)
ValidationResult _validateConnector(
  DiagramNode connector,
  List<DiagramNode> allNodes,
  List<Connection> connections,
) {
  ValidationResult result = ValidationResult();

  final inputs = connections.where((c) => c.target == connector).toList();
  final outputs = connections.where((c) => c.source == connector).toList();

  // A connector should either have inputs OR outputs, but typically not both
  // (it's a jump point in the flowchart)
  if (inputs.isEmpty && outputs.isEmpty) {
    result = result.merge(
      ValidationResult.withWarning(
        "El conector '${connector.text.isEmpty ? connector.type.isoName : connector.text}' no tiene conexiones. Los conectores deben ser puntos de entrada o salida.",
      ),
    );
  }

  // Check if there's a matching connector with the same label
  if (connector.text.isNotEmpty) {
    final matchingConnectors = allNodes
        .where((n) =>
            (n.type == NodeType.connector ||
                n.type == NodeType.offPageConnector) &&
            n.id != connector.id &&
            n.text == connector.text)
        .toList();

    if (matchingConnectors.isEmpty) {
      result = result.merge(
        ValidationResult.withWarning(
          "El conector '${connector.text}' no tiene un conector correspondiente con la misma etiqueta.",
        ),
      );
    }
  } else {
    result = result.merge(
      ValidationResult.withWarning(
        "Se recomienda etiquetar los conectores para identificar su destino.",
      ),
    );
  }

  return result;
}

/// Validate parallel mode nodes
ValidationResult _validateParallelMode(
  DiagramNode parallelNode,
  List<Connection> connections,
) {
  ValidationResult result = ValidationResult();

  final outputs = connections.where((c) => c.source == parallelNode).toList();
  final inputs = connections.where((c) => c.target == parallelNode).toList();

  if (outputs.length < 2) {
    result = result.merge(
      ValidationResult.withWarning(
        "El nodo de modo paralelo '${parallelNode.text.isEmpty ? 'Parallel Mode' : parallelNode.text}' debe tener al menos 2 salidas para representar procesos paralelos.",
      ),
    );
  }

  if (inputs.isEmpty) {
    result = result.merge(
      ValidationResult.withWarning(
        "El nodo de modo paralelo '${parallelNode.text.isEmpty ? 'Parallel Mode' : parallelNode.text}' debe tener al menos una entrada.",
      ),
    );
  }

  return result;
}

/// Validate loop limit nodes
ValidationResult _validateLoopLimit(
  DiagramNode loopLimitNode,
  List<Connection> connections,
) {
  ValidationResult result = ValidationResult();

  final outputs = connections.where((c) => c.source == loopLimitNode).toList();
  final inputs = connections.where((c) => c.target == loopLimitNode).toList();

  if (outputs.length < 2) {
    result = result.merge(
      ValidationResult.withWarning(
        "El nodo de límite de bucle '${loopLimitNode.text.isEmpty ? 'Loop Limit' : loopLimitNode.text}' debe tener 2 salidas: una para continuar el bucle y otra para salir.",
      ),
    );
  }

  if (inputs.isEmpty) {
    result = result.merge(
      ValidationResult.withWarning(
        "El nodo de límite de bucle '${loopLimitNode.text.isEmpty ? 'Loop Limit' : loopLimitNode.text}' debe tener al menos una entrada.",
      ),
    );
  }

  return result;
}

/// Validate manual operation nodes
ValidationResult _validateManualOperation(
  DiagramNode manualOpNode,
  List<Connection> connections,
) {
  ValidationResult result = ValidationResult();

  final outputs = connections.where((c) => c.source == manualOpNode).toList();
  final inputs = connections.where((c) => c.target == manualOpNode).toList();

  if (inputs.isEmpty) {
    result = result.merge(
      ValidationResult.withWarning(
        "El nodo de operación manual '${manualOpNode.text.isEmpty ? 'Manual Operation' : manualOpNode.text}' debe tener al menos una entrada.",
      ),
    );
  }

  if (outputs.isEmpty) {
    result = result.merge(
      ValidationResult.withWarning(
        "El nodo de operación manual '${manualOpNode.text.isEmpty ? 'Manual Operation' : manualOpNode.text}' debe tener al menos una salida.",
      ),
    );
  }

  return result;
}

/// Validate predefined process (subproceso) nodes
ValidationResult _validatePredefinedProcess(
  DiagramNode predefinedNode,
  List<Connection> connections,
) {
  ValidationResult result = ValidationResult();

  final outputs = connections.where((c) => c.source == predefinedNode).toList();
  final inputs = connections.where((c) => c.target == predefinedNode).toList();

  if (inputs.isEmpty) {
    result = result.merge(
      ValidationResult.withWarning(
        "El subproceso '${predefinedNode.text.isEmpty ? 'Predefined Process' : predefinedNode.text}' debe tener al menos una entrada.",
      ),
    );
  }

  if (outputs.isEmpty) {
    result = result.merge(
      ValidationResult.withWarning(
        "El subproceso '${predefinedNode.text.isEmpty ? 'Predefined Process' : predefinedNode.text}' debe tener al menos una salida.",
      ),
    );
  }

  if (predefinedNode.text.isEmpty) {
    result = result.merge(
      ValidationResult.withWarning(
        "Se recomienda nombrar el subproceso para identificar la función que representa.",
      ),
    );
  }

  return result;
}

/// Validate data storage symbols
ValidationResult _validateDataStorage(
  DiagramNode dataNode,
  List<Connection> connections,
) {
  ValidationResult result = ValidationResult();

  final outputs = connections.where((c) => c.source == dataNode).toList();
  final inputs = connections.where((c) => c.target == dataNode).toList();

  // Data storage can be read-only (just outputs) or write-only (just inputs)
  // but should have at least one connection
  if (inputs.isEmpty && outputs.isEmpty) {
    result = result.merge(
      ValidationResult.withWarning(
        "El símbolo de almacenamiento '${dataNode.text.isEmpty ? dataNode.type.isoName : dataNode.text}' debe tener al menos una conexión de entrada o salida.",
      ),
    );
  }

  return result;
}
