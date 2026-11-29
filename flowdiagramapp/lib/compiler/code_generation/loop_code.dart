part of '../code_generator_advanced.dart';

/// Detección y generación de ciclos while y do-while formados con nodos de decisión.
extension _CodeGenLoopDetection on AdvancedCodeGenerator {
  /// Verifica si un nodo es el inicio de un bucle do-while por metadata
  bool _isDoWhileBodyNodeByMetadata(DiagramNode node) {
    return node.metadata['structureType'] == 'loop' &&
        node.metadata['loopType'] == 'do-while' &&
        node.metadata['role'] == 'loop-body';
  }

  /// Verifica si un nodo es la condición de un do-while por metadata
  bool _isDoWhileConditionNodeByMetadata(DiagramNode node) {
    return node.metadata['structureType'] == 'loop' &&
        node.metadata['loopType'] == 'do-while' &&
        node.metadata['role'] == 'loop-condition';
  }

  /// Verifica si un nodo es el inicio de un bucle do-while
  /// Detecta por metadata O por estructura del grafo (auto-detected)
  bool _isDoWhileBodyNode(DiagramNode node) {
    // Por metadata explícita
    if (_isDoWhileBodyNodeByMetadata(node)) return true;
    // Por detección automática del grafo
    if (_autoDetectedDoWhileBodyIds.contains(node.id)) return true;
    return false;
  }

  /// Verifica si un nodo decisión es la condición de un bucle do-while
  /// Detecta tanto por metadata como por estructura del grafo
  bool _isDoWhileConditionNode(DiagramNode node) {
    // Detección por metadata explícita
    if (_isDoWhileConditionNodeByMetadata(node)) return true;
    // Detección automática: si este node es el condition de algún do-while auto-detectado
    if (_autoDetectedDoWhileConditionMap.values.contains(node.id)) return true;
    return false;
  }

  /// Verifica si un nodo decisión es la cabecera de un ciclo while
  /// Detecta por metadata O por presencia de back-edge en conexiones
  bool _isWhileLoopDecision(DiagramNode node, List<Connection> connections) {
    if (node.type != NodeType.decision) return false;
    // Si es una condición de do-while, NO es un while normal
    if (_isDoWhileConditionNode(node)) return false;

    // Detección por metadata explícita
    if (node.metadata['structureType'] == 'loop' &&
        (node.metadata['loopType'] == 'while' ||
            node.metadata['role'] == 'loop-condition')) {
      return true;
    }

    // Detección automática por grafo: si alguna conexión incoming
    // hacia este decision node tiene isLoopBack = true,
    // entonces es un while loop
    final hasIncomingLoopBack =
        connections.any((c) => c.target.id == node.id && c.isLoopBack);
    if (hasIncomingLoopBack) return true;

    return false;
  }

  /// Genera código while desde un nodo de decisión (rombo)
  void _generateWhileFromDecision(
    DiagramNode node,
    List<DiagramNode> allNodes,
    List<Connection> connections,
    SymbolTable symbolTable,
    StringBuffer buffer,
    String indent,
  ) {
    final condition = _formatCondition(_normalizeNodeText(node.text));

    if (options.includeComments) {
      buffer.writeln('$indent// Bucle while');
    }

    buffer.writeln('${indent}while ($condition) {');

    // Encontrar la rama del cuerpo del while (Sí/Yes/True/Verdadero)
    final outgoing = connections
        .where((c) => c.source.id == node.id && !c.isLoopBack)
        .toList();

    final bodyBranch = outgoing.where((c) {
      final label = c.label.toLowerCase();
      return label == 'sí' ||
          label == 'si' ||
          label == 'yes' ||
          label == 'true' ||
          label == 'verdadero';
    });

    final exitBranch = outgoing.where((c) {
      final label = c.label.toLowerCase();
      return label == 'no' || label == 'false' || label == 'falso';
    });

    // Track visited nodes within the loop body to prevent cycles
    final visitedInBody = <String>{};

    for (final conn in bodyBranch) {
      _generateLoopBodyCode(conn.target, allNodes, connections, symbolTable,
          buffer, indent + options.indentation, visitedInBody, node.id,
          followNextConnections: true);
    }

    buffer.writeln('$indent}');

    // Generar código de la rama de salida del while (lo que viene después)
    for (final conn in exitBranch) {
      // No marcar como emitted para que el flujo principal pueda recogerlos
      // pero solo si no fueron emitidos ya
      if (!_emittedNodeIds.contains(conn.target.id)) {
        _generateNodeCode(
            conn.target, allNodes, connections, symbolTable, buffer);
      }
    }
  }

  /// Genera código do-while desde el nodo body
  /// Soporta nodos de cualquier tipo (process, data, etc.) y múltiples nodos en el body
  void _generateDoWhileFromBody(
    DiagramNode bodyNode,
    List<DiagramNode> allNodes,
    List<Connection> connections,
    SymbolTable symbolTable,
    StringBuffer buffer,
    String indent,
  ) {
    if (options.includeComments) {
      buffer.writeln('$indent// Bucle do-while');
    }

    buffer.writeln('${indent}do {');

    final bodyIndent = indent + options.indentation;

    // Generar código del cuerpo: recorrer toda la cadena de nodos
    // entre el body-start y la condición
    final visitedInDoWhile = <String>{};
    _generateDoWhileBodyChain(bodyNode, allNodes, connections, symbolTable,
        buffer, bodyIndent, visitedInDoWhile);

    // Encontrar el nodo de condición del do-while
    DiagramNode? conditionNode =
        _findDoWhileCondition(bodyNode, connections, visitedInDoWhile);

    if (conditionNode != null) {
      _emittedNodeIds.add(conditionNode.id);

      // Determinar cuál rama hace loopback y cuál sale
      // Para generar nodos intermedios en la rama de repetición y
      // determinar la condición correcta del while()
      final allOutgoing =
          connections.where((c) => c.source.id == conditionNode.id).toList();

      // Encontrar la rama que eventualmente hace loopback al bodyNode
      Connection? loopbackBranchConn;
      Connection? exitBranchConn;
      // También considerar conexiones directas de loopback
      final directLoopback = allOutgoing.where((c) => c.isLoopBack).toList();

      if (directLoopback.isNotEmpty) {
        // El loopback sale directamente del condition node
        loopbackBranchConn = directLoopback.first;
        // La rama de salida es la otra
        exitBranchConn = allOutgoing.where((c) => !c.isLoopBack).isEmpty
            ? null
            : allOutgoing.firstWhere((c) => !c.isLoopBack);
      } else {
        // El loopback es indirecto (pasa por nodos intermedios)
        // Determinar cuál rama lleva eventualmente al loopback
        for (final conn in allOutgoing) {
          if (_pathLeadsToLoopback(conn.target, bodyNode.id, connections)) {
            loopbackBranchConn = conn;
          } else {
            exitBranchConn = conn;
          }
        }
      }

      // Generar nodos intermedios en la rama de repetición
      // (nodos entre el decision y el loopback, ej: "Mostrar menor")
      if (loopbackBranchConn != null && !loopbackBranchConn.isLoopBack) {
        // Hay nodos intermedios antes del loopback
        _generateDoWhileRepeatBranchNodes(
            loopbackBranchConn.target,
            bodyNode.id,
            allNodes,
            connections,
            symbolTable,
            buffer,
            bodyIndent);
      }

      // Determinar la condición del while()
      String condition;
      if (conditionNode.metadata['condition'] != null) {
        condition = conditionNode.metadata['condition'].toString();
      } else {
        String rawCondition =
            _formatCondition(_normalizeNodeText(conditionNode.text));
        // Determinar si necesitamos negar la condición
        // Si la rama de SALIDA es la "Verdadero", la condición de repetición
        // es la negación: !(condición)
        if (exitBranchConn != null) {
          final exitLabel = exitBranchConn.label.toLowerCase();
          final isExitOnTrue = exitLabel == 'verdadero' ||
              exitLabel == 'sí' ||
              exitLabel == 'si' ||
              exitLabel == 'yes' ||
              exitLabel == 'true';
          if (isExitOnTrue) {
            // La rama true sale del ciclo, así que repetimos cuando es false
            condition = '!($rawCondition)';
          } else {
            // La rama false sale del ciclo (o sin etiqueta), repetimos cuando es true
            condition = rawCondition;
          }
        } else {
          condition = rawCondition;
        }
      }

      buffer.writeln('$indent} while ($condition);');

      // Generar lo que viene después del do-while (la rama de salida)
      if (exitBranchConn != null &&
          !_emittedNodeIds.contains(exitBranchConn.target.id)) {
        _generateNodeCode(
            exitBranchConn.target, allNodes, connections, symbolTable, buffer);
      }
    } else {
      buffer.writeln('$indent} while (1); // TODO: Agregar condición');
    }
  }

  /// Genera código para la cadena de nodos en el cuerpo del do-while
  void _generateDoWhileBodyChain(
    DiagramNode node,
    List<DiagramNode> allNodes,
    List<Connection> connections,
    SymbolTable symbolTable,
    StringBuffer buffer,
    String indent,
    Set<String> visited,
  ) {
    if (visited.contains(node.id)) return;
    visited.add(node.id);
    _emittedNodeIds.add(node.id);

    // Si llegamos a la condición del do-while, detenernos
    if (_isDoWhileConditionNode(node) ||
        (node.type == NodeType.decision &&
            connections.any((c) => c.source.id == node.id && c.isLoopBack))) {
      return;
    }

    // Generar código según el tipo del nodo
    switch (node.type) {
      case NodeType.data:
        _generateDataCode(node, symbolTable, buffer, indent);
        break;
      case NodeType.process:
        _generateProcessCode(node, symbolTable, buffer, indent);
        break;
      case NodeType.decision:
        _generateDecisionCode(
            node, allNodes, connections, symbolTable, buffer, indent);
        break;
      case NodeType.comment:
        _generateCommentCode(node, buffer, indent);
        break;
      default:
        break;
    }

    // Seguir la cadena de nodos (no loopback)
    final nextConns = connections
        .where((c) => c.source.id == node.id && !c.isLoopBack)
        .toList();
    for (final conn in nextConns) {
      _generateDoWhileBodyChain(conn.target, allNodes, connections, symbolTable,
          buffer, indent, visited);
    }
  }

  /// Encuentra el nodo de condición del do-while buscando desde el body
  DiagramNode? _findDoWhileCondition(
    DiagramNode bodyStart,
    List<Connection> connections,
    Set<String> visited,
  ) {
    // Buscar el decision node al que se llega desde el body
    final toVisit = <DiagramNode>[bodyStart];
    final seen = <String>{};

    while (toVisit.isNotEmpty) {
      final current = toVisit.removeAt(0);
      if (seen.contains(current.id)) continue;
      seen.add(current.id);

      final outgoing =
          connections.where((c) => c.source.id == current.id && !c.isLoopBack);
      for (final conn in outgoing) {
        if (_isDoWhileConditionNode(conn.target)) {
          return conn.target;
        }
        if (conn.target.type == NodeType.decision &&
            connections
                .any((c) => c.source.id == conn.target.id && c.isLoopBack)) {
          return conn.target;
        }
        toVisit.add(conn.target);
      }
    }
    return null;
  }

  /// Verifica si un camino desde un nodo eventualmente llega a un loopback
  /// que apunta al bodyStartId
  bool _pathLeadsToLoopback(
    DiagramNode fromNode,
    String bodyStartId,
    List<Connection> connections,
  ) {
    final queue = <String>[fromNode.id];
    final seen = <String>{};
    while (queue.isNotEmpty) {
      final currentId = queue.removeAt(0);
      if (seen.contains(currentId)) continue;
      seen.add(currentId);
      for (final conn in connections.where((c) => c.source.id == currentId)) {
        if (conn.isLoopBack && conn.target.id == bodyStartId) return true;
        if (!conn.isLoopBack) queue.add(conn.target.id);
      }
    }
    return false;
  }

  /// Genera código para nodos intermedios en la rama de repetición del do-while
  /// (nodos entre el decision y el loopback, ej: "Mostrar Eres menor")
  void _generateDoWhileRepeatBranchNodes(
    DiagramNode node,
    String bodyStartId,
    List<DiagramNode> allNodes,
    List<Connection> connections,
    SymbolTable symbolTable,
    StringBuffer buffer,
    String indent,
  ) {
    // No generar si ya fue emitido o si es el bodyStart (loopback target)
    if (_emittedNodeIds.contains(node.id)) return;
    if (node.id == bodyStartId) return;
    _emittedNodeIds.add(node.id);

    // Generar código según el tipo del nodo
    switch (node.type) {
      case NodeType.data:
        _generateDataCode(node, symbolTable, buffer, indent);
        break;
      case NodeType.process:
        _generateProcessCode(node, symbolTable, buffer, indent);
        break;
      case NodeType.comment:
        _generateCommentCode(node, buffer, indent);
        break;
      default:
        break;
    }

    // Seguir la cadena (no loopback)
    final nextConns = connections
        .where((c) => c.source.id == node.id && !c.isLoopBack)
        .toList();
    for (final conn in nextConns) {
      _generateDoWhileRepeatBranchNodes(conn.target, bodyStartId, allNodes,
          connections, symbolTable, buffer, indent);
    }
  }

  /// Sigue las conexiones de salida de un nodo do-while condition
  /// que fue omitido porque ya fue procesado
  void _skipToDoWhileExit(
    DiagramNode conditionNode,
    List<DiagramNode> allNodes,
    List<Connection> connections,
    SymbolTable symbolTable,
    StringBuffer buffer,
  ) {
    // La rama de salida del do-while ya fue generada por
    // _generateDoWhileExitBranch, así que no necesitamos hacer nada aquí.
    // Los nodos de salida ya están marcados como emitidos.
  }

  /// Formatea una condición para código C
  String _formatCondition(String text) {
    // Normalize newlines first (in case caller didn't pre-normalize)
    String condition = text
        .replaceAll('\r\n', ' ')
        .replaceAll('\n', ' ')
        .replaceAll('\r', ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    // Remover signos de interrogación
    condition = condition.replaceAll('¿', '').replaceAll('?', '');

    // Formatear operadores
    condition = condition
        .replaceAll(' Y ', ' && ')
        .replaceAll(' y ', ' && ')
        .replaceAll(' AND ', ' && ')
        .replaceAll(' O ', ' || ')
        .replaceAll(' o ', ' || ')
        .replaceAll(' OR ', ' || ')
        .replaceAll(' = ', ' == ')
        .replaceAll('<>', '!=')
        .replaceAll('≤', '<=')
        .replaceAll('≥', '>=')
        .replaceAll('≠', '!=');

    return condition;
  }
}
