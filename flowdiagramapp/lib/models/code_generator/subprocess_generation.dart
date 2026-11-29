part of '../code_generator.dart';

// Generador heredado: funciones generadas a partir de nodos de subproceso.

/// Detecta subprocesos definidos en el diagrama y genera funciones C para ellos
void _generateSubprocessFunctions(
  List<DiagramNode> nodes,
  List<Connection> connections,
  StringBuffer code,
) {
  // Buscar nodos terminales que sean inicio de subprocesos
  // (tienen formato "Inicio NombreFuncion" o "Inicio NombreFuncion(params)")
  final subprocessStartNodes = nodes.where((node) {
    if (node.type != NodeType.terminal) return false;
    final text = node.text.trim();
    final lowerText = text.toLowerCase();

    // Debe contener "inicio" o "start"
    if (!lowerText.startsWith('inicio ') && !lowerText.startsWith('start '))
      return false;

    // El nombre después de "inicio" debe ser un identificador (nombre de función)
    final words = text.split(RegExp(r'\s+'));
    if (words.length < 2) return false;

    // Verificar que no sea el inicio del programa principal
    final secondWord = words[1];
    if (['de', 'del', 'programa', 'principal', 'main']
        .contains(secondWord.toLowerCase())) return false;

    return true;
  }).toList();

  // Generar cada subproceso como función
  for (final subStartNode in subprocessStartNodes) {
    _generateSingleSubprocessFunction(subStartNode, nodes, connections, code);
  }
}

/// Genera una función C para un subproceso específico
void _generateSingleSubprocessFunction(
  DiagramNode subStartNode,
  List<DiagramNode> allNodes,
  List<Connection> connections,
  StringBuffer code,
) {
  // Extraer nombre de función y parámetros del texto
  final functionInfo = _extractFunctionInfo(subStartNode.text);
  final functionName = functionInfo['name'] ?? 'funcion';
  final parameters = functionInfo['params'] ?? '';

  // Determinar tipo de retorno (por defecto int)
  String returnType = 'int';

  // Buscar si hay un nodo con "return" para determinar el tipo
  final subprocessNodes = _getSubprocessNodes(subStartNode, connections);
  for (final node in subprocessNodes) {
    if (node.text.toLowerCase().contains('return')) {
      // Si retorna algo con punto decimal, usar float
      if (node.text.contains('.')) {
        returnType = 'float';
      }
      break;
    }
  }

  // Escribir firma de función
  code.writeln("// Subproceso: $functionName");
  code.writeln("$returnType $functionName($parameters) {");

  // Generar código del cuerpo del subproceso
  Map<String, bool> processedNodes = {};
  processedNodes[subStartNode.id] = true;

  // Procesar nodos del subproceso
  final outConnections =
      connections.where((conn) => conn.source == subStartNode).toList();
  for (final conn in outConnections) {
    _generateSubprocessNodeCode(
      conn.target,
      allNodes,
      connections,
      code,
      "    ",
      processedNodes,
    );
  }

  code.writeln("}");
  code.writeln("");
}

/// Extrae el nombre de la función y parámetros del texto del nodo
Map<String, String> _extractFunctionInfo(String text) {
  // Patrones: "Inicio Suma(x, y)" o "Inicio Suma" o "Start Sum(a, b)"
  final result = <String, String>{};

  // Remover "Inicio " o "Start "
  String cleaned = text.trim();
  if (cleaned.toLowerCase().startsWith('inicio ')) {
    cleaned = cleaned.substring(7).trim();
  } else if (cleaned.toLowerCase().startsWith('start ')) {
    cleaned = cleaned.substring(6).trim();
  }

  // Verificar si tiene parámetros entre paréntesis
  if (cleaned.contains('(') && cleaned.contains(')')) {
    final parenStart = cleaned.indexOf('(');
    final parenEnd = cleaned.lastIndexOf(')');
    result['name'] = cleaned.substring(0, parenStart).trim();
    result['params'] = cleaned.substring(parenStart + 1, parenEnd).trim();

    // Agregar tipos a los parámetros si no los tienen
    if (result['params']!.isNotEmpty &&
        !result['params']!.contains('int') &&
        !result['params']!.contains('float')) {
      final params =
          result['params']!.split(',').map((p) => 'int ${p.trim()}').join(', ');
      result['params'] = params;
    }
  } else {
    result['name'] = cleaned;
    result['params'] = '';
  }

  return result;
}

/// Obtiene todos los nodos que pertenecen a un subproceso
List<DiagramNode> _getSubprocessNodes(
  DiagramNode subStartNode,
  List<Connection> connections,
) {
  final result = <DiagramNode>[];
  final visited = <String>{};

  void traverse(DiagramNode node) {
    if (visited.contains(node.id)) return;
    visited.add(node.id);
    result.add(node);

    final outConnections =
        connections.where((conn) => conn.source == node).toList();
    for (final conn in outConnections) {
      traverse(conn.target);
    }
  }

  traverse(subStartNode);
  return result;
}

/// Marca todos los nodos de subprocesos como procesados
void _markSubprocessNodesAsProcessed(
  List<DiagramNode> nodes,
  Map<String, bool> processedNodes,
) {
  // Encontrar nodos de inicio de subprocesos
  for (final node in nodes) {
    if (node.type == NodeType.terminal) {
      final text = node.text.trim().toLowerCase();
      if ((text.startsWith('inicio ') || text.startsWith('start ')) &&
          !text.contains('programa') &&
          !text.contains('principal') &&
          !text.contains('main')) {
        // Verificar que tiene un nombre de función después
        final words = node.text.split(RegExp(r'\s+'));
        if (words.length >= 2) {
          processedNodes[node.id] = true;
        }
      }
    }
  }
}

/// Genera código para nodos dentro de un subproceso
void _generateSubprocessNodeCode(
  DiagramNode node,
  List<DiagramNode> allNodes,
  List<Connection> connections,
  StringBuffer code,
  String indent,
  Map<String, bool> processedNodes,
) {
  if (processedNodes[node.id] == true) return;
  processedNodes[node.id] = true;

  switch (node.type) {
    case NodeType.terminal:
      // Si es fin del subproceso, no generar código especial
      final lowerText = node.text.toLowerCase();
      if (lowerText.contains('fin') || lowerText.contains('end')) {
        // No generar nada, el return ya se manejó
      }
      break;

    case NodeType.process:
      code.writeln("${indent}${_formatCProcessStatement(node.text)};");
      _processSubprocessNextNodes(
          node, allNodes, connections, code, indent, processedNodes);
      break;

    case NodeType.data:
      final dataText = node.text.toLowerCase();
      // Verificar si es un return
      if (dataText.contains('return')) {
        final returnValue = _extractReturnValue(node.text);
        code.writeln("${indent}return $returnValue;");
      } else if (dataText.contains('leer') || dataText.contains('input')) {
        code.writeln(
            "${indent}${_formatCInputStatement(node.text, node.metadata['inputType'] as String?)};");
        _processSubprocessNextNodes(
            node, allNodes, connections, code, indent, processedNodes);
      } else {
        code.writeln("${indent}${_formatCOutputStatement(node.text)};");
        _processSubprocessNextNodes(
            node, allNodes, connections, code, indent, processedNodes);
      }
      break;

    default:
      _processSubprocessNextNodes(
          node, allNodes, connections, code, indent, processedNodes);
      break;
  }
}

/// Procesa los siguientes nodos en un subproceso
void _processSubprocessNextNodes(
  DiagramNode node,
  List<DiagramNode> allNodes,
  List<Connection> connections,
  StringBuffer code,
  String indent,
  Map<String, bool> processedNodes,
) {
  final outConnections =
      connections.where((conn) => conn.source == node).toList();
  for (final conn in outConnections) {
    _generateSubprocessNodeCode(
        conn.target, allNodes, connections, code, indent, processedNodes);
  }
}

/// Extrae el valor de retorno de un texto como "return retorno"
String _extractReturnValue(String text) {
  final lowerText = text.toLowerCase().trim();
  if (lowerText.startsWith('return ')) {
    return text.substring(7).trim();
  }
  // Buscar patrón "return X"
  final match =
      RegExp(r'return\s+(\S+)', caseSensitive: false).firstMatch(text);
  if (match != null) {
    return match.group(1) ?? '0';
  }
  return '0';
}

// Formatea una llamada a subproceso/función
String _formatSubprocessCall(String text) {
  // Si ya tiene el formato correcto de llamada a función, devolverlo tal cual
  if (text.contains('(') && text.contains(')')) {
    // Remover "resultado = " si existe para evitar duplicación
    if (text.startsWith('resultado = ')) {
      return text;
    }
    return text;
  }

  // Si no tiene formato de función, agregarlo
  return "$text()";
}
