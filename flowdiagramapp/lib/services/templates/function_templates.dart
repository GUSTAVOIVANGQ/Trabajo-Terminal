part of '../template_definitions.dart';

// UNIDAD II - Nivel 5: Funciones y Apuntadores (plantillas 17 a 20).

// ============================================================
// UNIDAD II - NIVEL 5: FUNCIONES Y APUNTADORES
// ============================================================

/// P17: Función Suma (Subproceso)
Future<SavedDiagram> createFuncionSumaTemplate() async {
  final now = DateTime.now();
  final baseId = now.millisecondsSinceEpoch;

  final commentNode = DiagramNode(
    id: "comment_${baseId}_0",
    type: NodeType.comment,
    position: const Offset(500, 50),
    text:
        "/* Demuestra el uso de funciones con parámetros y retorno.\nConcepto: Subproceso predefinido, paso por valor */",
  );

  final startNode = DiagramNode(
    id: "start_${baseId}_1",
    type: NodeType.terminal,
    position: const Offset(280, 50),
    text: "Inicio",
  );

  // Declaraciones de variables
  final declareVarsNode = DiagramNode(
    id: "process_${baseId}_2",
    type: NodeType.process,
    position: const Offset(280, 130),
    text: "int a, b, resultado",
    metadata: {
      'processType': 'declaration',
      'varType': 'int',
      'varNames': ['a', 'b', 'resultado']
    },
  );

  final inputANode = DiagramNode(
    id: "input_${baseId}_3",
    type: NodeType.data,
    position: const Offset(280, 210),
    text: "Leer a",
    metadata: {'isOutput': false, 'inputType': 'int', 'varName': 'a'},
  );

  final inputBNode = DiagramNode(
    id: "input_${baseId}_4",
    type: NodeType.data,
    position: const Offset(280, 290),
    text: "Leer b",
    metadata: {'isOutput': false, 'inputType': 'int', 'varName': 'b'},
  );

  final callFunctionNode = DiagramNode(
    id: "subprocess_${baseId}_5",
    type: NodeType.predefinedProcess,
    position: const Offset(280, 380),
    text: "resultado = Suma(a, b)",
    metadata: {
      'functionName': 'Suma',
      'parameters': 'a, b',
      'returnVar': 'resultado'
    },
  );

  final outputNode = DiagramNode(
    id: "output_${baseId}_6",
    type: NodeType.data,
    position: const Offset(280, 470),
    text: "Escribir \"La suma es:\", resultado",
    metadata: {'isOutput': true},
  );

  final endNode = DiagramNode(
    id: "end_${baseId}_7",
    type: NodeType.terminal,
    position: const Offset(280, 560),
    text: "Fin",
  );

  // Subproceso Suma
  final subStartNode = DiagramNode(
    id: "sub_start_${baseId}_8",
    type: NodeType.terminal,
    position: const Offset(600, 130),
    text: "Inicio Suma(x, y)",
  );

  final subDeclareNode = DiagramNode(
    id: "sub_process_${baseId}_9",
    type: NodeType.process,
    position: const Offset(600, 210),
    text: "int retorno",
    metadata: {
      'processType': 'declaration',
      'varType': 'int',
      'varName': 'retorno'
    },
  );

  final subProcessNode = DiagramNode(
    id: "sub_process_${baseId}_10",
    type: NodeType.process,
    position: const Offset(600, 290),
    text: "retorno = x + y",
    metadata: {'processType': 'arithmetic'},
  );

  final subReturnNode = DiagramNode(
    id: "sub_return_${baseId}_11",
    type: NodeType.data,
    position: const Offset(600, 370),
    text: "return retorno",
    metadata: {'isOutput': true, 'isReturn': true},
  );

  final subEndNode = DiagramNode(
    id: "sub_end_${baseId}_12",
    type: NodeType.terminal,
    position: const Offset(600, 450),
    text: "Fin Suma",
  );

  final nodes = [
    commentNode,
    startNode,
    declareVarsNode,
    inputANode,
    inputBNode,
    callFunctionNode,
    outputNode,
    endNode,
    subStartNode,
    subDeclareNode,
    subProcessNode,
    subReturnNode,
    subEndNode
  ];

  final connections = [
    // Programa principal
    Connection(source: startNode, target: declareVarsNode, label: ""),
    Connection(source: declareVarsNode, target: inputANode, label: ""),
    Connection(source: inputANode, target: inputBNode, label: ""),
    Connection(source: inputBNode, target: callFunctionNode, label: ""),
    Connection(source: callFunctionNode, target: outputNode, label: ""),
    Connection(source: outputNode, target: endNode, label: ""),
    // Subproceso
    Connection(source: subStartNode, target: subDeclareNode, label: ""),
    Connection(source: subDeclareNode, target: subProcessNode, label: ""),
    Connection(source: subProcessNode, target: subReturnNode, label: ""),
    Connection(source: subReturnNode, target: subEndNode, label: ""),
  ];

  return SavedDiagram(
    name: "17. Función Suma",
    description:
        "UNIDAD II - Nivel Funciones: Subproceso con parámetros y retorno",
    createdAt: now,
    updatedAt: now,
    nodes: nodes,
    connections: connections,
    isTemplate: true,
  );
}

/// P18: Función Factorial (Subproceso)
Future<SavedDiagram> createFuncionFactorialTemplate() async {
  final now = DateTime.now();
  final baseId = now.millisecondsSinceEpoch;

  final commentNode = DiagramNode(
    id: "comment_${baseId}_0",
    type: NodeType.comment,
    position: const Offset(500, 50),
    text:
        "/* Calcula factorial usando una función separada.\nConcepto: Modularización con subprocesos */",
  );

  final startNode = DiagramNode(
    id: "start_${baseId}_1",
    type: NodeType.terminal,
    position: const Offset(280, 50),
    text: "Inicio",
  );

  // Declaraciones de variables
  final declareVarsNode = DiagramNode(
    id: "process_${baseId}_2",
    type: NodeType.process,
    position: const Offset(280, 130),
    text: "int n, resultado",
    metadata: {
      'processType': 'declaration',
      'varType': 'int',
      'varNames': ['n', 'resultado']
    },
  );

  final inputNode = DiagramNode(
    id: "input_${baseId}_3",
    type: NodeType.data,
    position: const Offset(280, 210),
    text: "Leer n",
    metadata: {'isOutput': false, 'inputType': 'int', 'varName': 'n'},
  );

  final callFunctionNode = DiagramNode(
    id: "subprocess_${baseId}_4",
    type: NodeType.predefinedProcess,
    position: const Offset(280, 300),
    text: "resultado = Factorial(n)",
    metadata: {
      'functionName': 'Factorial',
      'parameters': 'n',
      'returnVar': 'resultado'
    },
  );

  final outputNode = DiagramNode(
    id: "output_${baseId}_5",
    type: NodeType.data,
    position: const Offset(280, 390),
    text: "Escribir \"Factorial:\", resultado",
    metadata: {'isOutput': true},
  );

  final endNode = DiagramNode(
    id: "end_${baseId}_6",
    type: NodeType.terminal,
    position: const Offset(280, 480),
    text: "Fin",
  );

  // Subproceso Factorial
  final subStartNode = DiagramNode(
    id: "sub_start_${baseId}_7",
    type: NodeType.terminal,
    position: const Offset(600, 50),
    text: "Inicio Factorial(num)",
  );

  final subDeclareNode = DiagramNode(
    id: "sub_process_${baseId}_8",
    type: NodeType.process,
    position: const Offset(600, 130),
    text: "int fact, i",
    metadata: {
      'processType': 'declaration',
      'varType': 'int',
      'varNames': ['fact', 'i']
    },
  );

  final subInitNode = DiagramNode(
    id: "sub_init_${baseId}_9",
    type: NodeType.process,
    position: const Offset(600, 210),
    text: "fact = 1",
    metadata: {'processType': 'assignment'},
  );

  final subForNode = DiagramNode(
    id: "sub_loop_${baseId}_10",
    type: NodeType.preparation,
    position: const Offset(600, 300),
    text: "for (i = 1; i <= num; i++)",
    metadata: {'loopType': 'for'},
  );

  final subProcessNode = DiagramNode(
    id: "sub_process_${baseId}_11",
    type: NodeType.process,
    position: const Offset(800, 300),
    text: "fact = fact * i",
    metadata: {'processType': 'arithmetic'},
  );

  final subReturnNode = DiagramNode(
    id: "sub_return_${baseId}_12",
    type: NodeType.data,
    position: const Offset(600, 420),
    text: "return fact",
    metadata: {'isOutput': true, 'isReturn': true},
  );

  final subEndNode = DiagramNode(
    id: "sub_end_${baseId}_13",
    type: NodeType.terminal,
    position: const Offset(600, 510),
    text: "Fin Factorial",
  );

  final nodes = [
    commentNode,
    startNode,
    declareVarsNode,
    inputNode,
    callFunctionNode,
    outputNode,
    endNode,
    subStartNode,
    subDeclareNode,
    subInitNode,
    subForNode,
    subProcessNode,
    subReturnNode,
    subEndNode
  ];

  final connections = [
    // Programa principal
    Connection(source: startNode, target: declareVarsNode, label: ""),
    Connection(source: declareVarsNode, target: inputNode, label: ""),
    Connection(source: inputNode, target: callFunctionNode, label: ""),
    Connection(source: callFunctionNode, target: outputNode, label: ""),
    Connection(source: outputNode, target: endNode, label: ""),
    // Subproceso
    Connection(source: subStartNode, target: subDeclareNode, label: ""),
    Connection(source: subDeclareNode, target: subInitNode, label: ""),
    Connection(source: subInitNode, target: subForNode, label: ""),
    Connection(source: subForNode, target: subProcessNode, label: "Verdadero"),
    Connection(
        source: subProcessNode,
        target: subForNode,
        label: "",
        isLoopBack: true),
    Connection(source: subForNode, target: subReturnNode, label: "Falso"),
    Connection(source: subReturnNode, target: subEndNode, label: ""),
  ];

  return SavedDiagram(
    name: "18. Función Factorial",
    description:
        "UNIDAD II - Nivel Funciones: Función con bucle interno y retorno",
    createdAt: now,
    updatedAt: now,
    nodes: nodes,
    connections: connections,
    isTemplate: true,
  );
}

/// P19: Intercambio Swap (Paso por Referencia)
Future<SavedDiagram> createSwapTemplate() async {
  final now = DateTime.now();
  final baseId = now.millisecondsSinceEpoch;

  final commentNode = DiagramNode(
    id: "comment_${baseId}_0",
    type: NodeType.comment,
    position: const Offset(500, 50),
    text:
        "/* Intercambia dos variables usando apuntadores.\nConcepto: Paso por referencia con * y & */",
  );

  final startNode = DiagramNode(
    id: "start_${baseId}_1",
    type: NodeType.terminal,
    position: const Offset(280, 50),
    text: "Inicio",
  );

  final initANode = DiagramNode(
    id: "process_${baseId}_2",
    type: NodeType.process,
    position: const Offset(280, 140),
    text: "int a = 5",
    metadata: {
      'processType': 'initialization',
      'varType': 'int',
      'varName': 'a',
      'value': '5'
    },
  );

  final initBNode = DiagramNode(
    id: "process_${baseId}_3",
    type: NodeType.process,
    position: const Offset(280, 230),
    text: "int b = 10",
    metadata: {
      'processType': 'initialization',
      'varType': 'int',
      'varName': 'b',
      'value': '10'
    },
  );

  final outputBeforeNode = DiagramNode(
    id: "output_${baseId}_4",
    type: NodeType.data,
    position: const Offset(280, 320),
    text: "Escribir \"Antes: a=\", a, \"b=\", b",
    metadata: {'isOutput': true},
  );

  final callSwapNode = DiagramNode(
    id: "subprocess_${baseId}_5",
    type: NodeType.predefinedProcess,
    position: const Offset(280, 420),
    text: "Swap(&a, &b)",
    metadata: {
      'functionName': 'Swap',
      'parameters': '&a, &b',
      'passByReference': true
    },
  );

  final outputAfterNode = DiagramNode(
    id: "output_${baseId}_6",
    type: NodeType.data,
    position: const Offset(280, 520),
    text: "Escribir \"Después: a=\", a, \"b=\", b",
    metadata: {'isOutput': true},
  );

  final endNode = DiagramNode(
    id: "end_${baseId}_7",
    type: NodeType.terminal,
    position: const Offset(280, 620),
    text: "Fin",
  );

  // Subproceso Swap con apuntadores
  final subStartNode = DiagramNode(
    id: "sub_start_${baseId}_8",
    type: NodeType.terminal,
    position: const Offset(600, 140),
    text: "Inicio Swap(int *x, int *y)",
  );

  final subDeclareNode = DiagramNode(
    id: "sub_process_${baseId}_9",
    type: NodeType.process,
    position: const Offset(600, 230),
    text: "int temp",
    metadata: {
      'processType': 'declaration',
      'varType': 'int',
      'varName': 'temp'
    },
  );

  final subTempNode = DiagramNode(
    id: "sub_process_${baseId}_10",
    type: NodeType.process,
    position: const Offset(600, 320),
    text: "temp = *x",
    metadata: {'processType': 'pointer_deref'},
  );

  final subAssign1Node = DiagramNode(
    id: "sub_process_${baseId}_11",
    type: NodeType.process,
    position: const Offset(600, 410),
    text: "*x = *y",
    metadata: {'processType': 'pointer_deref'},
  );

  final subAssign2Node = DiagramNode(
    id: "sub_process_${baseId}_12",
    type: NodeType.process,
    position: const Offset(600, 500),
    text: "*y = temp",
    metadata: {'processType': 'pointer_deref'},
  );

  final subEndNode = DiagramNode(
    id: "sub_end_${baseId}_13",
    type: NodeType.terminal,
    position: const Offset(600, 590),
    text: "Fin Swap",
  );

  final nodes = [
    commentNode,
    startNode,
    initANode,
    initBNode,
    outputBeforeNode,
    callSwapNode,
    outputAfterNode,
    endNode,
    subStartNode,
    subDeclareNode,
    subTempNode,
    subAssign1Node,
    subAssign2Node,
    subEndNode
  ];

  final connections = [
    // Programa principal
    Connection(source: startNode, target: initANode, label: ""),
    Connection(source: initANode, target: initBNode, label: ""),
    Connection(source: initBNode, target: outputBeforeNode, label: ""),
    Connection(source: outputBeforeNode, target: callSwapNode, label: ""),
    Connection(source: callSwapNode, target: outputAfterNode, label: ""),
    Connection(source: outputAfterNode, target: endNode, label: ""),
    // Subproceso
    Connection(source: subStartNode, target: subDeclareNode, label: ""),
    Connection(source: subDeclareNode, target: subTempNode, label: ""),
    Connection(source: subTempNode, target: subAssign1Node, label: ""),
    Connection(source: subAssign1Node, target: subAssign2Node, label: ""),
    Connection(source: subAssign2Node, target: subEndNode, label: ""),
  ];

  return SavedDiagram(
    name: "19. Intercambio (Swap)",
    description:
        "UNIDAD II - Nivel Apuntadores: Paso por referencia con operadores & y *",
    createdAt: now,
    updatedAt: now,
    nodes: nodes,
    connections: connections,
    isTemplate: true,
  );
}

/// P20: Apuntadores y Arreglos
Future<SavedDiagram> createApuntadoresArreglosTemplate() async {
  final now = DateTime.now();
  final baseId = now.millisecondsSinceEpoch;

  final commentNode = DiagramNode(
    id: "comment_${baseId}_0",
    type: NodeType.comment,
    position: const Offset(500, 50),
    text:
        "/* Recorre un arreglo usando aritmética de apuntadores.\nConcepto: *(ptr+i) equivale a arr[i] */",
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
    position: const Offset(280, 140),
    text: "int arr[5] = {10, 20, 30, 40, 50}",
    metadata: {'processType': 'array_init'},
  );

  final declarePtrNode = DiagramNode(
    id: "process_${baseId}_3",
    type: NodeType.process,
    position: const Offset(280, 230),
    text: "int *ptr = arr",
    metadata: {'processType': 'pointer_init', 'pointerType': 'int'},
  );

  final declareINode = DiagramNode(
    id: "process_${baseId}_4",
    type: NodeType.process,
    position: const Offset(280, 320),
    text: "int i",
    metadata: {'processType': 'declaration', 'varType': 'int', 'varName': 'i'},
  );

  final outputLabelNode = DiagramNode(
    id: "output_${baseId}_5",
    type: NodeType.data,
    position: const Offset(280, 410),
    text: "Escribir \"Recorrido con aritmética de punteros:\"",
    metadata: {'isOutput': true, 'outputType': 'string'},
  );

  final forNode = DiagramNode(
    id: "loop_${baseId}_6",
    type: NodeType.preparation,
    position: const Offset(280, 510),
    text: "for (i = 0; i < 5; i++)",
    metadata: {'loopType': 'for'},
  );

  final outputElementNode = DiagramNode(
    id: "output_${baseId}_7",
    type: NodeType.data,
    position: const Offset(500, 510),
    text: "Escribir *(ptr + i)",
    metadata: {'isOutput': true, 'pointerArithmetic': true},
  );

  final outputLabel2Node = DiagramNode(
    id: "output_${baseId}_8",
    type: NodeType.data,
    position: const Offset(280, 630),
    text: "Escribir \"Dirección del arreglo:\", ptr",
    metadata: {'isOutput': true},
  );

  final endNode = DiagramNode(
    id: "end_${baseId}_9",
    type: NodeType.terminal,
    position: const Offset(280, 730),
    text: "Fin",
  );

  final nodes = [
    commentNode,
    startNode,
    declareArrNode,
    declarePtrNode,
    declareINode,
    outputLabelNode,
    forNode,
    outputElementNode,
    outputLabel2Node,
    endNode
  ];

  final connections = [
    Connection(source: startNode, target: declareArrNode, label: ""),
    Connection(source: declareArrNode, target: declarePtrNode, label: ""),
    Connection(source: declarePtrNode, target: declareINode, label: ""),
    Connection(source: declareINode, target: outputLabelNode, label: ""),
    Connection(source: outputLabelNode, target: forNode, label: ""),
    Connection(source: forNode, target: outputElementNode, label: "Verdadero"),
    Connection(
        source: outputElementNode,
        target: forNode,
        label: "",
        isLoopBack: true),
    Connection(source: forNode, target: outputLabel2Node, label: "Falso"),
    Connection(source: outputLabel2Node, target: endNode, label: ""),
  ];

  return SavedDiagram(
    name: "20. Apuntadores y Arreglos",
    description:
        "UNIDAD II - Nivel Apuntadores: Aritmética de punteros para recorrer arreglos",
    createdAt: now,
    updatedAt: now,
    nodes: nodes,
    connections: connections,
    isTemplate: true,
  );
}
