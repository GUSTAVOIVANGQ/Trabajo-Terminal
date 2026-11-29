part of '../code_generator.dart';

// Generador heredado: detección y generación de estructuras switch.

// ============================================================
// MÉTODOS DE DETECCIÓN INTELIGENTE (FASE 3)
// ============================================================

/// Detecta si un nodo es parte de una estructura switch
/// Prioridad 1: Metadata explícito
/// Prioridad 2: Patrón de texto
bool _isSwitchStatement(DiagramNode node) {
  // Prioridad 1: Metadata explícito
  if (node.metadata['structureType'] == 'switch' &&
      node.metadata['role'] == 'switch-header') {
    return true;
  }

  // Prioridad 2: Patrón de texto
  final text = node.text.trim().toLowerCase();
  return text.startsWith('switch(') || text.startsWith('switch (');
}

/// Detecta si un nodo de decisión es un case de switch
bool _isSwitchCase(DiagramNode node) {
  return node.metadata['structureType'] == 'switch' &&
      node.metadata['role'] == 'switch-case';
}

/// Genera código switch completo basado en metadata
void _generateSwitchCode(
  DiagramNode switchNode,
  List<DiagramNode> allNodes,
  List<Connection> connections,
  StringBuffer code,
  String indent,
  Map<String, bool> processedNodes,
) {
  // Extraer variable del switch (desde metadata o texto)
  String switchVar = switchNode.metadata['variable'] ??
      _extractSwitchVariable(switchNode.text);

  code.writeln("${indent}switch ($switchVar) {");

  // Buscar todos los nodos case conectados
  final outConnections =
      connections.where((conn) => conn.source == switchNode).toList();

  for (final connection in outConnections) {
    final targetNode = connection.target;

    // Verificar si es un case
    if (_isSwitchCase(targetNode)) {
      String caseValue = targetNode.metadata['caseValue'] ??
          _extractCaseValue(targetNode.text);
      code.writeln("${indent}    case $caseValue:");

      // Generar código del cuerpo del case
      _generateSwitchCaseBody(targetNode, allNodes, connections, code,
          indent + "        ", processedNodes);

      code.writeln("${indent}        break;");
    }
  }

  // Agregar default si existe
  final defaultCase = outConnections.firstWhere(
    (conn) => conn.target.metadata['role'] == 'switch-default',
    orElse: () => Connection(source: switchNode, target: switchNode, label: ''),
  );

  if (defaultCase.target.id != switchNode.id) {
    code.writeln("${indent}    default:");
    _generateSwitchCaseBody(defaultCase.target, allNodes, connections, code,
        indent + "        ", processedNodes);
    code.writeln("${indent}        break;");
  }

  code.writeln("${indent}}");

  // Marcar switch como procesado
  processedNodes[switchNode.id] = true;

  // Procesar nodos después del switch
  CodeGenerator._processNextNodes(
      switchNode, allNodes, connections, code, indent, processedNodes);
}

/// Genera el cuerpo de un case en un switch
void _generateSwitchCaseBody(
  DiagramNode caseNode,
  List<DiagramNode> allNodes,
  List<Connection> connections,
  StringBuffer code,
  String indent,
  Map<String, bool> processedNodes,
) {
  processedNodes[caseNode.id] = true;

  // Buscar nodos conectados al case (cuerpo del case)
  final caseConnections =
      connections.where((conn) => conn.source == caseNode).toList();

  for (final connection in caseConnections) {
    final targetNode = connection.target;

    // No procesar otros cases ni el nodo switch
    if (!_isSwitchCase(targetNode) && !_isSwitchStatement(targetNode)) {
      CodeGenerator._generateCNodeCode(
          targetNode, allNodes, connections, code, indent, processedNodes);
    }
  }
}

/// Extrae la variable del switch desde el texto
String _extractSwitchVariable(String text) {
  // Buscar patrón switch(variable)
  final match =
      RegExp(r'switch\s*\(\s*(\w+)\s*\)').firstMatch(text.toLowerCase());
  if (match != null) {
    return match.group(1) ?? 'x';
  }
  return 'x';
}

/// Extrae el valor del case desde el texto
String _extractCaseValue(String text) {
  // Buscar patrón case valor:
  final match = RegExp(r'case\s+(.+?)\s*:').firstMatch(text.toLowerCase());
  if (match != null) {
    return match.group(1)?.trim() ?? '0';
  }
  return '0';
}
