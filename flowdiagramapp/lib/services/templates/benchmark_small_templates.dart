part of '../template_definitions.dart';

// BENCHMARK: plantillas de medición de rendimiento de 10, 25 y 50 nodos.

// ============================================================
// BENCHMARK - PLANTILLAS DE MEDICIÓN DE RENDIMIENTO
// ============================================================

/// BM-10: Benchmark 10 nodos - Búsqueda Binaria simplificada
/// Nodos totales: 10 (1 comment + 1 start + 3 process + 1 data input + 3 decision + 1 end)
Future<SavedDiagram> createBenchmark10Template() async {
  final now = DateTime.now();
  final baseId = now.millisecondsSinceEpoch;

  // Nodo 1: comment
  final n1 = DiagramNode(
    id: 'bm10_comment_${baseId}_1',
    type: NodeType.comment,
    position: const Offset(450, 40),
    text:
        '/* BENCHMARK 10 NODOS\nBúsqueda Binaria (iteración única)\nNodos: 10 */',
  );
  // Nodo 2: start
  final n2 = DiagramNode(
    id: 'bm10_start_${baseId}_2',
    type: NodeType.terminal,
    position: const Offset(250, 40),
    text: 'Inicio',
  );
  // Nodo 3: declarar variables
  final n3 = DiagramNode(
    id: 'bm10_proc_${baseId}_3',
    type: NodeType.process,
    position: const Offset(250, 140),
    text: 'int arr[10] = {3, 8, 12, 19, 25, 31, 44, 58, 67, 90}\n'
        'int bajo, alto, medio, objetivo',
    metadata: {'processType': 'declaration'},
  );
  // Nodo 4: inicializar índices
  final n4 = DiagramNode(
    id: 'bm10_proc_${baseId}_4',
    type: NodeType.process,
    position: const Offset(250, 240),
    text: 'bajo = 0\nalto = 9',
    metadata: {'processType': 'initialization'},
  );
  // Nodo 5: leer objetivo
  final n5 = DiagramNode(
    id: 'bm10_data_${baseId}_5',
    type: NodeType.data,
    position: const Offset(250, 340),
    text: 'Leer objetivo',
    metadata: {'isOutput': false},
  );
  // Nodo 6: calcular medio
  final n6 = DiagramNode(
    id: 'bm10_proc_${baseId}_6',
    type: NodeType.process,
    position: const Offset(250, 440),
    text: 'medio = (bajo + alto) / 2',
    metadata: {'processType': 'arithmetic'},
  );
  // Nodo 7: decisión arr[medio] == objetivo
  final n7 = DiagramNode(
    id: 'bm10_dec_${baseId}_7',
    type: NodeType.decision,
    position: const Offset(250, 550),
    text: 'arr[medio] == objetivo',
  );
  // Nodo 8: encontrado
  final n8 = DiagramNode(
    id: 'bm10_data_${baseId}_8',
    type: NodeType.data,
    position: const Offset(460, 680),
    text: 'Escribir "Encontrado en:", medio',
    metadata: {'isOutput': true},
  );
  // Nodo 9: decisión arr[medio] < objetivo
  final n9 = DiagramNode(
    id: 'bm10_dec_${baseId}_9',
    type: NodeType.decision,
    position: const Offset(60, 680),
    text: 'arr[medio] < objetivo',
  );
  // Nodo 10: end
  final n10 = DiagramNode(
    id: 'bm10_end_${baseId}_10',
    type: NodeType.terminal,
    position: const Offset(250, 820),
    text: 'Fin',
  );

  final nodes = [n1, n2, n3, n4, n5, n6, n7, n8, n9, n10];
  final connections = [
    Connection(source: n2, target: n3, label: ''),
    Connection(source: n3, target: n4, label: ''),
    Connection(source: n4, target: n5, label: ''),
    Connection(source: n5, target: n6, label: ''),
    Connection(source: n6, target: n7, label: ''),
    Connection(source: n7, target: n8, label: 'Sí'),
    Connection(source: n7, target: n9, label: 'No'),
    Connection(source: n8, target: n10, label: ''),
    Connection(source: n9, target: n10, label: ''),
  ];

  return SavedDiagram(
    name: 'BM-10. Benchmark 10 Nodos',
    description:
        'BENCHMARK: Búsqueda Binaria simplificada. 10 nodos exactos para medición de rendimiento.',
    createdAt: now,
    updatedAt: now,
    nodes: nodes,
    connections: connections,
    isTemplate: true,
  );
}

/// BM-25: Benchmark 25 nodos - Verificación de número primo
/// Nodos totales: 25
Future<SavedDiagram> createBenchmark25Template() async {
  final now = DateTime.now();
  final baseId = now.millisecondsSinceEpoch;

  // Nodo 1
  final n1 = DiagramNode(
    id: 'bm25_comment_${baseId}_1',
    type: NodeType.comment,
    position: const Offset(520, 40),
    text: '/* BENCHMARK 25 NODOS\nVerificación de Número Primo\nNodos: 25 */',
  );
  // Nodo 2
  final n2 = DiagramNode(
    id: 'bm25_start_${baseId}_2',
    type: NodeType.terminal,
    position: const Offset(280, 40),
    text: 'Inicio',
  );
  // Nodo 3 - Declaración de TODAS las variables del programa (una sola línea)
  final n3 = DiagramNode(
    id: 'bm25_proc_${baseId}_3',
    type: NodeType.process,
    position: const Offset(280, 130),
    text:
        'int n, i, esPrimo, contadorPrimos, sumaTotal, digitos, raizCuadrada, logaritmo, categoria',
    metadata: {'processType': 'declaration'},
  );
  // Nodo 4
  final n4 = DiagramNode(
    id: 'bm25_data_${baseId}_4',
    type: NodeType.data,
    position: const Offset(280, 220),
    text: 'Leer n',
    metadata: {'isOutput': false},
  );
  // Nodo 5
  final n5 = DiagramNode(
    id: 'bm25_dec_${baseId}_5',
    type: NodeType.decision,
    position: const Offset(280, 320),
    text: 'n <= 1',
  );
  // Nodo 6
  final n6 = DiagramNode(
    id: 'bm25_data_${baseId}_6',
    type: NodeType.data,
    position: const Offset(480, 320),
    text: 'Escribir "No es primo"',
    metadata: {'isOutput': true},
  );
  // Nodo 7 - Inicializar contadores junto con esPrimo e i
  final n7 = DiagramNode(
    id: 'bm25_proc_${baseId}_7',
    type: NodeType.process,
    position: const Offset(280, 440),
    text: 'esPrimo = 1\ni = 2\ncontadorPrimos = 0\nsumaTotal = 0',
    metadata: {'processType': 'initialization'},
  );
  // Nodo 8 - prep (hexágono for)
  final n8 = DiagramNode(
    id: 'bm25_prep_${baseId}_8',
    type: NodeType.preparation,
    position: const Offset(280, 540),
    text: 'i = 2; i < n; i++',
  );
  // Nodo 9
  final n9 = DiagramNode(
    id: 'bm25_dec_${baseId}_9',
    type: NodeType.decision,
    position: const Offset(280, 650),
    text: 'n % i == 0',
  );
  // Nodo 10
  final n10 = DiagramNode(
    id: 'bm25_proc_${baseId}_10',
    type: NodeType.process,
    position: const Offset(480, 650),
    text: 'esPrimo = 0',
    metadata: {'processType': 'assignment'},
  );
  // Nodo 11
  final n11 = DiagramNode(
    id: 'bm25_dec_${baseId}_11',
    type: NodeType.decision,
    position: const Offset(280, 780),
    text: 'esPrimo == 1',
  );
  // Nodo 12
  final n12 = DiagramNode(
    id: 'bm25_data_${baseId}_12',
    type: NodeType.data,
    position: const Offset(480, 780),
    text: 'Escribir n, "es primo"',
    metadata: {'isOutput': true},
  );
  // Nodo 13
  final n13 = DiagramNode(
    id: 'bm25_data_${baseId}_13',
    type: NodeType.data,
    position: const Offset(80, 780),
    text: 'Escribir n, "no es primo"',
    metadata: {'isOutput': true},
  );
  // Nodos 14-24: proceso de validación de múltiples entradas (secuencia de pasos)
  final n14 = DiagramNode(
    id: 'bm25_proc_${baseId}_14',
    type: NodeType.process,
    position: const Offset(280, 900),
    text: 'contadorPrimos++',
    metadata: {'processType': 'arithmetic'},
  );
  // Nodo 15 - Salida que LEE sumaTotal (evita warning "declarada pero no usada")
  final n15 = DiagramNode(
    id: 'bm25_data_${baseId}_15',
    type: NodeType.data,
    position: const Offset(280, 980),
    text: 'Escribir "Suma acumulada:", sumaTotal',
    metadata: {'isOutput': true},
  );
  final n16 = DiagramNode(
    id: 'bm25_dec_${baseId}_16',
    type: NodeType.decision,
    position: const Offset(280, 1060),
    text: 'n > 100',
  );
  final n17 = DiagramNode(
    id: 'bm25_data_${baseId}_17',
    type: NodeType.data,
    position: const Offset(480, 1060),
    text: 'Escribir "Primo grande"',
    metadata: {'isOutput': true},
  );
  final n18 = DiagramNode(
    id: 'bm25_proc_${baseId}_18',
    type: NodeType.process,
    position: const Offset(280, 1160),
    text: 'categoria = 0',
    metadata: {'processType': 'assignment'},
  );
  final n19 = DiagramNode(
    id: 'bm25_proc_${baseId}_19',
    type: NodeType.process,
    position: const Offset(280, 1240),
    text: 'digitos = n / 10 + 1',
    metadata: {'processType': 'arithmetic'},
  );
  final n20 = DiagramNode(
    id: 'bm25_proc_${baseId}_20',
    type: NodeType.process,
    position: const Offset(280, 1320),
    text: 'raizCuadrada = sqrt(n)',
    metadata: {'processType': 'arithmetic'},
  );
  final n21 = DiagramNode(
    id: 'bm25_data_${baseId}_21',
    type: NodeType.data,
    position: const Offset(280, 1400),
    text: 'Escribir "Raiz:", raizCuadrada',
    metadata: {'isOutput': true},
  );
  final n22 = DiagramNode(
    id: 'bm25_proc_${baseId}_22',
    type: NodeType.process,
    position: const Offset(280, 1480),
    text: 'logaritmo = log2(n)',
    metadata: {'processType': 'arithmetic'},
  );
  final n23 = DiagramNode(
    id: 'bm25_data_${baseId}_23',
    type: NodeType.data,
    position: const Offset(280, 1560),
    text: 'Escribir "Log2:", logaritmo',
    metadata: {'isOutput': true},
  );
  final n24 = DiagramNode(
    id: 'bm25_data_${baseId}_24',
    type: NodeType.data,
    position: const Offset(280, 1640),
    text: 'Escribir "Digitos:", digitos, "Categoria:", categoria',
    metadata: {'isOutput': true},
  );
  // Nodo 25
  final n25 = DiagramNode(
    id: 'bm25_end_${baseId}_25',
    type: NodeType.terminal,
    position: const Offset(280, 1740),
    text: 'Fin',
  );

  final nodes = [
    n1,
    n2,
    n3,
    n4,
    n5,
    n6,
    n7,
    n8,
    n9,
    n10,
    n11,
    n12,
    n13,
    n14,
    n15,
    n16,
    n17,
    n18,
    n19,
    n20,
    n21,
    n22,
    n23,
    n24,
    n25,
  ];
  final connections = [
    Connection(source: n2, target: n3, label: ''),
    Connection(source: n3, target: n4, label: ''),
    Connection(source: n4, target: n5, label: ''),
    Connection(source: n5, target: n6, label: 'Sí'),
    Connection(source: n5, target: n7, label: 'No'),
    Connection(source: n6, target: n25, label: ''),
    Connection(source: n7, target: n8, label: ''),
    Connection(source: n8, target: n9, label: 'Verdadero'),
    Connection(source: n9, target: n10, label: 'Sí'),
    Connection(source: n9, target: n8, label: 'No', isLoopBack: true),
    Connection(source: n10, target: n8, label: '', isLoopBack: true),
    Connection(source: n8, target: n11, label: 'Falso'),
    Connection(source: n11, target: n12, label: 'Sí'),
    Connection(source: n11, target: n13, label: 'No'),
    Connection(source: n12, target: n14, label: ''),
    Connection(source: n13, target: n14, label: ''),
    Connection(source: n14, target: n15, label: ''),
    Connection(source: n15, target: n16, label: ''),
    Connection(source: n16, target: n17, label: 'Sí'),
    Connection(source: n16, target: n18, label: 'No'),
    Connection(source: n17, target: n19, label: ''),
    Connection(source: n18, target: n19, label: ''),
    Connection(source: n19, target: n20, label: ''),
    Connection(source: n20, target: n21, label: ''),
    Connection(source: n21, target: n22, label: ''),
    Connection(source: n22, target: n23, label: ''),
    Connection(source: n23, target: n24, label: ''),
    Connection(source: n24, target: n25, label: ''),
  ];

  return SavedDiagram(
    name: 'BM-25. Benchmark 25 Nodos',
    description:
        'BENCHMARK: Verificación de Número Primo con análisis extendido. 25 nodos exactos para medición de rendimiento.',
    createdAt: now,
    updatedAt: now,
    nodes: nodes,
    connections: connections,
    isTemplate: true,
  );
}

/// BM-50: Benchmark 50 nodos - Ordenamiento Burbuja con estadísticas
/// Nodos totales: 50
Future<SavedDiagram> createBenchmark50Template() async {
  final now = DateTime.now();
  final baseId = now.millisecondsSinceEpoch;

  final nodes = <DiagramNode>[];
  final connections = <Connection>[];

  // ---- Sección 1: Encabezado (nodos 1-3) ----
  final n1 = DiagramNode(
    id: 'bm50_${baseId}_1',
    type: NodeType.comment,
    position: const Offset(560, 40),
    text:
        '/* BENCHMARK 50 NODOS\nOrdenamiento Burbuja + Estadísticas\nNodos: 50 */',
  );
  final n2 = DiagramNode(
    id: 'bm50_${baseId}_2',
    type: NodeType.terminal,
    position: const Offset(280, 40),
    text: 'Inicio',
  );
  final n3 = DiagramNode(
    id: 'bm50_${baseId}_3',
    type: NodeType.process,
    position: const Offset(280, 130),
    text:
        'int arr[20], n, i, j, temp, suma, min, max, rango, intercambios, mediana, eficiencia, varianza, desviacion, promedio',
    metadata: {'processType': 'declaration'},
  );
  nodes.addAll([n1, n2, n3]);

  // ---- Sección 2: Lectura de datos (nodos 4-7) ----
  final n4 = DiagramNode(
    id: 'bm50_${baseId}_4',
    type: NodeType.data,
    position: const Offset(280, 230),
    text: 'Leer n',
    metadata: {'isOutput': false},
  );
  final n5 = DiagramNode(
    id: 'bm50_${baseId}_5',
    type: NodeType.decision,
    position: const Offset(280, 320),
    text: 'n >= 1 && n <= 20',
  );
  final n6 = DiagramNode(
    id: 'bm50_${baseId}_6',
    type: NodeType.data,
    position: const Offset(500, 320),
    text: 'Escribir "Error: tamaño inválido"',
    metadata: {'isOutput': true},
  );
  final n7 = DiagramNode(
    id: 'bm50_${baseId}_7',
    type: NodeType.preparation,
    position: const Offset(280, 430),
    text: 'i = 0; i < n; i++',
  );
  nodes.addAll([n4, n5, n6, n7]);

  // ---- Sección 3: Lectura arreglo (nodos 8-10) ----
  final n8 = DiagramNode(
    id: 'bm50_${baseId}_8',
    type: NodeType.data,
    position: const Offset(280, 530),
    text: 'Leer arr[i]',
    metadata: {'isOutput': false},
  );
  final n9 = DiagramNode(
    id: 'bm50_${baseId}_9',
    type: NodeType.process,
    position: const Offset(280, 620),
    text: 'suma += arr[i]',
    metadata: {'processType': 'arithmetic'},
  );
  final n10 = DiagramNode(
    id: 'bm50_${baseId}_10',
    type: NodeType.process,
    position: const Offset(280, 710),
    text: 'suma = 0\nmin = arr[0]\nmax = arr[0]\nintercambios = 0',
    metadata: {'processType': 'initialization'},
  );
  nodes.addAll([n8, n9, n10]);

  // ---- Sección 4: Búsqueda de min/max (nodos 11-20) ----
  final n11 = DiagramNode(
    id: 'bm50_${baseId}_11',
    type: NodeType.preparation,
    position: const Offset(280, 800),
    text: 'i = 1; i < n; i++',
  );
  final n12 = DiagramNode(
    id: 'bm50_${baseId}_12',
    type: NodeType.decision,
    position: const Offset(280, 900),
    text: 'arr[i] < min',
  );
  final n13 = DiagramNode(
    id: 'bm50_${baseId}_13',
    type: NodeType.process,
    position: const Offset(480, 900),
    text: 'min = arr[i]',
    metadata: {'processType': 'assignment'},
  );
  final n14 = DiagramNode(
    id: 'bm50_${baseId}_14',
    type: NodeType.decision,
    position: const Offset(280, 1010),
    text: 'arr[i] > max',
  );
  final n15 = DiagramNode(
    id: 'bm50_${baseId}_15',
    type: NodeType.process,
    position: const Offset(480, 1010),
    text: 'max = arr[i]',
    metadata: {'processType': 'assignment'},
  );
  final n16 = DiagramNode(
    id: 'bm50_${baseId}_16',
    type: NodeType.process,
    position: const Offset(280, 1120),
    text: 'promedio = suma / n',
    metadata: {'processType': 'arithmetic'},
  );
  final n17 = DiagramNode(
    id: 'bm50_${baseId}_17',
    type: NodeType.data,
    position: const Offset(280, 1210),
    text: 'Escribir "Suma:", suma, "Min:", min, "Max:", max',
    metadata: {'isOutput': true},
  );
  final n18 = DiagramNode(
    id: 'bm50_${baseId}_18',
    type: NodeType.data,
    position: const Offset(280, 1300),
    text: 'Escribir "Promedio:", promedio',
    metadata: {'isOutput': true},
  );
  final n19 = DiagramNode(
    id: 'bm50_${baseId}_19',
    type: NodeType.process,
    position: const Offset(280, 1390),
    text: 'rango = max - min',
    metadata: {'processType': 'arithmetic'},
  );
  final n20 = DiagramNode(
    id: 'bm50_${baseId}_20',
    type: NodeType.data,
    position: const Offset(280, 1480),
    text: 'Escribir "Rango:", rango',
    metadata: {'isOutput': true},
  );
  nodes.addAll([n11, n12, n13, n14, n15, n16, n17, n18, n19, n20]);

  // ---- Sección 5: Ordenamiento Burbuja (nodos 21-35) ----
  final n21 = DiagramNode(
    id: 'bm50_${baseId}_21',
    type: NodeType.preparation,
    position: const Offset(280, 1570),
    text: 'i = 0; i < n-1; i++',
  );
  final n22 = DiagramNode(
    id: 'bm50_${baseId}_22',
    type: NodeType.preparation,
    position: const Offset(280, 1660),
    text: 'j = 0; j < n-i-1; j++',
  );
  final n23 = DiagramNode(
    id: 'bm50_${baseId}_23',
    type: NodeType.decision,
    position: const Offset(280, 1760),
    text: 'arr[j] > arr[j+1]',
  );
  final n24 = DiagramNode(
    id: 'bm50_${baseId}_24',
    type: NodeType.process,
    position: const Offset(480, 1760),
    text: 'temp = arr[j]',
    metadata: {'processType': 'assignment'},
  );
  final n25 = DiagramNode(
    id: 'bm50_${baseId}_25',
    type: NodeType.process,
    position: const Offset(480, 1850),
    text: 'arr[j] = arr[j+1]',
    metadata: {'processType': 'assignment'},
  );
  final n26 = DiagramNode(
    id: 'bm50_${baseId}_26',
    type: NodeType.process,
    position: const Offset(480, 1940),
    text: 'arr[j+1] = temp',
    metadata: {'processType': 'assignment'},
  );
  final n27 = DiagramNode(
    id: 'bm50_${baseId}_27',
    type: NodeType.process,
    position: const Offset(280, 2030),
    text: 'intercambios++',
    metadata: {'processType': 'arithmetic'},
  );
  final n28 = DiagramNode(
    id: 'bm50_${baseId}_28',
    type: NodeType.data,
    position: const Offset(280, 2120),
    text: 'Escribir "Arreglo ordenado:"',
    metadata: {'isOutput': true},
  );
  final n29 = DiagramNode(
    id: 'bm50_${baseId}_29',
    type: NodeType.preparation,
    position: const Offset(280, 2210),
    text: 'i = 0; i < n; i++',
  );
  final n30 = DiagramNode(
    id: 'bm50_${baseId}_30',
    type: NodeType.data,
    position: const Offset(280, 2310),
    text: 'Escribir arr[i]',
    metadata: {'isOutput': true},
  );
  final n31 = DiagramNode(
    id: 'bm50_${baseId}_31',
    type: NodeType.data,
    position: const Offset(280, 2400),
    text: 'Escribir "Intercambios:", intercambios',
    metadata: {'isOutput': true},
  );
  final n32 = DiagramNode(
    id: 'bm50_${baseId}_32',
    type: NodeType.process,
    position: const Offset(280, 2490),
    text: 'eficiencia = (n * n - intercambios) * 100 / (n * n)',
    metadata: {'processType': 'arithmetic'},
  );
  final n33 = DiagramNode(
    id: 'bm50_${baseId}_33',
    type: NodeType.data,
    position: const Offset(280, 2580),
    text: 'Escribir "Eficiencia:", eficiencia, "%"',
    metadata: {'isOutput': true},
  );
  final n34 = DiagramNode(
    id: 'bm50_${baseId}_34',
    type: NodeType.decision,
    position: const Offset(280, 2670),
    text: 'eficiencia >= 75.0',
  );
  final n35 = DiagramNode(
    id: 'bm50_${baseId}_35',
    type: NodeType.data,
    position: const Offset(480, 2670),
    text: 'Escribir "Resultado: Eficiente"',
    metadata: {'isOutput': true},
  );
  nodes.addAll([
    n21,
    n22,
    n23,
    n24,
    n25,
    n26,
    n27,
    n28,
    n29,
    n30,
    n31,
    n32,
    n33,
    n34,
    n35
  ]);

  // ---- Sección 6: Análisis final (nodos 36-50) ----
  final n36 = DiagramNode(
    id: 'bm50_${baseId}_36',
    type: NodeType.data,
    position: const Offset(80, 2670),
    text: 'Escribir "Resultado: Mejorable"',
    metadata: {'isOutput': true},
  );
  final n37 = DiagramNode(
    id: 'bm50_${baseId}_37',
    type: NodeType.process,
    position: const Offset(280, 2780),
    text: 'mediana = arr[n/2]',
    metadata: {'processType': 'assignment'},
  );
  final n38 = DiagramNode(
    id: 'bm50_${baseId}_38',
    type: NodeType.data,
    position: const Offset(280, 2870),
    text: 'Escribir "Mediana:", mediana',
    metadata: {'isOutput': true},
  );
  final n39 = DiagramNode(
    id: 'bm50_${baseId}_39',
    type: NodeType.process,
    position: const Offset(280, 2960),
    text: 'varianza = 0.0',
    metadata: {'processType': 'initialization'},
  );
  final n40 = DiagramNode(
    id: 'bm50_${baseId}_40',
    type: NodeType.preparation,
    position: const Offset(280, 3050),
    text: 'i = 0; i < n; i++',
  );
  final n41 = DiagramNode(
    id: 'bm50_${baseId}_41',
    type: NodeType.process,
    position: const Offset(280, 3150),
    text: 'varianza = varianza + (arr[i] - promedio) * (arr[i] - promedio)',
    metadata: {'processType': 'arithmetic'},
  );
  final n42 = DiagramNode(
    id: 'bm50_${baseId}_42',
    type: NodeType.process,
    position: const Offset(280, 3240),
    text: 'varianza = varianza / n',
    metadata: {'processType': 'arithmetic'},
  );
  final n43 = DiagramNode(
    id: 'bm50_${baseId}_43',
    type: NodeType.process,
    position: const Offset(280, 3330),
    text: 'desviacion = varianza / n',
    metadata: {'processType': 'arithmetic'},
  );
  final n44 = DiagramNode(
    id: 'bm50_${baseId}_44',
    type: NodeType.data,
    position: const Offset(280, 3420),
    text: 'Escribir "Varianza:", varianza',
    metadata: {'isOutput': true},
  );
  final n45 = DiagramNode(
    id: 'bm50_${baseId}_45',
    type: NodeType.data,
    position: const Offset(280, 3510),
    text: 'Escribir "Desviacion:", desviacion',
    metadata: {'isOutput': true},
  );
  final n46 = DiagramNode(
    id: 'bm50_${baseId}_46',
    type: NodeType.decision,
    position: const Offset(280, 3600),
    text: 'desviacion < promedio * 0.1',
  );
  final n47 = DiagramNode(
    id: 'bm50_${baseId}_47',
    type: NodeType.data,
    position: const Offset(480, 3600),
    text: 'Escribir "Datos homogéneos"',
    metadata: {'isOutput': true},
  );
  final n48 = DiagramNode(
    id: 'bm50_${baseId}_48',
    type: NodeType.data,
    position: const Offset(80, 3600),
    text: 'Escribir "Datos heterogéneos"',
    metadata: {'isOutput': true},
  );
  final n49 = DiagramNode(
    id: 'bm50_${baseId}_49',
    type: NodeType.data,
    position: const Offset(280, 3710),
    text: 'Escribir "--- Análisis completo ---"',
    metadata: {'isOutput': true},
  );
  final n50 = DiagramNode(
    id: 'bm50_${baseId}_50',
    type: NodeType.terminal,
    position: const Offset(280, 3800),
    text: 'Fin',
  );
  nodes.addAll([
    n36,
    n37,
    n38,
    n39,
    n40,
    n41,
    n42,
    n43,
    n44,
    n45,
    n46,
    n47,
    n48,
    n49,
    n50
  ]);

  connections.addAll([
    Connection(source: n2, target: n3, label: ''),
    Connection(source: n3, target: n4, label: ''),
    Connection(source: n4, target: n5, label: ''),
    Connection(source: n5, target: n6, label: 'No'),
    Connection(source: n5, target: n7, label: 'Sí'),
    Connection(source: n6, target: n50, label: ''),
    Connection(source: n7, target: n8, label: 'Verdadero'),
    Connection(source: n8, target: n9, label: ''),
    Connection(source: n9, target: n7, label: '', isLoopBack: true),
    Connection(source: n7, target: n10, label: 'Falso'),
    Connection(source: n10, target: n11, label: ''),
    Connection(source: n11, target: n12, label: 'Verdadero'),
    Connection(source: n12, target: n13, label: 'Sí'),
    Connection(source: n12, target: n14, label: 'No'),
    Connection(source: n13, target: n14, label: ''),
    Connection(source: n14, target: n15, label: 'Sí'),
    Connection(source: n14, target: n11, label: 'No', isLoopBack: true),
    Connection(source: n15, target: n11, label: '', isLoopBack: true),
    Connection(source: n11, target: n16, label: 'Falso'),
    Connection(source: n16, target: n17, label: ''),
    Connection(source: n17, target: n18, label: ''),
    Connection(source: n18, target: n19, label: ''),
    Connection(source: n19, target: n20, label: ''),
    Connection(source: n20, target: n21, label: ''),
    Connection(source: n21, target: n22, label: 'Verdadero'),
    Connection(source: n22, target: n23, label: 'Verdadero'),
    Connection(source: n23, target: n24, label: 'Sí'),
    Connection(source: n23, target: n22, label: 'No', isLoopBack: true),
    Connection(source: n24, target: n25, label: ''),
    Connection(source: n25, target: n26, label: ''),
    Connection(source: n26, target: n27, label: ''),
    Connection(source: n27, target: n22, label: '', isLoopBack: true),
    Connection(source: n22, target: n21, label: 'Falso', isLoopBack: true),
    Connection(source: n21, target: n28, label: 'Falso'),
    Connection(source: n28, target: n29, label: ''),
    Connection(source: n29, target: n30, label: 'Verdadero'),
    Connection(source: n30, target: n29, label: '', isLoopBack: true),
    Connection(source: n29, target: n31, label: 'Falso'),
    Connection(source: n31, target: n32, label: ''),
    Connection(source: n32, target: n33, label: ''),
    Connection(source: n33, target: n34, label: ''),
    Connection(source: n34, target: n35, label: 'Sí'),
    Connection(source: n34, target: n36, label: 'No'),
    Connection(source: n35, target: n37, label: ''),
    Connection(source: n36, target: n37, label: ''),
    Connection(source: n37, target: n38, label: ''),
    Connection(source: n38, target: n39, label: ''),
    Connection(source: n39, target: n40, label: ''),
    Connection(source: n40, target: n41, label: 'Verdadero'),
    Connection(source: n41, target: n40, label: '', isLoopBack: true),
    Connection(source: n40, target: n42, label: 'Falso'),
    Connection(source: n42, target: n43, label: ''),
    Connection(source: n43, target: n44, label: ''),
    Connection(source: n44, target: n45, label: ''),
    Connection(source: n45, target: n46, label: ''),
    Connection(source: n46, target: n47, label: 'Sí'),
    Connection(source: n46, target: n48, label: 'No'),
    Connection(source: n47, target: n49, label: ''),
    Connection(source: n48, target: n49, label: ''),
    Connection(source: n49, target: n50, label: ''),
  ]);

  return SavedDiagram(
    name: 'BM-50. Benchmark 50 Nodos',
    description:
        'BENCHMARK: Ordenamiento Burbuja con estadísticas completas (min, max, promedio, varianza, desviación). 50 nodos exactos.',
    createdAt: now,
    updatedAt: now,
    nodes: nodes,
    connections: connections,
    isTemplate: true,
  );
}
