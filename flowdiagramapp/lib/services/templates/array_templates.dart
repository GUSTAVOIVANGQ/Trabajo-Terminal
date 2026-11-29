part of '../template_definitions.dart';

// UNIDAD I - Nivel 4: Arreglos (plantillas 13 a 16).

// ============================================================
// UNIDAD I - NIVEL 4: ARREGLOS
// ============================================================

/// P13: Suma de Arreglo
Future<SavedDiagram> createSumaArregloTemplate() async {
  final now = DateTime.now();
  final baseId = now.millisecondsSinceEpoch;

  final commentNode = DiagramNode(
    id: "comment_${baseId}_0",
    type: NodeType.comment,
    position: const Offset(520, 50),
    text:
        "/* Suma todos los elementos de un arreglo.\nConcepto: Declaración y recorrido de arreglos */",
  );

  final startNode = DiagramNode(
    id: "start_${baseId}_1",
    type: NodeType.terminal,
    position: const Offset(280, 50),
    text: "Inicio",
  );

  // Declaración de arreglo y variable suma
  final declareArrNode = DiagramNode(
    id: "process_${baseId}_2",
    type: NodeType.process,
    position: const Offset(280, 140),
    text: "int arr[5]",
    metadata: {
      'processType': 'array_declaration',
      'varType': 'int',
      'varName': 'arr',
      'size': '5'
    },
  );

  final declareSumaNode = DiagramNode(
    id: "process_${baseId}_3",
    type: NodeType.process,
    position: const Offset(280, 230),
    text: "int suma, i",
    metadata: {
      'processType': 'declaration',
      'varType': 'int',
      'varNames': ['suma', 'i']
    },
  );

  final forInputNode = DiagramNode(
    id: "loop_${baseId}_4",
    type: NodeType.preparation,
    position: const Offset(280, 330),
    text: "for (i = 0; i < 5; i++)",
    metadata: {
      'loopType': 'for',
      'forInit': 'int i = 0',
      'forCondition': 'i < 5',
      'forIncrement': 'i++'
    },
  );

  final inputNode = DiagramNode(
    id: "input_${baseId}_5",
    type: NodeType.data,
    position: const Offset(500, 330),
    text: "Leer arr[i]",
    metadata: {'isOutput': false, 'inputType': 'int'},
  );

  final initSumaNode = DiagramNode(
    id: "process_${baseId}_6",
    type: NodeType.process,
    position: const Offset(280, 450),
    text: "suma = 0",
    metadata: {'processType': 'assignment', 'varName': 'suma', 'value': '0'},
  );

  final forSumaNode = DiagramNode(
    id: "loop_${baseId}_7",
    type: NodeType.preparation,
    position: const Offset(280, 550),
    text: "for (i = 0; i < 5; i++)",
    metadata: {
      'loopType': 'for',
      'forInit': 'int i = 0',
      'forCondition': 'i < 5',
      'forIncrement': 'i++'
    },
  );

  final processSumaNode = DiagramNode(
    id: "process_${baseId}_8",
    type: NodeType.process,
    position: const Offset(500, 550),
    text: "suma = suma + arr[i]",
    metadata: {'processType': 'arithmetic', 'operator': '+'},
  );

  final outputNode = DiagramNode(
    id: "output_${baseId}_9",
    type: NodeType.data,
    position: const Offset(280, 670),
    text: "Escribir \"Suma total:\", suma",
    metadata: {'isOutput': true},
  );

  final endNode = DiagramNode(
    id: "end_${baseId}_10",
    type: NodeType.terminal,
    position: const Offset(280, 770),
    text: "Fin",
  );

  final nodes = [
    commentNode,
    startNode,
    declareArrNode,
    declareSumaNode,
    forInputNode,
    inputNode,
    initSumaNode,
    forSumaNode,
    processSumaNode,
    outputNode,
    endNode
  ];

  final connections = [
    Connection(source: startNode, target: declareArrNode, label: ""),
    Connection(source: declareArrNode, target: declareSumaNode, label: ""),
    Connection(source: declareSumaNode, target: forInputNode, label: ""),
    Connection(source: forInputNode, target: inputNode, label: "Verdadero"),
    Connection(
        source: inputNode, target: forInputNode, label: "", isLoopBack: true),
    Connection(source: forInputNode, target: initSumaNode, label: "Falso"),
    Connection(source: initSumaNode, target: forSumaNode, label: ""),
    Connection(
        source: forSumaNode, target: processSumaNode, label: "Verdadero"),
    Connection(
        source: processSumaNode,
        target: forSumaNode,
        label: "",
        isLoopBack: true),
    Connection(source: forSumaNode, target: outputNode, label: "Falso"),
    Connection(source: outputNode, target: endNode, label: ""),
  ];

  return SavedDiagram(
    name: "13. Suma de Arreglo",
    description:
        "UNIDAD I - Nivel Arreglos: Declaración, lectura y suma de elementos de un arreglo",
    createdAt: now,
    updatedAt: now,
    nodes: nodes,
    connections: connections,
    isTemplate: true,
  );
}

/// P14: Búsqueda Secuencial
Future<SavedDiagram> createBusquedaSecuencialTemplate() async {
  final now = DateTime.now();
  final baseId = now.millisecondsSinceEpoch;

  final commentNode = DiagramNode(
    id: "comment_${baseId}_0",
    type: NodeType.comment,
    position: const Offset(550, 150),
    text:
        "/* Busca un elemento\nen un arreglo\n(búsqueda lineal).\nConcepto: Recorrido\ncon bandera de\nbúsqueda */",
  );

  final startNode = DiagramNode(
    id: "start_${baseId}_1",
    type: NodeType.terminal,
    position: const Offset(300, 50),
    text: "Inicio",
  );

  // Declaraciones de variables
  final declareVarsNode = DiagramNode(
    id: "process_${baseId}_2",
    type: NodeType.process,
    position: const Offset(300, 140),
    text: "int valorBuscado,\nencontrado, posicion, i",
    metadata: {
      'processType': 'declaration',
      'varType': 'int',
      'varNames': ['valorBuscado', 'encontrado', 'posicion', 'i']
    },
  );

  final declareArrNode = DiagramNode(
    id: "process_${baseId}_3",
    type: NodeType.process,
    position: const Offset(300, 240),
    text: "int arr[5] = {10, 25, 8, 42,\n17}",
    metadata: {'processType': 'array_init'},
  );

  final inputNode = DiagramNode(
    id: "input_${baseId}_4",
    type: NodeType.data,
    position: const Offset(100, 320),
    text: "Leer valorBuscado",
    metadata: {
      'isOutput': false,
      'inputType': 'int',
      'varName': 'valorBuscado'
    },
  );

  final initEncontradoNode = DiagramNode(
    id: "process_${baseId}_5a",
    type: NodeType.process,
    position: const Offset(100, 420),
    text: "encontrado = 0",
    metadata: {'processType': 'assignment'},
  );

  final initPosicionNode = DiagramNode(
    id: "process_${baseId}_5b",
    type: NodeType.process,
    position: const Offset(300, 420),
    text: "posicion = -1",
    metadata: {'processType': 'assignment'},
  );

  final forNode = DiagramNode(
    id: "loop_${baseId}_6",
    type: NodeType.preparation,
    position: const Offset(300, 530),
    text: "for (i = 0; i < 5; i++)",
    metadata: {
      'loopType': 'for',
      'forInit': 'int i = 0',
      'forCondition': 'i < 5',
      'forIncrement': 'i++'
    },
  );

  final decisionNode = DiagramNode(
    id: "decision_${baseId}_7",
    type: NodeType.decision,
    position: const Offset(650, 530),
    text: "arr[i] ==\nvalorBuscado",
  );

  final foundEncontradoNode = DiagramNode(
    id: "process_${baseId}_8a",
    type: NodeType.process,
    position: const Offset(650, 420),
    text: "encontrado = 1",
    metadata: {'processType': 'assignment'},
  );

  final foundPosicionNode = DiagramNode(
    id: "process_${baseId}_8b",
    type: NodeType.process,
    position: const Offset(480, 420),
    text: "posicion = i",
    metadata: {'processType': 'assignment'},
  );

  final checkFoundNode = DiagramNode(
    id: "decision_${baseId}_9",
    type: NodeType.decision,
    position: const Offset(300, 650),
    text: "encontrado == 1",
  );

  final outputFoundNode = DiagramNode(
    id: "output_${baseId}_10",
    type: NodeType.data,
    position: const Offset(550, 650),
    text: "Escribir \"Encontrado en posición:\", posicion",
    metadata: {'isOutput': true},
  );

  final outputNotFoundNode = DiagramNode(
    id: "output_${baseId}_11",
    type: NodeType.data,
    position: const Offset(300, 770),
    text: "Escribir \"No encontrado\"",
    metadata: {'isOutput': true, 'outputType': 'string'},
  );

  final endNode = DiagramNode(
    id: "end_${baseId}_12",
    type: NodeType.terminal,
    position: const Offset(300, 880),
    text: "Fin",
  );

  final nodes = [
    commentNode,
    startNode,
    declareVarsNode,
    declareArrNode,
    inputNode,
    initEncontradoNode,
    initPosicionNode,
    forNode,
    decisionNode,
    foundEncontradoNode,
    foundPosicionNode,
    checkFoundNode,
    outputFoundNode,
    outputNotFoundNode,
    endNode
  ];

  final connections = [
    Connection(source: startNode, target: declareVarsNode, label: ""),
    Connection(source: declareVarsNode, target: declareArrNode, label: ""),
    Connection(source: declareArrNode, target: inputNode, label: ""),
    Connection(source: inputNode, target: initEncontradoNode, label: ""),
    Connection(source: initEncontradoNode, target: initPosicionNode, label: ""),
    Connection(source: initPosicionNode, target: forNode, label: ""),
    Connection(source: forNode, target: decisionNode, label: "Verdadero"),
    Connection(
        source: decisionNode,
        target: forNode,
        label: "Falso",
        isLoopBack: true),
    Connection(
        source: decisionNode, target: foundEncontradoNode, label: "Verdadero"),
    Connection(
        source: foundEncontradoNode, target: foundPosicionNode, label: ""),
    Connection(
        source: foundPosicionNode,
        target: forNode,
        label: "",
        isLoopBack: true),
    Connection(source: forNode, target: checkFoundNode, label: "Falso"),
    Connection(source: checkFoundNode, target: outputFoundNode, label: "Sí"),
    Connection(source: checkFoundNode, target: outputNotFoundNode, label: "No"),
    Connection(source: outputFoundNode, target: endNode, label: ""),
    Connection(source: outputNotFoundNode, target: endNode, label: ""),
  ];

  return SavedDiagram(
    name: "14. Búsqueda Secuencial",
    description:
        "UNIDAD I - Nivel Arreglos: Búsqueda lineal con bandera de encontrado",
    createdAt: now,
    updatedAt: now,
    nodes: nodes,
    connections: connections,
    isTemplate: true,
  );
}

/// P15: Ordenamiento Burbuja (Bubble Sort)
Future<SavedDiagram> createBubbleSortTemplate() async {
  final now = DateTime.now();
  final baseId = now.millisecondsSinceEpoch;

  final commentNode = DiagramNode(
    id: "comment_${baseId}_0",
    type: NodeType.comment,
    position: const Offset(580, 50),
    text:
        "/* Ordena un arreglo usando Bubble Sort.\nCompara elementos adyacentes e intercambia si están desordenados.\nComplejidad: O(n²) */",
  );

  final startNode = DiagramNode(
    id: "start_${baseId}_1",
    type: NodeType.terminal,
    position: const Offset(280, 50),
    text: "Inicio",
  );

  final declareArrNode = DiagramNode(
    id: "process_${baseId}_2",
    type: NodeType.process,
    position: const Offset(280, 130),
    text: "int arr[5]",
    metadata: {
      'processType': 'array_declaration',
      'varType': 'int',
      'varName': 'arr',
      'size': '5'
    },
  );

  final declareTempNode = DiagramNode(
    id: "process_${baseId}_3",
    type: NodeType.process,
    position: const Offset(280, 210),
    text: "int temp, i, j",
    metadata: {
      'processType': 'declaration',
      'varType': 'int',
      'varNames': ['temp', 'i', 'j']
    },
  );

  final forInputNode = DiagramNode(
    id: "loop_${baseId}_4",
    type: NodeType.preparation,
    position: const Offset(280, 300),
    text: "for (i = 0; i < 5; i++)",
    metadata: {'loopType': 'for'},
  );

  final inputNode = DiagramNode(
    id: "input_${baseId}_5",
    type: NodeType.data,
    position: const Offset(500, 300),
    text: "Leer arr[i]",
    metadata: {'isOutput': false},
  );

  final forINode = DiagramNode(
    id: "loop_${baseId}_6",
    type: NodeType.preparation,
    position: const Offset(280, 410),
    text: "for (i = 0; i < 4; i++)",
    metadata: {
      'loopType': 'for',
      'forInit': 'int i = 0',
      'forCondition': 'i < 4',
      'forIncrement': 'i++'
    },
  );

  final forJNode = DiagramNode(
    id: "loop_${baseId}_7",
    type: NodeType.preparation,
    position: const Offset(500, 410),
    text: "for (j = 0; j < 4-i; j++)",
    metadata: {
      'loopType': 'for',
      'forInit': 'int j = 0',
      'forCondition': 'j < 4-i',
      'forIncrement': 'j++'
    },
  );

  final decisionNode = DiagramNode(
    id: "decision_${baseId}_8",
    type: NodeType.decision,
    position: const Offset(700, 410),
    text: "arr[j] > arr[j+1]",
  );

  final swapNode = DiagramNode(
    id: "process_${baseId}_9",
    type: NodeType.process,
    position: const Offset(700, 550),
    text: "temp = arr[j]\narr[j] = arr[j+1]\narr[j+1] = temp",
    metadata: {'processType': 'swap'},
  );

  final outputLabelNode = DiagramNode(
    id: "output_${baseId}_10",
    type: NodeType.data,
    position: const Offset(280, 650),
    text: "Escribir \"Arreglo ordenado:\"",
    metadata: {'isOutput': true, 'outputType': 'string'},
  );

  final forOutputNode = DiagramNode(
    id: "loop_${baseId}_11",
    type: NodeType.preparation,
    position: const Offset(280, 750),
    text: "for (i = 0; i < 5; i++)",
    metadata: {'loopType': 'for'},
  );

  final outputNode = DiagramNode(
    id: "output_${baseId}_12",
    type: NodeType.data,
    position: const Offset(500, 750),
    text: "Escribir arr[i]",
    metadata: {'isOutput': true},
  );

  final endNode = DiagramNode(
    id: "end_${baseId}_13",
    type: NodeType.terminal,
    position: const Offset(280, 870),
    text: "Fin",
  );

  final nodes = [
    commentNode,
    startNode,
    declareArrNode,
    declareTempNode,
    forInputNode,
    inputNode,
    forINode,
    forJNode,
    decisionNode,
    swapNode,
    outputLabelNode,
    forOutputNode,
    outputNode,
    endNode
  ];

  final connections = [
    Connection(source: startNode, target: declareArrNode, label: ""),
    Connection(source: declareArrNode, target: declareTempNode, label: ""),
    Connection(source: declareTempNode, target: forInputNode, label: ""),
    Connection(source: forInputNode, target: inputNode, label: "Verdadero"),
    Connection(
        source: inputNode, target: forInputNode, label: "", isLoopBack: true),
    Connection(source: forInputNode, target: forINode, label: "Falso"),
    Connection(source: forINode, target: forJNode, label: "Verdadero"),
    Connection(source: forJNode, target: decisionNode, label: "Verdadero"),
    Connection(source: decisionNode, target: swapNode, label: "Sí"),
    Connection(
        source: decisionNode, target: forJNode, label: "No", isLoopBack: true),
    Connection(source: swapNode, target: forJNode, label: "", isLoopBack: true),
    Connection(
        source: forJNode, target: forINode, label: "Falso", isLoopBack: true),
    Connection(source: forINode, target: outputLabelNode, label: "Falso"),
    Connection(source: outputLabelNode, target: forOutputNode, label: ""),
    Connection(source: forOutputNode, target: outputNode, label: "Verdadero"),
    Connection(
        source: outputNode, target: forOutputNode, label: "", isLoopBack: true),
    Connection(source: forOutputNode, target: endNode, label: "Falso"),
  ];

  return SavedDiagram(
    name: "15. Ordenamiento Burbuja",
    description:
        "UNIDAD I - Nivel Arreglos: Algoritmo Bubble Sort con bucles anidados",
    createdAt: now,
    updatedAt: now,
    nodes: nodes,
    connections: connections,
    isTemplate: true,
  );
}

/// P16: Ordenamiento Selección (Selection Sort)
Future<SavedDiagram> createSelectionSortTemplate() async {
  final now = DateTime.now();
  final baseId = now.millisecondsSinceEpoch;

  final commentNode = DiagramNode(
    id: "comment_${baseId}_0",
    type: NodeType.comment,
    position: const Offset(580, 50),
    text:
        "/* Ordena un arreglo usando Selection Sort.\nBusca el mínimo en cada iteración y lo coloca al inicio.\nComplejidad: O(n²) */",
  );

  final startNode = DiagramNode(
    id: "start_${baseId}_1",
    type: NodeType.terminal,
    position: const Offset(280, 50),
    text: "Inicio",
  );

  final declareArrNode = DiagramNode(
    id: "process_${baseId}_2",
    type: NodeType.process,
    position: const Offset(280, 130),
    text: "int arr[5]",
    metadata: {'processType': 'array_declaration'},
  );

  final declareVarsNode = DiagramNode(
    id: "process_${baseId}_3",
    type: NodeType.process,
    position: const Offset(280, 210),
    text: "int minIdx, temp, i, j",
    metadata: {
      'processType': 'declaration',
      'varType': 'int',
      'varNames': ['minIdx', 'temp', 'i', 'j']
    },
  );

  final forInputNode = DiagramNode(
    id: "loop_${baseId}_4",
    type: NodeType.preparation,
    position: const Offset(280, 300),
    text: "for (i = 0; i < 5; i++)",
    metadata: {'loopType': 'for'},
  );

  final inputNode = DiagramNode(
    id: "input_${baseId}_5",
    type: NodeType.data,
    position: const Offset(500, 300),
    text: "Leer arr[i]",
    metadata: {'isOutput': false},
  );

  final forINode = DiagramNode(
    id: "loop_${baseId}_6",
    type: NodeType.preparation,
    position: const Offset(280, 400),
    text: "for (i = 0; i < 4; i++)",
    metadata: {'loopType': 'for'},
  );

  final initMinNode = DiagramNode(
    id: "process_${baseId}_7",
    type: NodeType.process,
    position: const Offset(500, 400),
    text: "minIdx = i",
    metadata: {'processType': 'assignment'},
  );

  final forJNode = DiagramNode(
    id: "loop_${baseId}_8",
    type: NodeType.preparation,
    position: const Offset(500, 500),
    text: "for (j = i+1; j < 5; j++)",
    metadata: {'loopType': 'for'},
  );

  final decisionMinNode = DiagramNode(
    id: "decision_${baseId}_9",
    type: NodeType.decision,
    position: const Offset(700, 500),
    text: "arr[j] < arr[minIdx]",
  );

  final updateMinNode = DiagramNode(
    id: "process_${baseId}_10",
    type: NodeType.process,
    position: const Offset(700, 620),
    text: "minIdx = j",
    metadata: {'processType': 'assignment'},
  );

  final decisionSwapNode = DiagramNode(
    id: "decision_${baseId}_11",
    type: NodeType.decision,
    position: const Offset(500, 720),
    text: "minIdx != i",
  );

  final swapNode = DiagramNode(
    id: "process_${baseId}_12",
    type: NodeType.process,
    position: const Offset(700, 720),
    text: "temp = arr[i]\narr[i] = arr[minIdx]\narr[minIdx] = temp",
    metadata: {'processType': 'swap'},
  );

  final outputLabelNode = DiagramNode(
    id: "output_${baseId}_13",
    type: NodeType.data,
    position: const Offset(280, 840),
    text: "Escribir \"Arreglo ordenado:\"",
    metadata: {'isOutput': true, 'outputType': 'string'},
  );

  final forOutputNode = DiagramNode(
    id: "loop_${baseId}_14",
    type: NodeType.preparation,
    position: const Offset(280, 930),
    text: "for (i = 0; i < 5; i++)",
    metadata: {'loopType': 'for'},
  );

  final outputNode = DiagramNode(
    id: "output_${baseId}_15",
    type: NodeType.data,
    position: const Offset(500, 930),
    text: "Escribir arr[i]",
    metadata: {'isOutput': true},
  );

  final endNode = DiagramNode(
    id: "end_${baseId}_16",
    type: NodeType.terminal,
    position: const Offset(280, 1050),
    text: "Fin",
  );

  final nodes = [
    commentNode,
    startNode,
    declareArrNode,
    declareVarsNode,
    forInputNode,
    inputNode,
    forINode,
    initMinNode,
    forJNode,
    decisionMinNode,
    updateMinNode,
    decisionSwapNode,
    swapNode,
    outputLabelNode,
    forOutputNode,
    outputNode,
    endNode
  ];

  final connections = [
    Connection(source: startNode, target: declareArrNode, label: ""),
    Connection(source: declareArrNode, target: declareVarsNode, label: ""),
    Connection(source: declareVarsNode, target: forInputNode, label: ""),
    Connection(source: forInputNode, target: inputNode, label: "Verdadero"),
    Connection(
        source: inputNode, target: forInputNode, label: "", isLoopBack: true),
    Connection(source: forInputNode, target: forINode, label: "Falso"),
    Connection(source: forINode, target: initMinNode, label: "Verdadero"),
    Connection(source: initMinNode, target: forJNode, label: ""),
    Connection(source: forJNode, target: decisionMinNode, label: "Verdadero"),
    Connection(source: decisionMinNode, target: updateMinNode, label: "Sí"),
    Connection(
        source: decisionMinNode,
        target: forJNode,
        label: "No",
        isLoopBack: true),
    Connection(
        source: updateMinNode, target: forJNode, label: "", isLoopBack: true),
    Connection(source: forJNode, target: decisionSwapNode, label: "Falso"),
    Connection(source: decisionSwapNode, target: swapNode, label: "Sí"),
    Connection(
        source: decisionSwapNode,
        target: forINode,
        label: "No",
        isLoopBack: true),
    Connection(source: swapNode, target: forINode, label: "", isLoopBack: true),
    Connection(source: forINode, target: outputLabelNode, label: "Falso"),
    Connection(source: outputLabelNode, target: forOutputNode, label: ""),
    Connection(source: forOutputNode, target: outputNode, label: "Verdadero"),
    Connection(
        source: outputNode, target: forOutputNode, label: "", isLoopBack: true),
    Connection(source: forOutputNode, target: endNode, label: "Falso"),
  ];

  return SavedDiagram(
    name: "16. Ordenamiento Selección",
    description:
        "UNIDAD I - Nivel Arreglos: Algoritmo Selection Sort buscando mínimo",
    createdAt: now,
    updatedAt: now,
    nodes: nodes,
    connections: connections,
    isTemplate: true,
  );
}
