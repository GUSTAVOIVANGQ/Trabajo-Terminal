part of '../template_definitions.dart';

// UNIDAD I - Nivel 2: Decisiones - Selección (plantillas 05 a 08).

// ============================================================
// UNIDAD I - NIVEL 2: DECISIONES - SELECCIÓN
// ============================================================

/// P5: Par o Impar
Future<SavedDiagram> createParImparTemplate() async {
  final now = DateTime.now();
  final baseId = now.millisecondsSinceEpoch;

  final commentNode = DiagramNode(
    id: "comment_${baseId}_0",
    type: NodeType.comment,
    position: const Offset(500, 50),
    text:
        "/* Determina si un número es par o impar.\nConcepto: if-else, operador módulo (%) */",
  );

  final startNode = DiagramNode(
    id: "start_${baseId}_1",
    type: NodeType.terminal,
    position: const Offset(250, 50),
    text: "Inicio",
  );

  // Declaración de variable
  final declareVarNode = DiagramNode(
    id: "process_${baseId}_2",
    type: NodeType.process,
    position: const Offset(250, 150),
    text: "int numero",
    metadata: {
      'processType': 'declaration',
      'varType': 'int',
      'varName': 'numero'
    },
  );

  final inputNode = DiagramNode(
    id: "input_${baseId}_3",
    type: NodeType.data,
    position: const Offset(250, 250),
    text: "Leer numero",
    metadata: {'isOutput': false, 'inputType': 'int', 'varName': 'numero'},
  );

  final decisionNode = DiagramNode(
    id: "decision_${baseId}_4",
    type: NodeType.decision,
    position: const Offset(250, 370),
    text: "numero % 2 == 0",
  );

  final outputParNode = DiagramNode(
    id: "output_${baseId}_5",
    type: NodeType.data,
    position: const Offset(420, 500),
    text: "Escribir \"El número es par\"",
    metadata: {'isOutput': true, 'outputType': 'string'},
  );

  final outputImparNode = DiagramNode(
    id: "output_${baseId}_6",
    type: NodeType.data,
    position: const Offset(80, 500),
    text: "Escribir \"El número es impar\"",
    metadata: {'isOutput': true, 'outputType': 'string'},
  );

  final endNode = DiagramNode(
    id: "end_${baseId}_7",
    type: NodeType.terminal,
    position: const Offset(250, 630),
    text: "Fin",
  );

  final nodes = [
    commentNode,
    startNode,
    declareVarNode,
    inputNode,
    decisionNode,
    outputParNode,
    outputImparNode,
    endNode
  ];

  final connections = [
    Connection(source: startNode, target: declareVarNode, label: ""),
    Connection(source: declareVarNode, target: inputNode, label: ""),
    Connection(source: inputNode, target: decisionNode, label: ""),
    Connection(source: decisionNode, target: outputParNode, label: "Sí"),
    Connection(source: decisionNode, target: outputImparNode, label: "No"),
    Connection(source: outputParNode, target: endNode, label: ""),
    Connection(source: outputImparNode, target: endNode, label: ""),
  ];

  return SavedDiagram(
    name: "05. Par o Impar",
    description:
        "UNIDAD I - Nivel Decisiones: Condicional simple if-else con operador módulo",
    createdAt: now,
    updatedAt: now,
    nodes: nodes,
    connections: connections,
    isTemplate: true,
  );
}

/// P6: Mayor de Tres Números
Future<SavedDiagram> createMayorDeTresTemplate() async {
  final now = DateTime.now();
  final baseId = now.millisecondsSinceEpoch;

  final commentNode = DiagramNode(
    id: "comment_${baseId}_0",
    type: NodeType.comment,
    position: const Offset(550, 50),
    text:
        "/* Encuentra el mayor de tres números.\nConcepto: if-else anidados */",
  );

  final startNode = DiagramNode(
    id: "start_${baseId}_1",
    type: NodeType.terminal,
    position: const Offset(300, 50),
    text: "Inicio",
  );

  // Declaración de variables
  final declareVarsNode = DiagramNode(
    id: "process_${baseId}_2",
    type: NodeType.process,
    position: const Offset(300, 140),
    text: "int a, b, c",
    metadata: {
      'processType': 'declaration',
      'varType': 'int',
      'varNames': ['a', 'b', 'c']
    },
  );

  final inputANode = DiagramNode(
    id: "input_${baseId}_3",
    type: NodeType.data,
    position: const Offset(300, 230),
    text: "Leer a, b, c",
    metadata: {'isOutput': false, 'inputType': 'int'},
  );

  final decision1Node = DiagramNode(
    id: "decision_${baseId}_4",
    type: NodeType.decision,
    position: const Offset(300, 340),
    text: "a > b",
  );

  final decision2Node = DiagramNode(
    id: "decision_${baseId}_5",
    type: NodeType.decision,
    position: const Offset(480, 460),
    text: "a > c",
  );

  final decision3Node = DiagramNode(
    id: "decision_${baseId}_6",
    type: NodeType.decision,
    position: const Offset(120, 460),
    text: "b > c",
  );

  final outputANode = DiagramNode(
    id: "output_${baseId}_7",
    type: NodeType.data,
    position: const Offset(580, 580),
    text: "Escribir \"Mayor: \", a",
    metadata: {'isOutput': true},
  );

  final outputCNode1 = DiagramNode(
    id: "output_${baseId}_8",
    type: NodeType.data,
    position: const Offset(380, 580),
    text: "Escribir \"Mayor: \", c",
    metadata: {'isOutput': true},
  );

  final outputBNode = DiagramNode(
    id: "output_${baseId}_9",
    type: NodeType.data,
    position: const Offset(20, 580),
    text: "Escribir \"Mayor: \", b",
    metadata: {'isOutput': true},
  );

  final outputCNode2 = DiagramNode(
    id: "output_${baseId}_10",
    type: NodeType.data,
    position: const Offset(220, 580),
    text: "Escribir \"Mayor: \", c",
    metadata: {'isOutput': true},
  );

  final endNode = DiagramNode(
    id: "end_${baseId}_11",
    type: NodeType.terminal,
    position: const Offset(300, 700),
    text: "Fin",
  );

  final nodes = [
    commentNode,
    startNode,
    declareVarsNode,
    inputANode,
    decision1Node,
    decision2Node,
    decision3Node,
    outputANode,
    outputCNode1,
    outputBNode,
    outputCNode2,
    endNode
  ];

  final connections = [
    Connection(source: startNode, target: declareVarsNode, label: ""),
    Connection(source: declareVarsNode, target: inputANode, label: ""),
    Connection(source: inputANode, target: decision1Node, label: ""),
    Connection(source: decision1Node, target: decision2Node, label: "Sí"),
    Connection(source: decision1Node, target: decision3Node, label: "No"),
    Connection(source: decision2Node, target: outputANode, label: "Sí"),
    Connection(source: decision2Node, target: outputCNode1, label: "No"),
    Connection(source: decision3Node, target: outputBNode, label: "Sí"),
    Connection(source: decision3Node, target: outputCNode2, label: "No"),
    Connection(source: outputANode, target: endNode, label: ""),
    Connection(source: outputCNode1, target: endNode, label: ""),
    Connection(source: outputBNode, target: endNode, label: ""),
    Connection(source: outputCNode2, target: endNode, label: ""),
  ];

  return SavedDiagram(
    name: "06. Mayor de Tres Números",
    description:
        "UNIDAD I - Nivel Decisiones: Uso de if-else anidados para encontrar el mayor",
    createdAt: now,
    updatedAt: now,
    nodes: nodes,
    connections: connections,
    isTemplate: true,
  );
}

/// P7: Calculadora con Menú (simula switch-case)
Future<SavedDiagram> createCalculadoraMenuTemplate() async {
  final now = DateTime.now();
  final baseId = now.millisecondsSinceEpoch;

  final commentNode = DiagramNode(
    id: "comment_${baseId}_0",
    type: NodeType.comment,
    position: const Offset(550, 50),
    text:
        "/* Calculadora con menú de opciones.\nConcepto: switch-case (if-else múltiple) */",
  );

  final startNode = DiagramNode(
    id: "start_${baseId}_1",
    type: NodeType.terminal,
    position: const Offset(300, 50),
    text: "Inicio",
  );

  // Declaración de variables
  final declareVarsNode = DiagramNode(
    id: "process_${baseId}_2",
    type: NodeType.process,
    position: const Offset(300, 140),
    text: "float a, b, resultado",
    metadata: {
      'processType': 'declaration',
      'varType': 'float',
      'varNames': ['a', 'b', 'resultado']
    },
  );

  final declareOpcionNode = DiagramNode(
    id: "process_${baseId}_3",
    type: NodeType.process,
    position: const Offset(300, 230),
    text: "int opcion",
    metadata: {
      'processType': 'declaration',
      'varType': 'int',
      'varName': 'opcion'
    },
  );

  final inputNumsNode = DiagramNode(
    id: "input_${baseId}_4",
    type: NodeType.data,
    position: const Offset(300, 320),
    text: "Leer a, b",
    metadata: {'isOutput': false, 'inputType': 'float'},
  );

  final outputMenuNode = DiagramNode(
    id: "output_${baseId}_5",
    type: NodeType.data,
    position: const Offset(300, 410),
    text: "Escribir \"1-Suma, 2-Resta, 3-Mult, 4-Div\"",
    metadata: {'isOutput': true, 'outputType': 'string'},
  );

  final inputOpcionNode = DiagramNode(
    id: "input_${baseId}_6",
    type: NodeType.data,
    position: const Offset(300, 500),
    text: "Leer opcion",
    metadata: {'isOutput': false, 'inputType': 'int', 'varName': 'opcion'},
  );

  final decision1Node = DiagramNode(
    id: "decision_${baseId}_7",
    type: NodeType.decision,
    position: const Offset(300, 610),
    text: "opcion == 1",
    metadata: {'switchVar': 'opcion', 'caseValue': '1'},
  );

  final processSumaNode = DiagramNode(
    id: "process_${baseId}_8",
    type: NodeType.process,
    position: const Offset(520, 610),
    text: "resultado = a + b",
  );

  final decision2Node = DiagramNode(
    id: "decision_${baseId}_9",
    type: NodeType.decision,
    position: const Offset(300, 730),
    text: "opcion == 2",
    metadata: {'switchVar': 'opcion', 'caseValue': '2'},
  );

  final processRestaNode = DiagramNode(
    id: "process_${baseId}_10",
    type: NodeType.process,
    position: const Offset(520, 730),
    text: "resultado = a - b",
  );

  final decision3Node = DiagramNode(
    id: "decision_${baseId}_11",
    type: NodeType.decision,
    position: const Offset(300, 850),
    text: "opcion == 3",
    metadata: {'switchVar': 'opcion', 'caseValue': '3'},
  );

  final processMultNode = DiagramNode(
    id: "process_${baseId}_12",
    type: NodeType.process,
    position: const Offset(520, 850),
    text: "resultado = a * b",
  );

  final decision4Node = DiagramNode(
    id: "decision_${baseId}_13",
    type: NodeType.decision,
    position: const Offset(300, 970),
    text: "opcion == 4",
    metadata: {'switchVar': 'opcion', 'caseValue': '4'},
  );

  final processDivNode = DiagramNode(
    id: "process_${baseId}_14",
    type: NodeType.process,
    position: const Offset(520, 970),
    text: "resultado = a / b",
  );

  final outputErrorNode = DiagramNode(
    id: "output_${baseId}_15",
    type: NodeType.data,
    position: const Offset(300, 1090),
    text: "Escribir \"Opción inválida\"",
    metadata: {'isOutput': true, 'outputType': 'string'},
  );

  final outputResultNode = DiagramNode(
    id: "output_${baseId}_16",
    type: NodeType.data,
    position: const Offset(520, 1090),
    text: "Escribir resultado",
    metadata: {'isOutput': true},
  );

  final endNode = DiagramNode(
    id: "end_${baseId}_17",
    type: NodeType.terminal,
    position: const Offset(400, 1200),
    text: "Fin",
  );

  final nodes = [
    commentNode,
    startNode,
    declareVarsNode,
    declareOpcionNode,
    inputNumsNode,
    outputMenuNode,
    inputOpcionNode,
    decision1Node,
    processSumaNode,
    decision2Node,
    processRestaNode,
    decision3Node,
    processMultNode,
    decision4Node,
    processDivNode,
    outputErrorNode,
    outputResultNode,
    endNode
  ];

  final connections = [
    Connection(source: startNode, target: declareVarsNode, label: ""),
    Connection(source: declareVarsNode, target: declareOpcionNode, label: ""),
    Connection(source: declareOpcionNode, target: inputNumsNode, label: ""),
    Connection(source: inputNumsNode, target: outputMenuNode, label: ""),
    Connection(source: outputMenuNode, target: inputOpcionNode, label: ""),
    Connection(source: inputOpcionNode, target: decision1Node, label: ""),
    Connection(source: decision1Node, target: processSumaNode, label: "Sí"),
    Connection(source: decision1Node, target: decision2Node, label: "No"),
    Connection(source: processSumaNode, target: outputResultNode, label: ""),
    Connection(source: decision2Node, target: processRestaNode, label: "Sí"),
    Connection(source: decision2Node, target: decision3Node, label: "No"),
    Connection(source: processRestaNode, target: outputResultNode, label: ""),
    Connection(source: decision3Node, target: processMultNode, label: "Sí"),
    Connection(source: decision3Node, target: decision4Node, label: "No"),
    Connection(source: processMultNode, target: outputResultNode, label: ""),
    Connection(source: decision4Node, target: processDivNode, label: "Sí"),
    Connection(source: decision4Node, target: outputErrorNode, label: "No"),
    Connection(source: processDivNode, target: outputResultNode, label: ""),
    Connection(source: outputErrorNode, target: endNode, label: ""),
    Connection(source: outputResultNode, target: endNode, label: ""),
  ];

  return SavedDiagram(
    name: "07. Calculadora con Menú",
    description:
        "UNIDAD I - Nivel Decisiones: Selección múltiple simulando switch-case",
    createdAt: now,
    updatedAt: now,
    nodes: nodes,
    connections: connections,
    isTemplate: true,
  );
}

/// P8: Clasificación de Triángulos
Future<SavedDiagram> createClasificacionTriangulosTemplate() async {
  final now = DateTime.now();
  final baseId = now.millisecondsSinceEpoch;

  final commentNode = DiagramNode(
    id: "comment_${baseId}_0",
    type: NodeType.comment,
    position: const Offset(500, 50),
    text:
        "/* Clasifica un triángulo según sus lados.\nConcepto: Operadores lógicos (&&, ||) */",
  );

  final startNode = DiagramNode(
    id: "start_${baseId}_1",
    type: NodeType.terminal,
    position: const Offset(280, 50),
    text: "Inicio",
  );

  // Declaración de variables
  final declareVarsNode = DiagramNode(
    id: "process_${baseId}_2",
    type: NodeType.process,
    position: const Offset(280, 140),
    text: "float a, b, c",
    metadata: {
      'processType': 'declaration',
      'varType': 'float',
      'varNames': ['a', 'b', 'c']
    },
  );

  final inputNode = DiagramNode(
    id: "input_${baseId}_3",
    type: NodeType.data,
    position: const Offset(280, 230),
    text: "Leer a, b, c",
    metadata: {'isOutput': false, 'inputType': 'float'},
  );

  final decision1Node = DiagramNode(
    id: "decision_${baseId}_4",
    type: NodeType.decision,
    position: const Offset(280, 350),
    text: "a == b && b == c",
  );

  final outputEquiNode = DiagramNode(
    id: "output_${baseId}_5",
    type: NodeType.data,
    position: const Offset(500, 350),
    text: "Escribir \"Equilátero\"",
    metadata: {'isOutput': true, 'outputType': 'string'},
  );

  final decision2Node = DiagramNode(
    id: "decision_${baseId}_6",
    type: NodeType.decision,
    position: const Offset(280, 490),
    text: "a == b || b == c || a == c",
  );

  final outputIsoNode = DiagramNode(
    id: "output_${baseId}_7",
    type: NodeType.data,
    position: const Offset(500, 490),
    text: "Escribir \"Isósceles\"",
    metadata: {'isOutput': true, 'outputType': 'string'},
  );

  final outputEscNode = DiagramNode(
    id: "output_${baseId}_8",
    type: NodeType.data,
    position: const Offset(280, 610),
    text: "Escribir \"Escaleno\"",
    metadata: {'isOutput': true, 'outputType': 'string'},
  );

  final endNode = DiagramNode(
    id: "end_${baseId}_9",
    type: NodeType.terminal,
    position: const Offset(380, 730),
    text: "Fin",
  );

  final nodes = [
    commentNode,
    startNode,
    declareVarsNode,
    inputNode,
    decision1Node,
    outputEquiNode,
    decision2Node,
    outputIsoNode,
    outputEscNode,
    endNode
  ];

  final connections = [
    Connection(source: startNode, target: declareVarsNode, label: ""),
    Connection(source: declareVarsNode, target: inputNode, label: ""),
    Connection(source: inputNode, target: decision1Node, label: ""),
    Connection(source: decision1Node, target: outputEquiNode, label: "Sí"),
    Connection(source: decision1Node, target: decision2Node, label: "No"),
    Connection(source: outputEquiNode, target: endNode, label: ""),
    Connection(source: decision2Node, target: outputIsoNode, label: "Sí"),
    Connection(source: decision2Node, target: outputEscNode, label: "No"),
    Connection(source: outputIsoNode, target: endNode, label: ""),
    Connection(source: outputEscNode, target: endNode, label: ""),
  ];

  return SavedDiagram(
    name: "08. Clasificación de Triángulos",
    description:
        "UNIDAD I - Nivel Decisiones: Uso de operadores lógicos && y ||",
    createdAt: now,
    updatedAt: now,
    nodes: nodes,
    connections: connections,
    isTemplate: true,
  );
}
