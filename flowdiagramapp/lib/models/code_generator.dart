import 'diagram_node.dart';

part 'code_generator/switch_generation.dart';
part 'code_generator/loop_generation.dart';
part 'code_generator/subprocess_generation.dart';
part 'code_generator/statement_formatting.dart';

enum ProgrammingLanguage { c, python, javascript, java, pseudocode }

class CodeGenerator {
  // Convierte el diagrama en código fuente del lenguaje especificado
  static String generateCode(
    List<DiagramNode> nodes,
    List<Connection> connections,
    ProgrammingLanguage language,
  ) {
    // Verificar que exista un nodo terminal de inicio
    final startNodes = nodes
        .where((node) =>
            node.type == NodeType.terminal &&
            (node.text.toLowerCase().contains('inicio') ||
                node.text.toLowerCase().contains('start') ||
                node.text.isEmpty))
        .toList();
    if (startNodes.isEmpty) {
      return "// Error: El diagrama debe tener un nodo terminal de inicio";
    }
    final DiagramNode startNode = startNodes.first;

    // Por ahora, solo generamos código C
    if (language == ProgrammingLanguage.c) {
      return _generateCCode(startNode, nodes, connections);
    } else {
      return "// La generación de código para este lenguaje estará disponible próximamente";
    }
  }

  // Genera código C
  static String _generateCCode(
    DiagramNode startNode,
    List<DiagramNode> nodes,
    List<Connection> connections,
  ) {
    StringBuffer code = StringBuffer();

    code.writeln(
      "// Código C generado automáticamente a partir del diagrama de flujo",
    );
    code.writeln("// Generado el ${DateTime.now().toString()}");
    code.writeln("");
    code.writeln("#include <stdio.h>");
    code.writeln("#include <stdlib.h>");
    code.writeln("#include <stdbool.h>");
    code.writeln("");

    // Detectar y generar subprocesos/funciones definidos en el diagrama
    _generateSubprocessFunctions(nodes, connections, code);

    // Función principal
    code.writeln("int main() {");

    // Variables para seguimiento
    Map<String, bool> processedNodes = {};

    // Marcar los nodos de subprocesos como procesados para no procesarlos en main
    _markSubprocessNodesAsProcessed(nodes, processedNodes);

    // Comenzar la generación recursiva desde el nodo de inicio
    _generateCNodeCode(
      startNode,
      nodes,
      connections,
      code,
      "    ",
      processedNodes,
    );

    // Terminar la función principal
    code.writeln("");
    code.writeln("    return 0;");
    code.writeln("}");

    return code.toString();
  }

  // Genera código recursivamente para un nodo en C
  static void _generateCNodeCode(
    DiagramNode node,
    List<DiagramNode> allNodes,
    List<Connection> connections,
    StringBuffer code,
    String indent,
    Map<String, bool> processedNodes,
  ) {
    // Evitar ciclos infinitos
    if (processedNodes[node.id] == true) {
      return;
    }
    processedNodes[node.id] = true;

    // ============ DETECCIÓN DE ESTRUCTURAS SWITCH ============
    if (node.type == NodeType.process && _isSwitchStatement(node)) {
      _generateSwitchCode(
          node, allNodes, connections, code, indent, processedNodes);
      return;
    }

    // ============ DETECCIÓN DE BUCLES CON METADATA ============
    if (node.type == NodeType.decision && _isLoopNode(node)) {
      final loopType = _detectLoopType(node);

      if (loopType == 'for') {
        _generateForLoopCode(
            node, allNodes, connections, code, indent, processedNodes);
      } else if (loopType == 'while') {
        _generateWhileLoopCode(
            node, allNodes, connections, code, indent, processedNodes);
      } else if (loopType == 'do-while') {
        _generateDoWhileLoopCode(
            node, allNodes, connections, code, indent, processedNodes);
      }
      return;
    }

    switch (node.type) {
      case NodeType.terminal:
        // Determinar si es inicio o fin según el texto
        final isStart = node.text.toLowerCase().contains('inicio') ||
            node.text.toLowerCase().contains('start') ||
            node.text.isEmpty;
        final isEnd = node.text.toLowerCase().contains('fin') ||
            node.text.toLowerCase().contains('end') ||
            node.text.toLowerCase().contains('terminar');

        if (isStart) {
          // El nodo terminal de inicio no genera código específico
          _processNextNodes(
            node,
            allNodes,
            connections,
            code,
            indent,
            processedNodes,
          );
        } else if (isEnd) {
          code.writeln("${indent}// Fin del programa");
        }
        break;

      case NodeType.predefinedProcess:
        // Los subprocesos se traducen en llamadas a función
        code.writeln("${indent}// Llamada a subproceso/función");
        code.writeln("${indent}${_formatSubprocessCall(node.text)};");
        _processNextNodes(
          node,
          allNodes,
          connections,
          code,
          indent,
          processedNodes,
        );
        break;

      case NodeType.process:
        // Detectar si este nodo proceso es el inicio de un bucle do-while
        if (_isDoWhileBodyNode(node)) {
          _generateDoWhileFromBodyNode(
              node, allNodes, connections, code, indent, processedNodes);
          break;
        }

        code.writeln("${indent}// Proceso: ${node.text}");
        code.writeln("${indent}${_formatCProcessStatement(node.text)};");
        _processNextNodes(
          node,
          allNodes,
          connections,
          code,
          indent,
          processedNodes,
        );
        break;

      case NodeType.decision:
        // Detectar si este nodo decisión es la condición de un do-while
        // (la generación se maneja desde el nodo body)
        if (_isDoWhileConditionNode(node)) {
          // La condición ya fue procesada desde el nodo body
          // Solo procesar la salida falsa del bucle
          _processDoWhileExit(
              node, allNodes, connections, code, indent, processedNodes);
          break;
        }

        code.writeln("${indent}// Decisión: ${node.text}");

        // FASE 3: Detectar si es un switch statement
        if (_isSwitchStatement(node)) {
          _generateSwitchCode(
            node,
            allNodes,
            connections,
            code,
            indent,
            processedNodes,
          );
          break; // Salir del switch, ya procesamos el nodo
        }

        // Verificar si este nodo de decisión es parte de un bucle while
        // (tiene una conexión de retorno desde uno de sus descendientes)
        final outConnections =
            connections.where((conn) => conn.source == node).toList();

        bool isWhileLoop = false;
        Connection? trueConn;
        Connection? falseConn;

        // Identificar las conexiones verdadera y falsa
        for (var conn in outConnections) {
          final label = conn.label.toLowerCase();
          if (label.contains('true') ||
              label.contains('verdadero') ||
              label.contains('sí') ||
              label.contains('yes')) {
            trueConn = conn;
          } else if (label.contains('false') ||
              label.contains('falso') ||
              label.contains('no')) {
            falseConn = conn;
          }
        }

        // Si no se identificaron por etiqueta, usar orden
        trueConn ??= outConnections.isNotEmpty ? outConnections.first : null;
        falseConn ??= outConnections.length > 1 ? outConnections[1] : null;

        // Verificar si la rama verdadera tiene un camino de retorno (es un while)
        if (trueConn != null) {
          isWhileLoop = _hasReturnPath(trueConn.target, node, connections, {});
        }

        if (isWhileLoop && trueConn != null) {
          // Generar un bucle while
          code.writeln("${indent}while (${_formatCCondition(node.text)}) {");

          // Marcar el nodo de decisión como procesado para evitar que se procese
          // de nuevo cuando el cuerpo del bucle llegue al loop back
          processedNodes[node.id] = true;

          // Procesar el cuerpo del bucle (rama verdadera) con detección de loop back
          _generateWhileLoopBody(
            trueConn.target,
            node, // El nodo de decisión del while (para detectar loop back)
            allNodes,
            connections,
            code,
            indent + "    ",
            Map<String, bool>.from(processedNodes),
          );

          code.writeln("${indent}}");

          // Procesar lo que viene después del bucle (rama falsa)
          if (falseConn != null) {
            _generateCNodeCode(
              falseConn.target,
              allNodes,
              connections,
              code,
              indent,
              processedNodes,
            );
          }
        } else {
          // Generar un if-else normal
          code.writeln("${indent}if (${_formatCCondition(node.text)}) {");

          // Procesar rama 'true' con indentación adicional
          if (outConnections.isNotEmpty) {
            final trueConnection = outConnections.firstWhere(
              (conn) =>
                  conn.label.toLowerCase().contains('true') ||
                  conn.label.toLowerCase().contains('sí') ||
                  conn.label.toLowerCase().contains('yes'),
              orElse: () => outConnections.first,
            );
            _generateCNodeCode(
              trueConnection.target,
              allNodes,
              connections,
              code,
              indent + "    ",
              Map.from(processedNodes),
            );
          }

          // Procesar rama 'false'
          if (outConnections.length > 1) {
            final falseConnection = outConnections.firstWhere(
              (conn) =>
                  conn.label.toLowerCase().contains('false') ||
                  conn.label.toLowerCase().contains('no'),
              orElse: () => outConnections[1],
            );
            code.writeln("${indent}} else {");
            _generateCNodeCode(
              falseConnection.target,
              allNodes,
              connections,
              code,
              indent + "    ",
              Map.from(processedNodes),
            );
          }

          code.writeln("${indent}}");
        }
        break;

      case NodeType.data:
        // ── BUG FIX: Detectar si este nodo data es el inicio de un do-while ──
        // El bodyNode del do-while puede ser NodeType.data (paralelogramo),
        // no solo NodeType.process. Sin este check, el do-while nunca se detecta.
        if (_isDoWhileBodyNode(node)) {
          _generateDoWhileFromBodyNode(
              node, allNodes, connections, code, indent, processedNodes);
          break;
        }
        // ─────────────────────────────────────────────────────────────────────

        // Detectar si es entrada o salida basándose en el texto
        final dataText = node.text.toLowerCase();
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
          code.writeln("${indent}// Entrada: ${node.text}");
          code.writeln(
              "${indent}${_formatCInputStatement(node.text, node.metadata['inputType'] as String?)};");
        } else if (isOutput) {
          code.writeln("${indent}// Salida: ${node.text}");
          code.writeln("${indent}${_formatCOutputStatement(node.text)};");
        } else {
          // Por defecto, considerar como salida
          code.writeln("${indent}// Dato: ${node.text}");
          code.writeln("${indent}${_formatCOutputStatement(node.text)};");
        }

        _processNextNodes(
          node,
          allNodes,
          connections,
          code,
          indent,
          processedNodes,
        );
        break;

      case NodeType.preparation:
        // Analizar si es una inicialización simple o una estructura de bucle completa
        final loopText = node.text.toLowerCase();

        // Si el texto parece una inicialización simple (variable = valor)
        if (!loopText.contains('while') &&
            !loopText.contains('for') &&
            !loopText.contains('do') &&
            !loopText.contains('mientras') &&
            !loopText.contains('para') &&
            !loopText.contains('hacer') &&
            loopText.contains('=')) {
          // Es una inicialización, generar el código y continuar
          code.writeln("${indent}// Inicialización");
          code.writeln("${indent}${_formatCProcessStatement(node.text)};");

          // Buscar el siguiente nodo (debería ser la decisión del bucle)
          _processNextNodes(
            node,
            allNodes,
            connections,
            code,
            indent,
            processedNodes,
          );
        } else {
          // Es una estructura de bucle completa (legado)
          code.writeln("${indent}// Bucle: ${node.text}");
          _generateCLoopCode(
            node,
            allNodes,
            connections,
            code,
            indent,
            processedNodes,
          );
        }
        break;

      // ISO 5807 symbols without code generation
      // These symbols are for documentation and structural purposes only
      default:
        // Comment the symbol in generated code for documentation
        if (node.type.hasCodeGeneration == false) {
          code.writeln(
              "${indent}// [ISO 5807] ${node.type.isoName}: ${node.text}");
        }
        _processNextNodes(
          node,
          allNodes,
          connections,
          code,
          indent,
          processedNodes,
        );
        break;
    }
  }

  // Procesa los nodos siguientes conectados al nodo actual
  static void _processNextNodes(
    DiagramNode node,
    List<DiagramNode> allNodes,
    List<Connection> connections,
    StringBuffer code,
    String indent,
    Map<String, bool> processedNodes,
  ) {
    // Encuentra el siguiente nodo para procesos lineales (no decisiones ni bucles)
    if (node.type != NodeType.decision && node.type != NodeType.preparation) {
      final outConnections =
          connections.where((conn) => conn.source == node).toList();
      for (final connection in outConnections) {
        _generateCNodeCode(
          connection.target,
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
