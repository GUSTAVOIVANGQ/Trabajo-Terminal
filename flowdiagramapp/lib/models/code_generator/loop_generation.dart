part of '../code_generator.dart';

// Generador heredado: detección y generación de ciclos (for, while, do-while).

/// Detecta el tipo de bucle (for, while, do-while)
/// Prioridad 1: Metadata explícito
/// Prioridad 2: Patrón de texto
String _detectLoopType(DiagramNode node) {
  // Prioridad 1: Metadata explícito
  if (node.metadata['loopType'] != null) {
    return node.metadata['loopType'];
  }

  // Prioridad 2: Palabra clave explícita en el texto
  final text = node.text.trim().toLowerCase();
  if (text.startsWith('for(') || text.startsWith('for (')) {
    return 'for';
  }
  if (text.startsWith('while(') || text.startsWith('while (')) {
    return 'while';
  }
  if (text.startsWith('do ') || text.contains('do {')) {
    return 'do-while';
  }

  // Prioridad 3: Análisis de patrón
  // For típicamente tiene 3 partes: init; condition; increment
  if (text.split(';').length >= 3) {
    return 'for';
  }

  // Por defecto: while
  return 'while';
}

/// Verifica si un nodo forma parte de una estructura de bucle basado en metadata
bool _isLoopNode(DiagramNode node) {
  return node.metadata['structureType'] == 'loop';
}

/// Verifica si un nodo (process o data) es el inicio de un bucle do-while.
/// CORREGIDO: acepta NodeType.data además de NodeType.process,
/// porque el paralelogramo de entrada/salida también puede ser body del do-while.
bool _isDoWhileBodyNode(DiagramNode node) {
  return (node.type == NodeType.process || node.type == NodeType.data) &&
      node.metadata['structureType'] == 'loop' &&
      node.metadata['loopType'] == 'do-while' &&
      node.metadata['role'] == 'loop-body';
}

/// Verifica si un nodo decisión es la condición de un bucle do-while
bool _isDoWhileConditionNode(DiagramNode node) {
  return node.metadata['structureType'] == 'loop' &&
      node.metadata['loopType'] == 'do-while' &&
      node.metadata['role'] == 'loop-condition';
}

/// Genera código for loop basado en metadata
void _generateForLoopCode(
  DiagramNode loopNode,
  List<DiagramNode> allNodes,
  List<Connection> connections,
  StringBuffer code,
  String indent,
  Map<String, bool> processedNodes,
) {
  // Extraer parámetros del for desde metadata o texto
  String initialization = loopNode.metadata['initialization'] ??
      _extractForInitialization(loopNode.text);
  String condition =
      loopNode.metadata['condition'] ?? _extractForCondition(loopNode.text);
  String increment =
      loopNode.metadata['increment'] ?? _extractForIncrement(loopNode.text);

  code.writeln("${indent}for ($initialization; $condition; $increment) {");

  _generateLoopBody(
      loopNode, allNodes, connections, code, indent + "    ", processedNodes);

  code.writeln("${indent}}");

  // Procesar nodos después del bucle
  _processLoopExit(
      loopNode, allNodes, connections, code, indent, processedNodes);
}

/// Extrae la inicialización del for desde el texto
String _extractForInitialization(String text) {
  // Buscar patrón for(init; condition; increment)
  final match = RegExp(r'for\s*\(\s*([^;]+);').firstMatch(text);
  if (match != null) {
    return match.group(1)?.trim() ?? 'int i = 0';
  }
  return 'int i = 0';
}

/// Extrae la condición del for desde el texto
String _extractForCondition(String text) {
  // Buscar patrón for(init; condition; increment)
  final match = RegExp(r'for\s*\([^;]+;\s*([^;]+);').firstMatch(text);
  if (match != null) {
    return match.group(1)?.trim() ?? 'i < 10';
  }
  return 'i < 10';
}

/// Extrae el incremento del for desde el texto
String _extractForIncrement(String text) {
  // Buscar patrón for(init; condition; increment)
  final match = RegExp(r'for\s*\([^;]+;[^;]+;\s*([^)]+)\)').firstMatch(text);
  if (match != null) {
    return match.group(1)?.trim() ?? 'i++';
  }
  return 'i++';
}

/// Genera código while loop basado en metadata
void _generateWhileLoopCode(
  DiagramNode loopNode,
  List<DiagramNode> allNodes,
  List<Connection> connections,
  StringBuffer code,
  String indent,
  Map<String, bool> processedNodes,
) {
  // Extraer condición desde metadata o texto
  String condition =
      loopNode.metadata['condition'] ?? _extractLoopCondition(loopNode.text);

  code.writeln("${indent}while ($condition) {");

  _generateLoopBody(
      loopNode, allNodes, connections, code, indent + "    ", processedNodes);

  code.writeln("${indent}}");

  // Procesar nodos después del bucle
  _processLoopExit(
      loopNode, allNodes, connections, code, indent, processedNodes);
}

/// Genera código do-while loop
void _generateDoWhileLoopCode(
  DiagramNode loopNode,
  List<DiagramNode> allNodes,
  List<Connection> connections,
  StringBuffer code,
  String indent,
  Map<String, bool> processedNodes,
) {
  code.writeln("${indent}do {");

  _generateLoopBody(
      loopNode, allNodes, connections, code, indent + "    ", processedNodes);

  // Extraer condición
  String condition =
      loopNode.metadata['condition'] ?? _extractLoopCondition(loopNode.text);

  code.writeln("${indent}} while ($condition);");

  // Procesar nodos después del bucle
  _processLoopExit(
      loopNode, allNodes, connections, code, indent, processedNodes);
}

/// Genera código do-while desde el nodo body (nueva estructura).
/// CORREGIDO: soporta cuerpos con múltiples nodos y NodeType.data correctamente.
///
/// Estructura válida:
///   bodyNode (data/process, role=loop-body)
///     → [nodos intermedios opcionales, todos con structureType=loop o sin metadata]
///       → conditionNode (decision, role=loop-condition)
///         → true/Sí: isLoopBack → bodyNode   (repite el cuerpo)
///         → false/No: nodo de salida          (sale del bucle)
void _generateDoWhileFromBodyNode(
  DiagramNode bodyNode,
  List<DiagramNode> allNodes,
  List<Connection> connections,
  StringBuffer code,
  String indent,
  Map<String, bool> processedNodes,
) {
  code.writeln("${indent}do {");

  // ── Recorrer todos los nodos del cuerpo hasta encontrar el conditionNode ──
  DiagramNode? conditionNode;
  DiagramNode current = bodyNode;
  final Set<String> visitedInBody = {};

  while (true) {
    if (visitedInBody.contains(current.id)) break; // Protección anti-ciclo
    visitedInBody.add(current.id);
    processedNodes[current.id] = true;

    // Generar código C del nodo actual según su tipo
    _generateDoWhileBodyNodeCode(current, code, indent + "    ");

    // Buscar el siguiente nodo (ignorar loopbacks)
    final outConns =
        connections.where((c) => c.source == current && !c.isLoopBack).toList();

    if (outConns.isEmpty) break;

    // Separar: ¿el destino es la condición del do-while, o es otro nodo del cuerpo?
    DiagramNode? nextBodyNode;
    for (final conn in outConns) {
      if (_isDoWhileConditionNode(conn.target) ||
          conn.target.type == NodeType.decision) {
        conditionNode = conn.target;
        break;
      } else {
        nextBodyNode ??= conn.target;
      }
    }

    if (conditionNode != null) break; // Encontramos el fin del cuerpo
    if (nextBodyNode == null) break;
    current = nextBodyNode; // Avanzar al siguiente nodo del cuerpo
  }

  // ── Emitir cierre del do-while ──
  if (conditionNode != null) {
    processedNodes[conditionNode.id] = true;

    // Extraer la condición: preferir metadata['condition'] sobre el texto
    final condition = conditionNode.metadata['condition'] as String? ??
        _extractLoopCondition(conditionNode.text);

    code.writeln("${indent}} while ($condition);");

    // ── Procesar nodos después del bucle (rama de salida = No/False) ──
    // Buscar la conexión de salida. Si tiene etiqueta "No/Falso/False", usarla.
    // Si no hay etiquetas en ninguna conexión, tomar la que no sea loopback.
    final allExitConns = connections
        .where((c) => c.source == conditionNode && !c.isLoopBack)
        .toList();

    final hasAnyLabel = allExitConns.any((c) => c.label.isNotEmpty);

    final exitConns = hasAnyLabel
        ? allExitConns.where((c) {
            final lbl = c.label.toLowerCase();
            return lbl.contains('no') ||
                lbl.contains('falso') ||
                lbl.contains('false');
          }).toList()
        : allExitConns; // Sin etiquetas: toda conexión no-loopback es salida

    for (final conn in exitConns) {
      CodeGenerator._generateCNodeCode(
          conn.target, allNodes, connections, code, indent, processedNodes);
    }
  } else {
    // Guard: no se encontró conditionNode
    code.writeln(
        "${indent}} while (1); // TODO: Verificar condición del bucle");
  }
}

/// Genera el código C de un nodo individual dentro del cuerpo de un do-while.
/// Respeta el tipo real del nodo: data → scanf/printf, process → sentencia.
void _generateDoWhileBodyNodeCode(
  DiagramNode node,
  StringBuffer code,
  String indent,
) {
  switch (node.type) {
    case NodeType.data:
      final text = node.text.toLowerCase();
      final isInput = text.contains('leer') ||
          text.contains('ingresar') ||
          text.contains('input') ||
          text.contains('scanf');
      final isOutput = text.contains('mostrar') ||
          text.contains('escribir') ||
          text.contains('imprimir') ||
          text.contains('printf') ||
          text.contains('print');

      if (isInput) {
        // Priorizar metadata['varName'] si existe (más preciso que parsear el texto)
        final varName = node.metadata['varName'] as String?;
        final inputType = node.metadata['inputType'] as String? ?? 'int';
        if (varName != null) {
          final fmt = inputType == 'float'
              ? '%f'
              : inputType == 'char'
                  ? ' %c'
                  : inputType == 'string'
                      ? '%s'
                      : '%d';
          final addr = (inputType == 'string') ? varName : '&$varName';
          code.writeln("${indent}// Entrada: ${node.text}");
          code.writeln('${indent}scanf("$fmt", $addr);');
        } else {
          code.writeln("${indent}// Entrada: ${node.text}");
          code.writeln(
              "${indent}${_formatCInputStatement(node.text, node.metadata['inputType'] as String?)};");
        }
      } else if (isOutput) {
        code.writeln("${indent}// Salida: ${node.text}");
        code.writeln("${indent}${_formatCOutputStatement(node.text)};");
      } else {
        code.writeln("${indent}// Dato: ${node.text}");
        code.writeln("${indent}${_formatCOutputStatement(node.text)};");
      }
      break;

    case NodeType.process:
      code.writeln("${indent}// Proceso: ${node.text}");
      code.writeln("${indent}${_formatCProcessStatement(node.text)};");
      break;

    case NodeType.predefinedProcess:
      code.writeln("${indent}${_formatSubprocessCall(node.text)};");
      break;

    default:
      // Terminales, conectores, etc. no generan código en el cuerpo del bucle
      break;
  }
}

/// Procesa la salida de un nodo condición do-while
void _processDoWhileExit(
  DiagramNode conditionNode,
  List<DiagramNode> allNodes,
  List<Connection> connections,
  StringBuffer code,
  String indent,
  Map<String, bool> processedNodes,
) {
  // Solo procesar si no ha sido procesado desde el body
  if (processedNodes[conditionNode.id] == true) {
    return;
  }

  // Procesar nodos después del bucle (salida Falso)
  final exitConnections = connections.where((conn) =>
      conn.source == conditionNode &&
      !conn.isLoopBack &&
      (conn.label.toLowerCase().contains('no') ||
          conn.label.toLowerCase().contains('falso') ||
          conn.label.toLowerCase().contains('false')));

  for (final conn in exitConnections) {
    CodeGenerator._generateCNodeCode(
        conn.target, allNodes, connections, code, indent, processedNodes);
  }
}

// Genera código para bucles en C
void _generateCLoopCode(
  DiagramNode loopNode,
  List<DiagramNode> allNodes,
  List<Connection> connections,
  StringBuffer code,
  String indent,
  Map<String, bool> processedNodes,
) {
  // Analizar el texto del bucle para determinar el tipo
  final loopText = loopNode.text.toLowerCase();

  if (loopText.contains('while') || loopText.contains('mientras')) {
    _generateWhileLoop(
        loopNode, allNodes, connections, code, indent, processedNodes);
  } else if (loopText.contains('for') || loopText.contains('para')) {
    _generateForLoop(
        loopNode, allNodes, connections, code, indent, processedNodes);
  } else if (loopText.contains('do') || loopText.contains('hacer')) {
    _generateDoWhileLoop(
        loopNode, allNodes, connections, code, indent, processedNodes);
  } else {
    // Bucle genérico - usar while por defecto
    _generateGenericLoop(
        loopNode, allNodes, connections, code, indent, processedNodes);
  }
}

// Genera un bucle while
void _generateWhileLoop(
  DiagramNode loopNode,
  List<DiagramNode> allNodes,
  List<Connection> connections,
  StringBuffer code,
  String indent,
  Map<String, bool> processedNodes,
) {
  String condition = _extractLoopCondition(loopNode.text);
  code.writeln("${indent}while ($condition) {");

  _generateLoopBody(
      loopNode, allNodes, connections, code, indent + "    ", processedNodes);

  code.writeln("${indent}}");

  // Procesar nodos después del bucle
  _processLoopExit(
      loopNode, allNodes, connections, code, indent, processedNodes);
}

// Genera un bucle for
void _generateForLoop(
  DiagramNode loopNode,
  List<DiagramNode> allNodes,
  List<Connection> connections,
  StringBuffer code,
  String indent,
  Map<String, bool> processedNodes,
) {
  String forStatement = _extractForStatement(loopNode.text);
  code.writeln("${indent}for ($forStatement) {");

  _generateLoopBody(
      loopNode, allNodes, connections, code, indent + "    ", processedNodes);

  code.writeln("${indent}}");

  // Procesar nodos después del bucle
  _processLoopExit(
      loopNode, allNodes, connections, code, indent, processedNodes);
}

// Genera un bucle do-while
void _generateDoWhileLoop(
  DiagramNode loopNode,
  List<DiagramNode> allNodes,
  List<Connection> connections,
  StringBuffer code,
  String indent,
  Map<String, bool> processedNodes,
) {
  String condition = _extractLoopCondition(loopNode.text);
  code.writeln("${indent}do {");

  _generateLoopBody(
      loopNode, allNodes, connections, code, indent + "    ", processedNodes);

  code.writeln("${indent}} while ($condition);");

  // Procesar nodos después del bucle
  _processLoopExit(
      loopNode, allNodes, connections, code, indent, processedNodes);
}

// Genera un bucle genérico (while)
void _generateGenericLoop(
  DiagramNode loopNode,
  List<DiagramNode> allNodes,
  List<Connection> connections,
  StringBuffer code,
  String indent,
  Map<String, bool> processedNodes,
) {
  // Si no hay condición específica, usar una condición básica
  String condition = loopNode.text.isEmpty
      ? "/* condición */"
      : _formatCCondition(loopNode.text);
  code.writeln("${indent}while ($condition) {");

  _generateLoopBody(
      loopNode, allNodes, connections, code, indent + "    ", processedNodes);

  code.writeln("${indent}}");

  // Procesar nodos después del bucle
  _processLoopExit(
      loopNode, allNodes, connections, code, indent, processedNodes);
}

// Genera el cuerpo del bucle
void _generateLoopBody(
  DiagramNode loopNode,
  List<DiagramNode> allNodes,
  List<Connection> connections,
  StringBuffer code,
  String indent,
  Map<String, bool> processedNodes,
) {
  // Encontrar nodos dentro del bucle (conectados desde el nodo de bucle)
  final loopConnections =
      connections.where((conn) => conn.source == loopNode).toList();

  for (final connection in loopConnections) {
    // Solo procesar nodos que forman parte del cuerpo del bucle
    // (no la salida del bucle)
    if (!_isLoopExitConnection(connection, loopNode, connections)) {
      CodeGenerator._generateCNodeCode(
        connection.target,
        allNodes,
        connections,
        code,
        indent,
        Map.from(processedNodes), // Copia para evitar marcar como procesados
      );
    }
  }
}

// Procesa la salida del bucle
void _processLoopExit(
  DiagramNode loopNode,
  List<DiagramNode> allNodes,
  List<Connection> connections,
  StringBuffer code,
  String indent,
  Map<String, bool> processedNodes,
) {
  final exitConnections = connections
      .where((conn) =>
          conn.source == loopNode &&
          _isLoopExitConnection(conn, loopNode, connections))
      .toList();

  for (final connection in exitConnections) {
    CodeGenerator._generateCNodeCode(
      connection.target,
      allNodes,
      connections,
      code,
      indent,
      processedNodes,
    );
  }
}

// Determina si una conexión es una salida del bucle
bool _isLoopExitConnection(
  Connection connection,
  DiagramNode loopNode,
  List<Connection> allConnections,
) {
  // Una conexión es de salida si no tiene camino de retorno al bucle
  return !_hasReturnPath(
      connection.target, loopNode, allConnections, Set<String>());
}

// Genera el cuerpo de un while, deteniéndose antes del loop back
void _generateWhileLoopBody(
  DiagramNode currentNode,
  DiagramNode whileDecisionNode,
  List<DiagramNode> allNodes,
  List<Connection> connections,
  StringBuffer code,
  String indent,
  Map<String, bool> processedNodes,
) {
  // Si ya procesamos este nodo o es el nodo de decisión del while, detenernos
  if (processedNodes[currentNode.id] == true) {
    return;
  }
  if (currentNode.id == whileDecisionNode.id) {
    return; // Llegamos al loop back, no generar más código
  }

  processedNodes[currentNode.id] = true;

  // Verificar si este nodo conecta de vuelta al while (es el último del cuerpo)
  final outConnections =
      connections.where((conn) => conn.source == currentNode).toList();

  bool connectsBackToWhile =
      outConnections.any((conn) => conn.target.id == whileDecisionNode.id);

  // Generar código según el tipo de nodo
  switch (currentNode.type) {
    case NodeType.process:
      code.writeln("${indent}// Proceso: ${currentNode.text}");
      code.writeln("${indent}${_formatCProcessStatement(currentNode.text)};");
      break;

    case NodeType.data:
      final dataText = currentNode.text.toLowerCase();
      final isInput = dataText.contains('leer') ||
          dataText.contains('input') ||
          dataText.contains('ingresar') ||
          dataText.contains('scanf');
      final isOutput = dataText.contains('mostrar') ||
          dataText.contains('imprimir') ||
          dataText.contains('print') ||
          dataText.contains('escribir') ||
          dataText.contains('printf');

      if (isInput) {
        code.writeln("${indent}// Entrada: ${currentNode.text}");
        code.writeln(
            "${indent}${_formatCInputStatement(currentNode.text, currentNode.metadata['inputType'] as String?)};");
      } else if (isOutput) {
        code.writeln("${indent}// Salida: ${currentNode.text}");
        code.writeln("${indent}${_formatCOutputStatement(currentNode.text)};");
      } else {
        code.writeln("${indent}// Dato: ${currentNode.text}");
        code.writeln("${indent}${_formatCOutputStatement(currentNode.text)};");
      }
      break;

    case NodeType.decision:
      // Decisión dentro del while (if-else anidado)
      code.writeln("${indent}// Decisión: ${currentNode.text}");
      code.writeln("${indent}if (${_formatCCondition(currentNode.text)}) {");

      final decisionConnections =
          connections.where((conn) => conn.source == currentNode).toList();

      Connection? trueConn;
      Connection? falseConn;

      for (var conn in decisionConnections) {
        final label = conn.label.toLowerCase();
        if (label.contains('true') ||
            label.contains('sí') ||
            label.contains('yes')) {
          trueConn = conn;
        } else if (label.contains('false') || label.contains('no')) {
          falseConn = conn;
        }
      }

      trueConn ??=
          decisionConnections.isNotEmpty ? decisionConnections.first : null;
      falseConn ??=
          decisionConnections.length > 1 ? decisionConnections[1] : null;

      if (trueConn != null && trueConn.target.id != whileDecisionNode.id) {
        _generateWhileLoopBody(
          trueConn.target,
          whileDecisionNode,
          allNodes,
          connections,
          code,
          indent + "    ",
          Map<String, bool>.from(processedNodes),
        );
      }

      if (falseConn != null && falseConn.target.id != whileDecisionNode.id) {
        code.writeln("${indent}} else {");
        _generateWhileLoopBody(
          falseConn.target,
          whileDecisionNode,
          allNodes,
          connections,
          code,
          indent + "    ",
          Map<String, bool>.from(processedNodes),
        );
      }

      code.writeln("${indent}}");
      return; // Las decisiones manejan sus propias conexiones

    default:
      // Otros tipos de nodos
      if (currentNode.type != NodeType.terminal) {
        code.writeln(
            "${indent}// ${currentNode.type.name}: ${currentNode.text}");
      }
      break;
  }

  // Si no conecta de vuelta al while, procesar los siguientes nodos
  if (!connectsBackToWhile) {
    for (final conn in outConnections) {
      if (conn.target.id != whileDecisionNode.id) {
        _generateWhileLoopBody(
          conn.target,
          whileDecisionNode,
          allNodes,
          connections,
          code,
          indent,
          processedNodes,
        );
      }
    }
  }
}

// Verifica si hay un camino de retorno al bucle
bool _hasReturnPath(
  DiagramNode currentNode,
  DiagramNode loopNode,
  List<Connection> connections,
  Set<String> visited,
) {
  if (visited.contains(currentNode.id)) {
    return false;
  }
  visited.add(currentNode.id);

  if (currentNode.id == loopNode.id) {
    return true;
  }

  final outConnections =
      connections.where((conn) => conn.source == currentNode).toList();
  for (final connection in outConnections) {
    if (_hasReturnPath(
        connection.target, loopNode, connections, Set.from(visited))) {
      return true;
    }
  }

  return false;
}

// Extrae la condición del bucle desde el texto
String _extractLoopCondition(String text) {
  // Buscar patrones comunes de condiciones
  if (text.contains('(') && text.contains(')')) {
    final start = text.indexOf('(');
    final end = text.lastIndexOf(')');
    if (start != -1 && end != -1 && end > start) {
      return text.substring(start + 1, end);
    }
  }

  // Si contiene operadores de comparación, usar como condición
  if (text.contains('==') ||
      text.contains('>') ||
      text.contains('<') ||
      text.contains('>=') ||
      text.contains('<=') ||
      text.contains('!=')) {
    return text;
  }

  // Condición por defecto
  return "/* $text */";
}

// Extrae la declaración for desde el texto
String _extractForStatement(String text) {
  // Buscar patrón for(init; condition; increment)
  if (text.contains('(') && text.contains(')')) {
    final start = text.indexOf('(');
    final end = text.lastIndexOf(')');
    if (start != -1 && end != -1 && end > start) {
      return text.substring(start + 1, end);
    }
  }

  // Patrón básico por defecto
  return "int i = 0; i < 10; i++";
}
