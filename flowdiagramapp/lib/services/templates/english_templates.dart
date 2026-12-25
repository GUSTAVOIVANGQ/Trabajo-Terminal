part of '../template_translator.dart';

/// Plantillas en inglés.
const _TemplateTranslation _englishTemplates = _TemplateTranslation(
  words: {
    // Funciones
    'Suma': 'Sum',
    // Variables
    'alto': 'high',
    'aprobados': 'passed',
    'bajo': 'low',
    'cantidades': 'quantities',
    'categoria': 'category',
    'clave': 'key',
    'contador': 'counter',
    'contadorPrimos': 'primeCount',
    'desviacion': 'deviation',
    'descuento': 'discount',
    'digitos': 'digits',
    'division': 'quotient',
    'eficiencia': 'efficiency',
    'encontrado': 'found',
    'esPrimo': 'isPrime',
    'impuesto': 'tax',
    'indiceEficiencia': 'efficiencyIndex',
    'intercambios': 'swaps',
    'limite': 'limit',
    'logaritmo': 'logarithm',
    'maxProm': 'maxAvg',
    'mediana': 'median',
    'medio': 'middle',
    'minProm': 'minAvg',
    'modaIdx': 'modeIdx',
    'multiplicacion': 'product',
    'numAlumnos': 'numStudents',
    'numMaterias': 'numSubjects',
    'numero': 'number',
    'objetivo': 'target',
    'opcion': 'option',
    'posicion': 'position',
    'precios': 'prices',
    'productos': 'products',
    'promAlumno': 'studentAvg',
    'promMateria': 'subjectAvg',
    'promedio': 'average',
    'promedioGrupo': 'groupAverage',
    'promedioPrecio': 'averagePrice',
    'raizCuadrada': 'squareRoot',
    'rango': 'range',
    'reprobados': 'failed',
    'resta': 'difference',
    'resultado': 'result',
    'retorno': 'value',
    'suma': 'sum',
    'sumaTotal': 'totalSum',
    'tasaAprobacion': 'passRate',
    'tasaOcupacion': 'occupancyRate',
    'totalFinal': 'finalTotal',
    'valorBuscado': 'searchValue',
    'varianza': 'variance',
  },
  texts: {
    // ── 01. Hola Mundo ──
    '01. Hola Mundo': '01. Hello World',
    'UNIDAD I - Nivel Básico: Primer programa que muestra un mensaje en pantalla usando printf()':
        'UNIT I - Basic Level: First program, showing a message on screen with printf()',
    '/* Programa básico que muestra un mensaje en pantalla.\nConcepto: printf() - salida estándar */':
        '/* Basic program that shows a message on screen.\nConcept: printf() - standard output */',
    'Hola Mundo': 'Hello World',

    // ── 02. Declaración y Tipos de Datos ──
    '02. Declaración y Tipos de Datos': '02. Declaration and Data Types',
    'UNIDAD I - Nivel Básico: Declaración de variables int, float y char con inicialización':
        'UNIT I - Basic Level: Declaring and initializing int, float and char variables',
    '/* Declara variables de tipo int, float y char.\nConcepto: Tipos de datos primitivos en C */':
        '/* Declares int, float and char variables.\nConcept: Primitive data types in C */',

    // ── 03. Calculadora Básica ──
    '03. Calculadora Básica': '03. Basic Calculator',
    'UNIDAD I - Nivel Básico: Operaciones aritméticas (+, -, *, /, %) con dos números':
        'UNIT I - Basic Level: Arithmetic operations (+, -, *, /, %) with two numbers',
    '/* Realiza las 5 operaciones aritméticas básicas.\nConcepto: Operadores +, -, *, /, % */':
        '/* Performs the 5 basic arithmetic operations.\nConcept: Operators +, -, *, /, % */',

    // ── 04. Conversión de Temperatura ──
    '04. Conversión de Temperatura': '04. Temperature Conversion',
    'UNIDAD I - Nivel Básico: Conversión de Celsius a Fahrenheit usando fórmulas matemáticas':
        'UNIT I - Basic Level: Celsius to Fahrenheit conversion using math formulas',
    '/* Convierte temperatura de Celsius a Fahrenheit.\nFórmula: F = (C × 9/5) + 32 */':
        '/* Converts temperature from Celsius to Fahrenheit.\nFormula: F = (C × 9/5) + 32 */',

    // ── 05. Par o Impar ──
    '05. Par o Impar': '05. Even or Odd',
    'UNIDAD I - Nivel Decisiones: Condicional simple if-else con operador módulo':
        'UNIT I - Decisions Level: Simple if-else with the modulo operator',
    '/* Determina si un número es par o impar.\nConcepto: if-else, operador módulo (%) */':
        '/* Checks if a number is even or odd.\nConcept: if-else, modulo operator (%) */',
    'El número es par': 'The number is even',
    'El número es impar': 'The number is odd',

    // ── 06. Mayor de Tres Números ──
    '06. Mayor de Tres Números': '06. Largest of Three Numbers',
    'UNIDAD I - Nivel Decisiones: Uso de if-else anidados para encontrar el mayor':
        'UNIT I - Decisions Level: Nested if-else to find the largest number',
    '/* Encuentra el mayor de tres números.\nConcepto: if-else anidados */':
        '/* Finds the largest of three numbers.\nConcept: Nested if-else */',
    'Mayor: ': 'Largest: ',

    // ── 07. Calculadora con Menú ──
    '07. Calculadora con Menú': '07. Calculator with Menu',
    'UNIDAD I - Nivel Decisiones: Selección múltiple simulando switch-case':
        'UNIT I - Decisions Level: Multiple selection simulating switch-case',
    '/* Calculadora con menú de opciones.\nConcepto: switch-case (if-else múltiple) */':
        '/* Calculator with an options menu.\nConcept: switch-case (multiple if-else) */',
    '1-Suma, 2-Resta, 3-Mult, 4-Div': '1-Add, 2-Subtract, 3-Mult, 4-Div',
    'Opción inválida': 'Invalid option',

    // ── 08. Clasificación de Triángulos ──
    '08. Clasificación de Triángulos': '08. Triangle Classification',
    'UNIDAD I - Nivel Decisiones: Uso de operadores lógicos && y ||':
        'UNIT I - Decisions Level: Using the logical operators && and ||',
    '/* Clasifica un triángulo según sus lados.\nConcepto: Operadores lógicos (&&, ||) */':
        '/* Classifies a triangle by its sides.\nConcept: Logical operators (&&, ||) */',
    'Equilátero': 'Equilateral',
    'Isósceles': 'Isosceles',
    'Escaleno': 'Scalene',

    // ── 09. Contador While ──
    '09. Contador While': '09. While Counter',
    'UNIDAD I - Nivel Bucles: Bucle while con símbolo de decisión (rombo) según ISO 5807':
        'UNIT I - Loops Level: While loop with a decision symbol (diamond) per ISO 5807',
    '/* Cuenta del 1 al N usando while.\nConcepto: Bucle pre-condición con símbolo de decisión (rombo) */':
        '/* Counts from 1 to N using while.\nConcept: Pre-condition loop with a decision symbol (diamond) */',
    'Fin del conteo': 'End of count',

    // ── 10. Validación de Entrada (Do-While) ──
    '10. Validación de Entrada (Do-While)': '10. Input Validation (Do-While)',
    'UNIDAD I - Nivel Bucles: Bucle do-while para validar entrada de datos':
        'UNIT I - Loops Level: Do-while loop to validate input data',
    '/* Valida entrada de número positivo.\nConcepto: Bucle do-while (post-condición) */':
        '/* Validates a positive number input.\nConcept: Do-while loop (post-condition) */',
    'Ingresar numero:': 'Enter a number:',
    'Número válido:': 'Valid number:',

    // ── 11. Tabla de Multiplicar (For) ──
    '11. Tabla de Multiplicar (For)': '11. Multiplication Table (For)',
    'UNIDAD I - Nivel Bucles: Bucle for para generar tabla de multiplicar':
        'UNIT I - Loops Level: For loop to generate a multiplication table',
    '/* Genera la tabla de multiplicar del 1 al 10.\nConcepto: Bucle for controlado */':
        '/* Generates the multiplication table from 1 to 10.\nConcept: Controlled for loop */',
    'Tabla completada': 'Table completed',

    // ── 12. Factorial Iterativo ──
    '12. Factorial Iterativo': '12. Iterative Factorial',
    'UNIDAD I - Nivel Bucles: Cálculo de factorial usando acumulador':
        'UNIT I - Loops Level: Computing a factorial with an accumulator',
    '/* Calcula el factorial de N usando un acumulador.\nConcepto: Acumulador en bucle for */':
        '/* Computes the factorial of N using an accumulator.\nConcept: Accumulator in a for loop */',

    // ── 13. Suma de Arreglo ──
    '13. Suma de Arreglo': '13. Array Sum',
    'UNIDAD I - Nivel Arreglos: Declaración, lectura y suma de elementos de un arreglo':
        'UNIT I - Arrays Level: Declaring, reading and adding the elements of an array',
    '/* Suma todos los elementos de un arreglo.\nConcepto: Declaración y recorrido de arreglos */':
        '/* Adds all the elements of an array.\nConcept: Declaring and traversing arrays */',
    'Suma total:': 'Total sum:',

    // ── 14. Búsqueda Secuencial ──
    '14. Búsqueda Secuencial': '14. Sequential Search',
    'UNIDAD I - Nivel Arreglos: Búsqueda lineal con bandera de encontrado':
        'UNIT I - Arrays Level: Linear search with a found flag',
    '/* Busca un elemento\nen un arreglo\n(búsqueda lineal).\nConcepto: Recorrido\ncon bandera de\nbúsqueda */':
        '/* Looks for an\nelement in an array\n(linear search).\nConcept: Traversal\nwith a search\nflag */',
    'Encontrado en posición:': 'Found at position:',
    'No encontrado': 'Not found',

    // ── 15. Ordenamiento Burbuja ──
    '15. Ordenamiento Burbuja': '15. Bubble Sort',
    'UNIDAD I - Nivel Arreglos: Algoritmo Bubble Sort con bucles anidados':
        'UNIT I - Arrays Level: Bubble Sort algorithm with nested loops',
    '/* Ordena un arreglo usando Bubble Sort.\nCompara elementos adyacentes e intercambia si están desordenados.\nComplejidad: O(n²) */':
        '/* Sorts an array using Bubble Sort.\nCompares adjacent elements and swaps them if they are out of order.\nComplexity: O(n²) */',
    'Arreglo ordenado:': 'Sorted array:',

    // ── 16. Ordenamiento Selección ──
    '16. Ordenamiento Selección': '16. Selection Sort',
    'UNIDAD I - Nivel Arreglos: Algoritmo Selection Sort buscando mínimo':
        'UNIT I - Arrays Level: Selection Sort algorithm, looking for the minimum',
    '/* Ordena un arreglo usando Selection Sort.\nBusca el mínimo en cada iteración y lo coloca al inicio.\nComplejidad: O(n²) */':
        '/* Sorts an array using Selection Sort.\nFinds the minimum in each iteration and places it at the start.\nComplexity: O(n²) */',

    // ── 17. Función Suma ──
    '17. Función Suma': '17. Sum Function',
    'UNIDAD II - Nivel Funciones: Subproceso con parámetros y retorno':
        'UNIT II - Functions Level: Subprocess with parameters and return value',
    '/* Demuestra el uso de funciones con parámetros y retorno.\nConcepto: Subproceso predefinido, paso por valor */':
        '/* Functions with parameters and a return value.\nConcept: Predefined process, pass by value */',
    'La suma es:': 'The sum is:',

    // ── 18. Función Factorial ──
    '18. Función Factorial': '18. Factorial Function',
    'UNIDAD II - Nivel Funciones: Función con bucle interno y retorno':
        'UNIT II - Functions Level: Function with an inner loop and return value',
    '/* Calcula factorial usando una función separada.\nConcepto: Modularización con subprocesos */':
        '/* Computes a factorial using a separate function.\nConcept: Modularization with subprocesses */',

    // ── 19. Intercambio (Swap) ──
    '19. Intercambio (Swap)': '19. Swap',
    'UNIDAD II - Nivel Apuntadores: Paso por referencia con operadores & y *':
        'UNIT II - Pointers Level: Pass by reference with the & and * operators',
    '/* Intercambia dos variables usando apuntadores.\nConcepto: Paso por referencia con * y & */':
        '/* Swaps two variables using pointers.\nConcept: Pass by reference with * and & */',
    'Antes: a=': 'Before: a=',
    'Después: a=': 'After: a=',

    // ── 20. Apuntadores y Arreglos ──
    '20. Apuntadores y Arreglos': '20. Pointers and Arrays',
    'UNIDAD II - Nivel Apuntadores: Aritmética de punteros para recorrer arreglos':
        'UNIT II - Pointers Level: Pointer arithmetic to traverse arrays',
    '/* Recorre un arreglo usando aritmética de apuntadores.\nConcepto: *(ptr+i) equivale a arr[i] */':
        '/* Traverses an array using pointer arithmetic.\nConcept: *(ptr+i) is equivalent to arr[i] */',
    'Recorrido con aritmética de punteros:':
        'Traversal with pointer arithmetic:',
    'Dirección del arreglo:': 'Array address:',

    // ── BM-10 ──
    'BM-10. Benchmark 10 Nodos': 'BM-10. Benchmark 10 Nodes',
    'BENCHMARK: Búsqueda Binaria simplificada. 10 nodos exactos para medición de rendimiento.':
        'BENCHMARK: Simplified Binary Search. Exactly 10 nodes, to measure performance.',
    '/* BENCHMARK 10 NODOS\nBúsqueda Binaria (iteración única)\nNodos: 10 */':
        '/* BENCHMARK 10 NODES\nBinary Search (single iteration)\nNodes: 10 */',
    'Encontrado en:': 'Found at:',

    // ── BM-25 ──
    'BM-25. Benchmark 25 Nodos': 'BM-25. Benchmark 25 Nodes',
    'BENCHMARK: Verificación de Número Primo con análisis extendido. 25 nodos exactos para medición de rendimiento.':
        'BENCHMARK: Prime Number Check with extended analysis. Exactly 25 nodes, to measure performance.',
    '/* BENCHMARK 25 NODOS\nVerificación de Número Primo\nNodos: 25 */':
        '/* BENCHMARK 25 NODES\nPrime Number Check\nNodes: 25 */',
    'No es primo': 'Not prime',
    'es primo': 'is prime',
    'no es primo': 'is not prime',
    'Suma acumulada:': 'Running sum:',
    'Primo grande': 'Large prime',
    'Raiz:': 'Root:',
    'Digitos:': 'Digits:',
    'Categoria:': 'Category:',

    // ── BM-50 ──
    'BM-50. Benchmark 50 Nodos': 'BM-50. Benchmark 50 Nodes',
    'BENCHMARK: Ordenamiento Burbuja con estadísticas completas (min, max, promedio, varianza, desviación). 50 nodos exactos.':
        'BENCHMARK: Bubble Sort with full statistics (min, max, average, variance, deviation). Exactly 50 nodes.',
    '/* BENCHMARK 50 NODOS\nOrdenamiento Burbuja + Estadísticas\nNodos: 50 */':
        '/* BENCHMARK 50 NODES\nBubble Sort + Statistics\nNodes: 50 */',
    'Error: tamaño inválido': 'Error: invalid size',
    'Suma:': 'Sum:',
    'Promedio:': 'Average:',
    'Rango:': 'Range:',
    'Intercambios:': 'Swaps:',
    'Eficiencia:': 'Efficiency:',
    'Resultado: Eficiente': 'Result: Efficient',
    'Resultado: Mejorable': 'Result: Could be improved',
    'Mediana:': 'Median:',
    'Varianza:': 'Variance:',
    'Desviacion:': 'Deviation:',
    'Datos homogéneos': 'Homogeneous data',
    'Datos heterogéneos': 'Heterogeneous data',
    '--- Análisis completo ---': '--- Analysis complete ---',

    // ── BM-75 ──
    'BM-75. Benchmark 75 Nodos': 'BM-75. Benchmark 75 Nodes',
    'BENCHMARK: Sistema de Gestión de Inventario (agregar, eliminar, buscar, reporte). 75 nodos exactos.':
        'BENCHMARK: Inventory Management System (add, delete, search, report). Exactly 75 nodes.',
    '/* BENCHMARK 75 NODOS\nGestión de Inventario Básico\nNodos: 75 */':
        '/* BENCHMARK 75 NODES\nBasic Inventory Management\nNodes: 75 */',
    '=== INVENTARIO ===': '=== INVENTORY ===',
    '1-Agregar 2-Eliminar 3-Buscar 4-Reporte 5-Salir':
        '1-Add 2-Delete 3-Search 4-Report 5-Exit',
    'Inventario lleno': 'Inventory full',
    'Precio inválido': 'Invalid price',
    'Cantidad inválida': 'Invalid quantity',
    'Producto agregado': 'Product added',
    'Sin productos': 'No products',
    'Índice a eliminar:': 'Index to delete:',
    'Índice inválido': 'Invalid index',
    'Clave de búsqueda:': 'Search key:',
    '=== REPORTE ===': '=== REPORT ===',
    'ALERTA: Stock bajo': 'WARNING: Low stock',
    'Producto premium': 'Premium product',
    'Desc:': 'Disc:',
    'IVA:': 'VAT:',
    'Total Final:': 'Final Total:',
    'Compra mayor': 'Large purchase',
    'Compra mediana': 'Medium purchase',
    'Compra menor': 'Small purchase',
    'Promedio precio:': 'Average price:',
    'Ocupación:': 'Occupancy:',
    'Inventario casi lleno': 'Inventory almost full',
    '=== FIN REPORTE ===': '=== END OF REPORT ===',
    'Inventario vacío': 'Inventory empty',

    // ── BM-100 ──
    'BM-100. Benchmark 100 Nodos': 'BM-100. Benchmark 100 Nodes',
    'BENCHMARK: Sistema completo de Calificaciones Universitarias con estadísticas, histograma y reporte. 100 nodos exactos.':
        'BENCHMARK: Complete University Grading System with statistics, histogram and report. Exactly 100 nodes.',
    '/* BENCHMARK 100 NODOS\nSistema de Calificaciones Universitario\nNodos: 100 */':
        '/* BENCHMARK 100 NODES\nUniversity Grading System\nNodes: 100 */',
    'Parámetros fuera de rango': 'Parameters out of range',
    'Calificación inválida': 'Invalid grade',
    'Alumno': 'Student',
    'Distinción': 'Distinction',
    'Notable': 'Very good',
    'Bien': 'Good',
    'Suficiente o Reprobado': 'Sufficient or Failed',
    'Materia': 'Subject',
    'REPROBADA': 'FAILED',
    'Promedio Grupo:': 'Group Average:',
    'Aprobados:': 'Passed:',
    'Reprobados:': 'Failed:',
    'Tasa aprobación:': 'Pass rate:',
    'Grupo aprobado': 'Group passed',
    'Grupo con dificultades': 'Group having difficulties',
    'Mejor alumno:': 'Best student:',
    'Peor alumno:': 'Worst student:',
    'Rango promedios:': 'Range of averages:',
    'Desv:': 'Dev:',
    'Grupo homogéneo': 'Homogeneous group',
    'Grupo heterogéneo': 'Heterogeneous group',
    '=== HISTOGRAMA ===': '=== HISTOGRAM ===',
    'Moda en rango:': 'Mode in range:',
    'Balance: positivo': 'Balance: positive',
    'Balance: negativo o neutro': 'Balance: negative or neutral',
    'Índice eficiencia:': 'Efficiency index:',
    'Desempeño: SATISFACTORIO': 'Performance: SATISFACTORY',
    'Desempeño: INSATISFACTORIO': 'Performance: UNSATISFACTORY',
    '=== RESUMEN FINAL ===': '=== FINAL SUMMARY ===',
    'Total alumnos:': 'Total students:',
    'Total materias:': 'Total subjects:',
    'Promedio grupo:': 'Group average:',
    'Máximo:': 'Maximum:',
    'Mínimo:': 'Minimum:',
    'Desviación estándar:': 'Standard deviation:',
    '=== FIN DEL SISTEMA ===': '=== END OF SYSTEM ===',
  },
);
