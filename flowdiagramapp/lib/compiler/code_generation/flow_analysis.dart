part of '../code_generator_advanced.dart';

/// Análisis previo del flujo: orden de ejecución, nodos que pertenecen a
/// ciclos y variables de arreglos.
extension _CodeGenFlowAnalysis on AdvancedCodeGenerator {
  /// Get nodes in execution order starting from the start terminal
  List<DiagramNode> _getNodesInExecutionOrder(
    List<DiagramNode> nodes,
    List<Connection> connections,
  ) {
    // Find start node
    final startNode = nodes.firstWhere(
      (n) =>
          n.type == NodeType.terminal &&
          (n.text.toLowerCase().contains('inicio') ||
              n.text.toLowerCase().contains('start')),
      orElse: () => nodes.first,
    );

    // Pre-calcular qué nodos son parte del cuerpo de un do-while
    // para no visitarlos como nodos independientes
    _precomputeLoopOwnedNodes(nodes, connections);

    final ordered = <DiagramNode>[];
    final visited = <String>{};

    void visit(DiagramNode node) {
      if (visited.contains(node.id)) return;
      visited.add(node.id);

      // Skip terminal end nodes for now, we'll add them at the end
      if (node.type == NodeType.terminal &&
          (node.text.toLowerCase().contains('fin') ||
              node.text.toLowerCase().contains('end'))) {
        return;
      }

      ordered.add(node);

      // Find next nodes - IGNORE loop back connections to prevent infinite recursion
      final outgoing = connections
          .where((c) => c.source.id == node.id && !c.isLoopBack)
          .toList();

      // For non-decision nodes, follow the single path
      if (node.type != NodeType.decision && node.type != NodeType.preparation) {
        for (final conn in outgoing) {
          visit(conn.target);
        }
      } else if (node.type == NodeType.preparation) {
        // For loop nodes (preparation), process body first then exit
        final bodyBranch = outgoing.where((c) =>
            c.label.toLowerCase() == 'verdadero' ||
            c.label.toLowerCase() == 'true' ||
            c.label.toLowerCase() == 'sí' ||
            c.label.toLowerCase() == 'si' ||
            c.label.toLowerCase() == 'yes' ||
            c.label.isEmpty);
        final exitBranch = outgoing.where((c) =>
            c.label.toLowerCase() == 'falso' ||
            c.label.toLowerCase() == 'false' ||
            c.label.toLowerCase() == 'no');

        for (final conn in bodyBranch) {
          visit(conn.target);
        }
        for (final conn in exitBranch) {
          visit(conn.target);
        }
      } else {
        // Decision node: check if it's a while-loop header
        final isWhile = _isWhileLoopDecision(node, connections);
        if (isWhile) {
          // For while-loop decision nodes, only follow the exit branch
          // in the ordering; the body will be generated inside the while
          final exitBranch = outgoing.where((c) {
            final label = c.label.toLowerCase();
            return label == 'no' || label == 'false' || label == 'falso';
          });
          // Still visit body nodes to ensure proper ordering
          final bodyBranch = outgoing.where((c) {
            final label = c.label.toLowerCase();
            return label == 'sí' ||
                label == 'si' ||
                label == 'yes' ||
                label == 'true' ||
                label == 'verdadero';
          });
          for (final conn in bodyBranch) {
            visit(conn.target);
          }
          for (final conn in exitBranch) {
            visit(conn.target);
          }
        } else {
          // For regular decision nodes, first process the 'yes' branch, then 'no'
          final yesBranch = outgoing.where((c) =>
              c.label.toLowerCase() == 'sí' ||
              c.label.toLowerCase() == 'si' ||
              c.label.toLowerCase() == 'yes' ||
              c.label.toLowerCase() == 'true');
          final noBranch = outgoing.where((c) =>
              c.label.toLowerCase() == 'no' ||
              c.label.toLowerCase() == 'false');

          for (final conn in yesBranch) {
            visit(conn.target);
          }
          for (final conn in noBranch) {
            visit(conn.target);
          }
        }
      }
    }

    visit(startNode);
    return ordered;
  }

  /// Pre-computa qué nodos pertenecen al cuerpo de ciclos do-while
  /// para evitar emitirlos como nodos independientes.
  void _precomputeLoopOwnedNodes(
    List<DiagramNode> nodes,
    List<Connection> connections,
  ) {
    _loopOwnedNodeIds.clear();
    _autoDetectedDoWhileBodyIds.clear();
    _autoDetectedDoWhileConditionMap.clear();

    // 1. Detectar do-while por metadata
    for (final node in nodes) {
      if (_isDoWhileBodyNodeByMetadata(node)) {
        _collectDoWhileBodyNodes(node, connections);
      }
    }

    // 2. Detectar do-while automáticamente por estructura del grafo
    //    Buscar conexiones con isLoopBack=true que apuntan a un nodo
    //    que NO es un decision node (eso sería while, no do-while)
    for (final conn in connections) {
      if (!conn.isLoopBack) continue;
      final loopbackTarget = conn.target;
      // Si el loopback va a un decision node → es while (ya manejado)
      if (loopbackTarget.type == NodeType.decision) continue;
      // Si ya fue detectado por metadata, skip
      if (_isDoWhileBodyNodeByMetadata(loopbackTarget)) continue;

      // Buscar el decision node al que se llega desde loopbackTarget
      final conditionNode =
          _findDecisionNodeInPath(loopbackTarget, connections, conn.source.id);
      if (conditionNode != null) {
        // Es un do-while: loopbackTarget es el body, conditionNode es la condición
        _autoDetectedDoWhileBodyIds.add(loopbackTarget.id);
        _autoDetectedDoWhileConditionMap[loopbackTarget.id] = conditionNode.id;
        // Marcar los nodos intermedios y el condition como owned
        _collectDoWhileBodyNodesAutoDetected(
            loopbackTarget, conditionNode, connections);
      }
    }
  }

  /// Busca el primer decision node alcanzable desde startNode, siguiendo
  /// conexiones no-loopback. sourceOfLoopback es el nodo desde donde
  /// sale la conexión loopback (para validar que es downstream del decision).
  DiagramNode? _findDecisionNodeInPath(
    DiagramNode startNode,
    List<Connection> connections,
    String sourceOfLoopbackId,
  ) {
    final queue = <DiagramNode>[startNode];
    final seen = <String>{};

    while (queue.isNotEmpty) {
      final current = queue.removeAt(0);
      if (seen.contains(current.id)) continue;
      seen.add(current.id);

      final outgoing =
          connections.where((c) => c.source.id == current.id && !c.isLoopBack);
      for (final conn in outgoing) {
        if (conn.target.type == NodeType.decision) {
          // Verificar que el sourceOfLoopback es alcanzable desde alguna
          // rama de este decision (confirma que el loopback cierra el ciclo)
          if (_isReachableFrom(conn.target, sourceOfLoopbackId, connections)) {
            return conn.target;
          }
        }
        queue.add(conn.target);
      }
    }
    return null;
  }

  /// Verifica si targetId es alcanzable desde fromNode siguiendo
  /// conexiones no-loopback.
  bool _isReachableFrom(
    DiagramNode fromNode,
    String targetId,
    List<Connection> connections,
  ) {
    final queue = <String>[fromNode.id];
    final seen = <String>{};
    while (queue.isNotEmpty) {
      final currentId = queue.removeAt(0);
      if (currentId == targetId) return true;
      if (seen.contains(currentId)) continue;
      seen.add(currentId);
      final outgoing =
          connections.where((c) => c.source.id == currentId && !c.isLoopBack);
      for (final conn in outgoing) {
        queue.add(conn.target.id);
      }
    }
    return false;
  }

  /// Recolecta los IDs de nodos que forman el cuerpo de un do-while (detectado por metadata)
  void _collectDoWhileBodyNodes(
    DiagramNode bodyStart,
    List<Connection> connections,
  ) {
    final visited = <String>{};
    void collect(DiagramNode node) {
      if (visited.contains(node.id)) return;
      visited.add(node.id);
      if (_isDoWhileConditionNodeByMetadata(node)) {
        _loopOwnedNodeIds.add(node.id);
        return;
      }
      final outgoing =
          connections.where((c) => c.source.id == node.id && !c.isLoopBack);
      for (final conn in outgoing) {
        collect(conn.target);
      }
    }

    final outgoing =
        connections.where((c) => c.source.id == bodyStart.id && !c.isLoopBack);
    for (final conn in outgoing) {
      collect(conn.target);
    }
  }

  /// Recolecta los IDs de nodos entre bodyStart y conditionNode
  /// para do-while detectado automáticamente por grafo
  void _collectDoWhileBodyNodesAutoDetected(
    DiagramNode bodyStart,
    DiagramNode conditionNode,
    List<Connection> connections,
  ) {
    final visited = <String>{};
    void collect(DiagramNode node) {
      if (visited.contains(node.id)) return;
      visited.add(node.id);
      if (node.id == conditionNode.id) {
        _loopOwnedNodeIds.add(node.id);
        return;
      }
      _loopOwnedNodeIds.add(node.id);
      final outgoing =
          connections.where((c) => c.source.id == node.id && !c.isLoopBack);
      for (final conn in outgoing) {
        collect(conn.target);
      }
    }

    // No marcar el bodyStart como owned (él dispara la generación)
    final outgoing =
        connections.where((c) => c.source.id == bodyStart.id && !c.isLoopBack);
    for (final conn in outgoing) {
      collect(conn.target);
    }
  }

  /// Pre-scan process nodes for array initializations.
  /// Detects patterns like `int arr[5] = {1, 2, 3}` and records the variable
  /// name so it can be excluded from the symbol table header.
  void _preCollectArrayInitVars(List<DiagramNode> nodes) {
    final arrayInitRegex = RegExp(
      r'^(int|float|double|char|bool)\s+([a-zA-Z_]\w*)\s*\[\s*\d+\s*\]\s*=\s*\{',
    );
    for (final node in nodes) {
      if (node.type == NodeType.process) {
        final text = _normalizeNodeText(node.text);
        final match = arrayInitRegex.firstMatch(text);
        if (match != null) {
          _arrayInitVarNames.add(match.group(2)!);
        }
      }
    }
  }
}
