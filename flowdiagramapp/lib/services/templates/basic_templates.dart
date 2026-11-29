part of '../template_definitions.dart';

// UNIDAD I - Nivel 1: Básico - Secuencia (plantillas 01 a 04).

// ============================================================
// UNIDAD I - NIVEL 1: BÁSICO - SECUENCIA
// ============================================================

/// P1: Hola Mundo - Primer programa básico
Future<SavedDiagram> createHolaMundoTemplate() async {
  final now = DateTime.now();
  final baseId = now.millisecondsSinceEpoch;

  final commentNode = DiagramNode(
    id: "comment_${baseId}_0",
    type: NodeType.comment,
    position: const Offset(420, 50),
    text:
        "/* Programa básico que muestra un mensaje en pantalla.\nConcepto: printf() - salida estándar */",
  );

  final startNode = DiagramNode(
    id: "start_${baseId}_1",
    type: NodeType.terminal,
    position: const Offset(250, 50),
    text: "Inicio",
  );

  final outputNode = DiagramNode(
    id: "output_${baseId}_2",
    type: NodeType.data,
    position: const Offset(250, 150),
    text: "Escribir \"Hola Mundo\"",
    metadata: {'isOutput': true, 'outputType': 'string'},
  );

  final endNode = DiagramNode(
    id: "end_${baseId}_3",
    type: NodeType.terminal,
    position: const Offset(250, 250),
    text: "Fin",
  );

  final nodes = [commentNode, startNode, outputNode, endNode];

  final connections = [
    Connection(source: startNode, target: outputNode, label: ""),
    Connection(source: outputNode, target: endNode, label: ""),
  ];

  return SavedDiagram(
    name: "01. Hola Mundo",
    description:
        "UNIDAD I - Nivel Básico: Primer programa que muestra un mensaje en pantalla usando printf()",
    createdAt: now,
    updatedAt: now,
    nodes: nodes,
    connections: connections,
    isTemplate: true,
  );
}

/// P2: Declaración y Tipos de Datos
Future<SavedDiagram> createTiposDatosTemplate() async {
  final now = DateTime.now();
  final baseId = now.millisecondsSinceEpoch;

  final commentNode = DiagramNode(
    id: "comment_${baseId}_0",
    type: NodeType.comment,
    position: const Offset(420, 50),
    text:
        "/* Declara variables de tipo int, float y char.\nConcepto: Tipos de datos primitivos en C */",
  );

  final startNode = DiagramNode(
    id: "start_${baseId}_1",
    type: NodeType.terminal,
    position: const Offset(250, 50),
    text: "Inicio",
  );

  final declareIntNode = DiagramNode(
    id: "process_${baseId}_2",
    type: NodeType.process,
    position: const Offset(250, 150),
    text: "int x = 10",
    metadata: {
      'processType': 'initialization',
      'varType': 'int',
      'varName': 'x',
      'value': '10'
    },
  );

  final declareFloatNode = DiagramNode(
    id: "process_${baseId}_3",
    type: NodeType.process,
    position: const Offset(250, 250),
    text: "float y = 3.14",
    metadata: {
      'processType': 'initialization',
      'varType': 'float',
      'varName': 'y',
      'value': '3.14'
    },
  );

  final declareCharNode = DiagramNode(
    id: "process_${baseId}_4",
    type: NodeType.process,
    position: const Offset(250, 350),
    text: "char z = 'A'",
    metadata: {
      'processType': 'initialization',
      'varType': 'char',
      'varName': 'z',
      'value': "'A'"
    },
  );

  final outputNode = DiagramNode(
    id: "output_${baseId}_5",
    type: NodeType.data,
    position: const Offset(250, 450),
    text: "Escribir x, y, z",
    metadata: {'isOutput': true, 'outputType': 'variables'},
  );

  final endNode = DiagramNode(
    id: "end_${baseId}_6",
    type: NodeType.terminal,
    position: const Offset(250, 550),
    text: "Fin",
  );

  final nodes = [
    commentNode,
    startNode,
    declareIntNode,
    declareFloatNode,
    declareCharNode,
    outputNode,
    endNode
  ];

  final connections = [
    Connection(source: startNode, target: declareIntNode, label: ""),
    Connection(source: declareIntNode, target: declareFloatNode, label: ""),
    Connection(source: declareFloatNode, target: declareCharNode, label: ""),
    Connection(source: declareCharNode, target: outputNode, label: ""),
    Connection(source: outputNode, target: endNode, label: ""),
  ];

  return SavedDiagram(
    name: "02. Declaración y Tipos de Datos",
    description:
        "UNIDAD I - Nivel Básico: Declaración de variables int, float y char con inicialización",
    createdAt: now,
    updatedAt: now,
    nodes: nodes,
    connections: connections,
    isTemplate: true,
  );
}

/// P3: Calculadora Básica - Operaciones aritméticas
Future<SavedDiagram> createCalculadoraBasicaTemplate() async {
  final now = DateTime.now();
  final baseId = now.millisecondsSinceEpoch;

  final commentNode = DiagramNode(
    id: "comment_${baseId}_0",
    type: NodeType.comment,
    position: const Offset(420, 50),
    text:
        "/* Realiza las 5 operaciones aritméticas básicas.\nConcepto: Operadores +, -, *, /, % */",
  );

  final startNode = DiagramNode(
    id: "start_${baseId}_1",
    type: NodeType.terminal,
    position: const Offset(250, 50),
    text: "Inicio",
  );

  // Declaración de variables de entrada (agrupadas)
  final declareInputVarsNode = DiagramNode(
    id: "process_${baseId}_2",
    type: NodeType.process,
    position: const Offset(250, 150),
    text: "int a, b",
    metadata: {
      'processType': 'declaration',
      'varType': 'int',
      'varNames': ['a', 'b']
    },
  );

  // Declaración de variables de resultado (agrupadas)
  final declareResultVarsNode = DiagramNode(
    id: "process_${baseId}_3",
    type: NodeType.process,
    position: const Offset(250, 250),
    text: "int suma, resta, multiplicacion, division, modulo",
    metadata: {
      'processType': 'declaration',
      'varType': 'int',
      'varNames': ['suma', 'resta', 'multiplicacion', 'division', 'modulo']
    },
  );

  // Entrada de datos
  final inputANode = DiagramNode(
    id: "input_${baseId}_4",
    type: NodeType.data,
    position: const Offset(250, 350),
    text: "Leer a",
    metadata: {'isOutput': false, 'inputType': 'int', 'varName': 'a'},
  );

  final inputBNode = DiagramNode(
    id: "input_${baseId}_5",
    type: NodeType.data,
    position: const Offset(250, 450),
    text: "Leer b",
    metadata: {'isOutput': false, 'inputType': 'int', 'varName': 'b'},
  );

  // Operaciones aritméticas
  final sumNode = DiagramNode(
    id: "process_${baseId}_6",
    type: NodeType.process,
    position: const Offset(250, 550),
    text: "suma = a + b",
    metadata: {'processType': 'arithmetic', 'operator': '+'},
  );

  final subNode = DiagramNode(
    id: "process_${baseId}_7",
    type: NodeType.process,
    position: const Offset(250, 650),
    text: "resta = a - b",
    metadata: {'processType': 'arithmetic', 'operator': '-'},
  );

  final mulNode = DiagramNode(
    id: "process_${baseId}_8",
    type: NodeType.process,
    position: const Offset(250, 750),
    text: "multiplicacion = a * b",
    metadata: {'processType': 'arithmetic', 'operator': '*'},
  );

  final divNode = DiagramNode(
    id: "process_${baseId}_9",
    type: NodeType.process,
    position: const Offset(250, 850),
    text: "division = a / b",
    metadata: {'processType': 'arithmetic', 'operator': '/'},
  );

  final modNode = DiagramNode(
    id: "process_${baseId}_10",
    type: NodeType.process,
    position: const Offset(250, 950),
    text: "modulo = a % b",
    metadata: {'processType': 'arithmetic', 'operator': '%'},
  );

  // Salida de resultados
  final outputNode = DiagramNode(
    id: "output_${baseId}_11",
    type: NodeType.data,
    position: const Offset(250, 1050),
    text: "Escribir suma, resta, multiplicacion, division, modulo",
    metadata: {'isOutput': true, 'outputType': 'variables'},
  );

  final endNode = DiagramNode(
    id: "end_${baseId}_12",
    type: NodeType.terminal,
    position: const Offset(250, 1150),
    text: "Fin",
  );

  final nodes = [
    commentNode,
    startNode,
    declareInputVarsNode,
    declareResultVarsNode,
    inputANode,
    inputBNode,
    sumNode,
    subNode,
    mulNode,
    divNode,
    modNode,
    outputNode,
    endNode
  ];

  final connections = [
    Connection(source: startNode, target: declareInputVarsNode, label: ""),
    Connection(
        source: declareInputVarsNode, target: declareResultVarsNode, label: ""),
    Connection(source: declareResultVarsNode, target: inputANode, label: ""),
    Connection(source: inputANode, target: inputBNode, label: ""),
    Connection(source: inputBNode, target: sumNode, label: ""),
    Connection(source: sumNode, target: subNode, label: ""),
    Connection(source: subNode, target: mulNode, label: ""),
    Connection(source: mulNode, target: divNode, label: ""),
    Connection(source: divNode, target: modNode, label: ""),
    Connection(source: modNode, target: outputNode, label: ""),
    Connection(source: outputNode, target: endNode, label: ""),
  ];

  return SavedDiagram(
    name: "03. Calculadora Básica",
    description:
        "UNIDAD I - Nivel Básico: Operaciones aritméticas (+, -, *, /, %) con dos números",
    createdAt: now,
    updatedAt: now,
    nodes: nodes,
    connections: connections,
    isTemplate: true,
  );
}

/// P4: Conversión de Temperatura
Future<SavedDiagram> createConversionTemperaturaTemplate() async {
  final now = DateTime.now();
  final baseId = now.millisecondsSinceEpoch;

  final commentNode = DiagramNode(
    id: "comment_${baseId}_0",
    type: NodeType.comment,
    position: const Offset(420, 50),
    text:
        "/* Convierte temperatura de Celsius a Fahrenheit.\nFórmula: F = (C × 9/5) + 32 */",
  );

  final startNode = DiagramNode(
    id: "start_${baseId}_1",
    type: NodeType.terminal,
    position: const Offset(250, 50),
    text: "Inicio",
  );

  // Declaración de variables
  final declareVarsNode = DiagramNode(
    id: "process_${baseId}_2",
    type: NodeType.process,
    position: const Offset(250, 150),
    text: "float celsius, fahrenheit",
    metadata: {
      'processType': 'declaration',
      'varType': 'float',
      'varNames': ['celsius', 'fahrenheit']
    },
  );

  final inputNode = DiagramNode(
    id: "input_${baseId}_3",
    type: NodeType.data,
    position: const Offset(250, 250),
    text: "Leer celsius",
    metadata: {'isOutput': false, 'inputType': 'float', 'varName': 'celsius'},
  );

  final processNode = DiagramNode(
    id: "process_${baseId}_4",
    type: NodeType.process,
    position: const Offset(250, 350),
    text: "fahrenheit = (celsius * 9.0 / 5.0) + 32.0",
    metadata: {'processType': 'arithmetic'},
  );

  final outputNode = DiagramNode(
    id: "output_${baseId}_5",
    type: NodeType.data,
    position: const Offset(250, 450),
    text: "Escribir fahrenheit",
    metadata: {'isOutput': true, 'outputType': 'float'},
  );

  final endNode = DiagramNode(
    id: "end_${baseId}_6",
    type: NodeType.terminal,
    position: const Offset(250, 550),
    text: "Fin",
  );

  final nodes = [
    commentNode,
    startNode,
    declareVarsNode,
    inputNode,
    processNode,
    outputNode,
    endNode
  ];

  final connections = [
    Connection(source: startNode, target: declareVarsNode, label: ""),
    Connection(source: declareVarsNode, target: inputNode, label: ""),
    Connection(source: inputNode, target: processNode, label: ""),
    Connection(source: processNode, target: outputNode, label: ""),
    Connection(source: outputNode, target: endNode, label: ""),
  ];

  return SavedDiagram(
    name: "04. Conversión de Temperatura",
    description:
        "UNIDAD I - Nivel Básico: Conversión de Celsius a Fahrenheit usando fórmulas matemáticas",
    createdAt: now,
    updatedAt: now,
    nodes: nodes,
    connections: connections,
    isTemplate: true,
  );
}
