part of '../template_definitions.dart';

// UNIDAD I - Nivel 3: Iteración - Bucles (plantillas 09 a 12).

// ============================================================
// UNIDAD I - NIVEL 3: ITERACIÓN - BUCLES
// ============================================================

/// P9: Contador While
Future<SavedDiagram> createContadorWhileTemplate() async {
  final now = DateTime.now();
  final baseId = now.millisecondsSinceEpoch;

  // Comentario explicativo
  final commentNode = DiagramNode(
    id: "comment_${baseId}_0",
    type: NodeType.comment,
    position: const Offset(500, 50),
    text:
        "/* Cuenta del 1 al N usando while.\nConcepto: Bucle pre-condición con símbolo de decisión (rombo) */",
  );

  // Nodo inicial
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
    text: "int limite, contador",
    metadata: {
      'processType': 'declaration',
      'varType': 'int',
      'varNames': ['limite', 'contador']
    },
  );

  // Leer el límite
  final inputNode = DiagramNode(
    id: "input_${baseId}_3",
    type: NodeType.data,
    position: const Offset(280, 230),
    text: "Leer limite",
    metadata: {'isOutput': false, 'inputType': 'int', 'varName': 'limite'},
  );

  // Inicializar contador (instrucciones antes del ciclo)
  final initNode = DiagramNode(
    id: "process_${baseId}_4",
    type: NodeType.process,
    position: const Offset(280, 320),
    text: "contador = 1",
    metadata: {
      'processType': 'assignment',
      'varName': 'contador',
      'value': '1'
    },
  );

  // Nodo de decisión del while (rombo) - símbolo correcto según ISO 5807
  final whileDecisionNode = DiagramNode(
    id: "decision_${baseId}_5",
    type: NodeType.decision,
    position: const Offset(280, 430),
    text: "contador <= limite",
    metadata: {
      'structureType': 'loop',
      'loopType': 'while',
      'role': 'loop-condition',
      'condition': 'contador <= limite'
    },
  );

  // Cuerpo del ciclo: Escribir contador
  final outputContadorNode = DiagramNode(
    id: "output_${baseId}_6",
    type: NodeType.data,
    position: const Offset(500, 430),
    text: "Escribir contador",
    metadata: {'isOutput': true},
  );

  // Cuerpo del ciclo: Incrementar contador
  final incrementNode = DiagramNode(
    id: "process_${baseId}_7",
    type: NodeType.process,
    position: const Offset(500, 540),
    text: "contador = contador + 1",
    metadata: {'processType': 'increment'},
  );

  // Después del ciclo: mensaje de fin
  final outputFinNode = DiagramNode(
    id: "output_${baseId}_8",
    type: NodeType.data,
    position: const Offset(280, 640),
    text: "Escribir \"Fin del conteo\"",
    metadata: {'isOutput': true, 'outputType': 'string'},
  );

  // Nodo final
  final endNode = DiagramNode(
    id: "end_${baseId}_9",
    type: NodeType.terminal,
    position: const Offset(280, 740),
    text: "Fin",
  );

  final nodes = [
    commentNode,
    startNode,
    declareVarsNode,
    inputNode,
    initNode,
    whileDecisionNode,
    outputContadorNode,
    incrementNode,
    outputFinNode,
    endNode
  ];

  final connections = [
    // Secuencia inicial
    Connection(source: startNode, target: declareVarsNode, label: ""),
    Connection(source: declareVarsNode, target: inputNode, label: ""),
    Connection(source: inputNode, target: initNode, label: ""),
    Connection(source: initNode, target: whileDecisionNode, label: ""),
    // Rama "Sí" - entra al cuerpo del ciclo
    Connection(
        source: whileDecisionNode, target: outputContadorNode, label: "Sí"),
    Connection(source: outputContadorNode, target: incrementNode, label: ""),
    // Loop back - regresa a la decisión del while
    Connection(
        source: incrementNode,
        target: whileDecisionNode,
        label: "",
        isLoopBack: true),
    // Rama "No" - sale del ciclo
    Connection(source: whileDecisionNode, target: outputFinNode, label: "No"),
    Connection(source: outputFinNode, target: endNode, label: ""),
  ];

  return SavedDiagram(
    name: "09. Contador While",
    description:
        "UNIDAD I - Nivel Bucles: Bucle while con símbolo de decisión (rombo) según ISO 5807",
    createdAt: now,
    updatedAt: now,
    nodes: nodes,
    connections: connections,
    isTemplate: true,
  );
}

/// P10: Validación de Entrada (Do-While)
/// Estructura correcta de do-while según diagrama estándar:
/// Entrada -> Cuerpo (proceso) -> Condición (decisión) -> True: loop back al cuerpo, False: sale
Future<SavedDiagram> createValidacionDoWhileTemplate() async {
  final now = DateTime.now();
  final baseId = now.millisecondsSinceEpoch;

  final commentNode = DiagramNode(
    id: "comment_${baseId}_0",
    type: NodeType.comment,
    position: const Offset(500, 50),
    text:
        "/* Valida entrada de número positivo.\nConcepto: Bucle do-while (post-condición) */",
  );

  final startNode = DiagramNode(
    id: "start_${baseId}_1",
    type: NodeType.terminal,
    position: const Offset(280, 50),
    text: "Inicio",
  );

  // Nodo para mostrar el prompt (reemplaza la declaración)
  final promptNode = DiagramNode(
    id: "output_${baseId}_2",
    type: NodeType.data,
    position: const Offset(280, 140),
    text: "Mostrar \"Ingresar numero:\"",
    metadata: {'isOutput': true, 'outputType': 'string'},
  );

  // Cuerpo del do-while: Pedir entrada (este nodo se ejecuta primero en el bucle)
  final bodyNode = DiagramNode(
    id: "input_${baseId}_3",
    type: NodeType.data,
    position: const Offset(280, 240),
    text: "Leer numero",
    metadata: {
      'structureType': 'loop',
      'loopType': 'do-while',
      'role': 'loop-body',
      'isOutput': false,
      'inputType': 'int',
      'varName': 'numero'
    },
  );

  // Condición del do-while (se evalúa después del cuerpo)
  final conditionNode = DiagramNode(
    id: "decision_${baseId}_4",
    type: NodeType.decision,
    position: const Offset(280, 380),
    text: "numero <= 0",
    metadata: {
      'structureType': 'loop',
      'loopType': 'do-while',
      'role': 'loop-condition',
      'condition': 'numero <= 0'
    },
  );

  final outputSuccessNode = DiagramNode(
    id: "output_${baseId}_5",
    type: NodeType.data,
    position: const Offset(280, 520),
    text: "Escribir \"Número válido:\", numero",
    metadata: {'isOutput': true},
  );

  final endNode = DiagramNode(
    id: "end_${baseId}_6",
    type: NodeType.terminal,
    position: const Offset(280, 620),
    text: "Fin",
  );

  final nodes = [
    commentNode,
    startNode,
    promptNode,
    bodyNode,
    conditionNode,
    outputSuccessNode,
    endNode
  ];

  final connections = [
    Connection(source: startNode, target: promptNode, label: ""),
    Connection(source: promptNode, target: bodyNode, label: ""),
    Connection(source: bodyNode, target: conditionNode, label: ""),
    // Verdadero: la condición se cumple, repetir (loop back al cuerpo)
    Connection(
        source: conditionNode, target: bodyNode, label: "", isLoopBack: true),
    // Falso: la condición no se cumple, salir del bucle
    Connection(source: conditionNode, target: outputSuccessNode, label: "No"),
    Connection(source: outputSuccessNode, target: endNode, label: ""),
  ];

  return SavedDiagram(
    name: "10. Validación de Entrada (Do-While)",
    description:
        "UNIDAD I - Nivel Bucles: Bucle do-while para validar entrada de datos",
    createdAt: now,
    updatedAt: now,
    nodes: nodes,
    connections: connections,
    isTemplate: true,
  );
}

/// P11: Tabla de Multiplicar (For)
Future<SavedDiagram> createTablaMultiplicarForTemplate() async {
  final now = DateTime.now();
  final baseId = now.millisecondsSinceEpoch;

  final commentNode = DiagramNode(
    id: "comment_${baseId}_0",
    type: NodeType.comment,
    position: const Offset(500, 50),
    text:
        "/* Genera la tabla de multiplicar del 1 al 10.\nConcepto: Bucle for controlado */",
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
    text: "int numero, resultado, i",
    metadata: {
      'processType': 'declaration',
      'varType': 'int',
      'varNames': ['numero', 'resultado', 'i']
    },
  );

  final inputNode = DiagramNode(
    id: "input_${baseId}_3",
    type: NodeType.data,
    position: const Offset(280, 230),
    text: "Leer numero",
    metadata: {'isOutput': false, 'inputType': 'int', 'varName': 'numero'},
  );

  final forNode = DiagramNode(
    id: "loop_${baseId}_4",
    type: NodeType.preparation,
    position: const Offset(280, 340),
    text: "for (i = 1; i <= 10; i++)",
    metadata: {
      'loopType': 'for',
      'forInit': 'int i = 1',
      'forCondition': 'i <= 10',
      'forIncrement': 'i++',
    },
  );

  final processNode = DiagramNode(
    id: "process_${baseId}_5",
    type: NodeType.process,
    position: const Offset(500, 340),
    text: "resultado = numero * i",
    metadata: {'processType': 'arithmetic', 'operator': '*'},
  );

  final outputNode = DiagramNode(
    id: "output_${baseId}_6",
    type: NodeType.data,
    position: const Offset(500, 450),
    text: "Escribir numero, \"x\", i, \"=\", resultado",
    metadata: {'isOutput': true},
  );

  final outputFinNode = DiagramNode(
    id: "output_${baseId}_7",
    type: NodeType.data,
    position: const Offset(280, 560),
    text: "Escribir \"Tabla completada\"",
    metadata: {'isOutput': true, 'outputType': 'string'},
  );

  final endNode = DiagramNode(
    id: "end_${baseId}_8",
    type: NodeType.terminal,
    position: const Offset(280, 660),
    text: "Fin",
  );

  final nodes = [
    commentNode,
    startNode,
    declareVarsNode,
    inputNode,
    forNode,
    processNode,
    outputNode,
    outputFinNode,
    endNode
  ];

  final connections = [
    Connection(source: startNode, target: declareVarsNode, label: ""),
    Connection(source: declareVarsNode, target: inputNode, label: ""),
    Connection(source: inputNode, target: forNode, label: ""),
    Connection(source: forNode, target: processNode, label: "Verdadero"),
    Connection(source: processNode, target: outputNode, label: ""),
    Connection(
        source: outputNode, target: forNode, label: "", isLoopBack: true),
    Connection(source: forNode, target: outputFinNode, label: "Falso"),
    Connection(source: outputFinNode, target: endNode, label: ""),
  ];

  return SavedDiagram(
    name: "11. Tabla de Multiplicar (For)",
    description:
        "UNIDAD I - Nivel Bucles: Bucle for para generar tabla de multiplicar",
    createdAt: now,
    updatedAt: now,
    nodes: nodes,
    connections: connections,
    isTemplate: true,
  );
}

/// P12: Factorial Iterativo
Future<SavedDiagram> createFactorialIterativoTemplate() async {
  final now = DateTime.now();
  final baseId = now.millisecondsSinceEpoch;

  final commentNode = DiagramNode(
    id: "comment_${baseId}_0",
    type: NodeType.comment,
    position: const Offset(500, 50),
    text:
        "/* Calcula el factorial de N usando un acumulador.\nConcepto: Acumulador en bucle for */",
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
    text: "int n, factorial, i",
    metadata: {
      'processType': 'declaration',
      'varType': 'int',
      'varNames': ['n', 'factorial', 'i']
    },
  );

  final inputNode = DiagramNode(
    id: "input_${baseId}_3",
    type: NodeType.data,
    position: const Offset(280, 230),
    text: "Leer n",
    metadata: {'isOutput': false, 'inputType': 'int', 'varName': 'n'},
  );

  final initNode = DiagramNode(
    id: "process_${baseId}_4",
    type: NodeType.process,
    position: const Offset(280, 320),
    text: "factorial = 1",
    metadata: {
      'processType': 'assignment',
      'varName': 'factorial',
      'value': '1'
    },
  );

  final forNode = DiagramNode(
    id: "loop_${baseId}_5",
    type: NodeType.preparation,
    position: const Offset(280, 430),
    text: "for (i = 1; i <= n; i++)",
    metadata: {
      'loopType': 'for',
      'forInit': 'int i = 1',
      'forCondition': 'i <= n',
      'forIncrement': 'i++',
    },
  );

  final processNode = DiagramNode(
    id: "process_${baseId}_6",
    type: NodeType.process,
    position: const Offset(500, 430),
    text: "factorial = factorial * i",
    metadata: {'processType': 'arithmetic', 'operator': '*'},
  );

  final outputNode = DiagramNode(
    id: "output_${baseId}_7",
    type: NodeType.data,
    position: const Offset(280, 560),
    text: "Escribir \"Factorial:\", factorial",
    metadata: {'isOutput': true},
  );

  final endNode = DiagramNode(
    id: "end_${baseId}_8",
    type: NodeType.terminal,
    position: const Offset(280, 660),
    text: "Fin",
  );

  final nodes = [
    commentNode,
    startNode,
    declareVarsNode,
    inputNode,
    initNode,
    forNode,
    processNode,
    outputNode,
    endNode
  ];

  final connections = [
    Connection(source: startNode, target: declareVarsNode, label: ""),
    Connection(source: declareVarsNode, target: inputNode, label: ""),
    Connection(source: inputNode, target: initNode, label: ""),
    Connection(source: initNode, target: forNode, label: ""),
    Connection(source: forNode, target: processNode, label: "Verdadero"),
    Connection(
        source: processNode, target: forNode, label: "", isLoopBack: true),
    Connection(source: forNode, target: outputNode, label: "Falso"),
    Connection(source: outputNode, target: endNode, label: ""),
  ];

  return SavedDiagram(
    name: "12. Factorial Iterativo",
    description:
        "UNIDAD I - Nivel Bucles: Cálculo de factorial usando acumulador",
    createdAt: now,
    updatedAt: now,
    nodes: nodes,
    connections: connections,
    isTemplate: true,
  );
}
