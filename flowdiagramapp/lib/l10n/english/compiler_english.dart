/// Errores y avisos del compilador, y comentarios del código generado.
const Map<String, String> compilerEnglish = {
  'El programa superó {0} pasos. Posible bucle infinito.':
      'The program exceeded {0} steps. Possible infinite loop.',
  'El programa tardó más de {0} segundos y fue detenido.':
      'The program took more than {0} seconds and was stopped.',
  'Ejecución cancelada por el usuario.': 'Execution canceled by the user.',
  'Error inesperado: {0}': 'Unexpected error: {0}',
  'Variable "{0}" no está declarada.': 'Variable "{0}" is not declared.',
  'División entre cero.': 'Division by zero.',
  'Módulo entre cero.': 'Modulo by zero.',
  'Punteros no soportados en el intérprete.':
      'Pointers are not supported in the interpreter.',
  'Se esperaba un identificador.': 'An identifier was expected.',
  'Función "{0}" no soportada en el intérprete.':
      'Function "{0}" is not supported in the interpreter.',
  'Índice {0} fuera de rango [0, {1}].': 'Index {0} out of range [0, {1}].',
  'No es un arreglo.': 'It is not an array.',
  'El programa requiere entrada pero no hay fuente de input configurada.':
      'The program needs input but no input source is set up.',
  '{0}// Inicio del programa': '{0}// Start of the program',
  '{0}// [Nodo no soportado: {1}]': '{0}// [Unsupported node: {1}]',
  'El flujo que llega a "{0}" cruza varios ciclos y no se puede expresar con if, while o for. Revisa las flechas de ese nodo.':
      'The flow that reaches "{0}" crosses several loops and cannot be written with if, while or for. Check the arrows of that node.',
  '{0}// Decisión: {1}': '{0}// Decision: {1}',
  '{0}// Subproceso: {1}': '{0}// Subprocess: {1}',
  'Hay dos funciones llamadas "{0}". Cambia el nombre de una.':
      'There are two functions called "{0}". Rename one of them.',
  'La función "{0}" no devuelve nada, pero tiene un nodo que devuelve "{1}". Elige qué tipo devuelve.':
      'Function "{0}" returns nothing, but it has a node that returns "{1}". Choose the type it returns.',
  'La función "{0}" debe devolver un valor. Agrega un nodo de datos de tipo Retorno antes de su fin.':
      'Function "{0}" must return a value. Add a Return data node before its end.',
  'La función "{0}" recibe {1}, pero "{2}" le envía {3}.':
      'Function "{0}" takes {1}, but "{2}" sends it {3}.',
  'La función "{0}" no devuelve nada, así que no se puede usar su resultado en "{1}".':
      'Function "{0}" returns nothing, so its result cannot be used in "{1}".',
  'ningún dato': 'no values',
  '1 dato': '1 value',
  '{0} datos': '{0} values',
  '{0}// Bucle: {1}': '{0}// Loop: {1}',
  '{0}// Bucle while': '{0}// While loop',
  '{0}// Bucle do-while': '{0}// Do-while loop',
  '{0}// Proceso: {1}': '{0}// Process: {1}',
  '{0}// Dato: {1}': '{0}// Data: {1}',
  'No se reconoce la variable que se debe leer en "{0}".':
      'The variable to read in "{0}" was not recognized.',
  '// Función: {0}': '// Function: {0}',
  '// Código C generado automáticamente a partir del diagrama de flujo':
      '// C code generated automatically from the flowchart',
  '// Generado el {0}': '// Generated on {0}',
  'Plegado de constantes: {0} expresiones': 'Constant folding: {0} expressions',
  'Código muerto eliminado: {0} bloques': 'Dead code removed: {0} blocks',
  'Expresiones simplificadas: {0}': 'Simplified expressions: {0}',
  'Flujo de control optimizado: {0}': 'Control flow optimized: {0}',
  'Pasada {0}': 'Pass {0}',
  '              REPORTE DE OPTIMIZACIÓN': '              OPTIMIZATION REPORT',
  '📊 RESUMEN:': '📊 SUMMARY:',
  '   Estado: {0}': '   Status: {0}',
  '   Optimizaciones aplicadas: {0}': '   Optimizations applied: {0}',
  '   Tiempo total: {0}ms': '   Total time: {0}ms',
  '📈 MÉTRICAS:': '📈 METRICS:',
  '   • Nodos originales: {0}': '   • Original nodes: {0}',
  '   • Nodos optimizados: {0}': '   • Optimized nodes: {0}',
  '   • Reducción: {0}%': '   • Reduction: {0}%',
  '   • Constantes plegadas: {0}': '   • Folded constants: {0}',
  '   • Código muerto eliminado: {0}': '   • Dead code removed: {0}',
  '   • Expresiones simplificadas: {0}': '   • Simplified expressions: {0}',
  '   • Flujo de control optimizado: {0}': '   • Control flow optimized: {0}',
  '🔄 PASADAS DE OPTIMIZACIÓN:': '🔄 OPTIMIZATION PASSES:',
  '      Optimizaciones: {0}': '      Optimizations: {0}',
  '❌ ERRORES:': '❌ ERRORS:',
  '⚠️ ADVERTENCIAS:': '⚠️ WARNINGS:',
  'nodo "{0}", línea {1}, columna {2}': 'node "{0}", line {1}, column {2}',
  'línea {0}, columna {1}': 'line {0}, column {1}',
  ' en {0}': ' at {0}',
  ' (texto: "{0}")': ' (text: "{0}")',
  'Fase: {0}': 'Phase: {0}',
  'Mensaje: {0}': 'Message: {0}',
  'Ubicación: {0}': 'Location: {0}',
  'Texto problemático: "{0}"': 'Problem text: "{0}"',
  'Sugerencia: {0}': 'Suggestion: {0}',
  'Carácter inesperado: "{0}"': 'Unexpected character: "{0}"',
  'Verifica que el carácter sea válido en este contexto':
      'Check that the character is valid in this context',
  'Cadena de texto no terminada': 'Unterminated text string',
  'Añade las comillas de cierre al final de la cadena':
      'Add the closing quotation marks at the end of the string',
  'Número inválido: "{0}"': 'Invalid number: "{0}"',
  'Verifica el formato del número': 'Check the format of the number',
  'Identificador inválido: "{0}"': 'Invalid identifier: "{0}"',
  'Los identificadores deben comenzar con una letra o guión bajo':
      'Identifiers must start with a letter or an underscore',
  'Token inesperado: "{0}"{1}': 'Unexpected token: "{0}"{1}',
  'Reemplaza "{0}" con {1}': 'Replace "{0}" with {1}',
  'Verifica la sintaxis en esta posición': 'Check the syntax at this position',
  'Se esperaba: {0}': 'Expected: {0}',
  'Añade {0} en esta posición': 'Add {0} at this position',
  'Falta paréntesis de cierre ")"': 'Missing closing parenthesis ")"',
  'Paréntesis de cierre ")" sin paréntesis de apertura':
      'Closing parenthesis ")" without an opening parenthesis',
  'Añade ")" para cerrar el paréntesis': 'Add ")" to close the parenthesis',
  'Elimina ")" o añade "(" correspondiente':
      'Remove ")" or add the matching "("',
  'Falta corchete de cierre "]"': 'Missing closing bracket "]"',
  'Corchete de cierre "]" sin corchete de apertura':
      'Closing bracket "]" without an opening bracket',
  'Añade "]" para cerrar el corchete': 'Add "]" to close the bracket',
  'Elimina "]" o añade "[" correspondiente':
      'Remove "]" or add the matching "["',
  'Falta llave de cierre "}"': 'Missing closing brace "}"',
  'Llave de cierre "}" sin llave de apertura':
      'Closing brace "}" without an opening brace',
  'Añade "}" para cerrar la llave': 'Add "}" to close the brace',
  'Elimina "}" o añade "{" correspondiente':
      'Remove "}" or add the matching "{"',
  'Expresión inválida{0}': 'Invalid expression{0}',
  'Verifica la sintaxis de la expresión': 'Check the syntax of the expression',
  'Asignación inválida{0}': 'Invalid assignment{0}',
  'El lado izquierdo de una asignación debe ser una variable o elemento de arreglo':
      'The left side of an assignment must be a variable or an array element',
  'Declaración inválida{0}': 'Invalid declaration{0}',
  'Verifica el formato: tipo nombre [= valor];':
      'Check the format: type name [= value];',
  'Sentencia inválida{0}': 'Invalid statement{0}',
  'Verifica la sintaxis de la sentencia': 'Check the syntax of the statement',
  'Falta punto y coma ";"': 'Missing semicolon ";"',
  'Añade ";" al final de la sentencia': 'Add ";" at the end of the statement',
  '✅ Sin errores ni advertencias': '✅ No errors or warnings',
  '║           REPORTE DE COMPILACIÓN - FLOWCODE                ║':
      '║           COMPILATION REPORT - FLOWCODE                    ║',
  '✅ COMPILACIÓN EXITOSA': '✅ COMPILATION SUCCESSFUL',
  '❌ COMPILACIÓN FALLIDA': '❌ COMPILATION FAILED',
  '📊 MÉTRICAS:': '📊 METRICS:',
  '   • Tiempo de compilación: {0} ms': '   • Compilation time: {0} ms',
  '   • Nodos procesados: {0}': '   • Nodes processed: {0}',
  '   • Tokens generados: {0}': '   • Tokens generated: {0}',
  '   • Símbolos en tabla: {0}': '   • Symbols in table: {0}',
  '   • Errores: {0}': '   • Errors: {0}',
  '   • Advertencias: {0}': '   • Warnings: {0}',
  '📋 ERRORES Y ADVERTENCIAS:': '📋 ERRORS AND WARNINGS:',
  '📝 TABLA DE SÍMBOLOS:': '📝 SYMBOL TABLE:',
  '   ... y {0} más': '   ... and {0} more',
  '🌳 ÁRBOL DE SINTAXIS ABSTRACTA:': '🌳 ABSTRACT SYNTAX TREE:',
  '   • Nodos del diagrama: {0}': '   • Diagram nodes: {0}',
  '   • Declaraciones globales: {0}': '   • Global declarations: {0}',
  '   ... (AST truncado)': '   ... (AST truncated)',
  '💻 CÓDIGO GENERADO (vista previa):': '💻 GENERATED CODE (preview):',
  '   ... (código truncado)': '   ... (code truncated)',
  'Iniciando compilación...': 'Starting compilation...',
  'Opciones: optimización={0}, estricto={1}':
      'Options: optimization={0}, strict={1}',
  'Fase 1: Análisis Léxico...': 'Phase 1: Lexical Analysis...',
  '  - Nodos analizados: {0}': '  - Nodes analyzed: {0}',
  '  - Tokens extraídos: {0}': '  - Tokens extracted: {0}',
  '  - Símbolos encontrados: {0}': '  - Symbols found: {0}',
  '  - Errores léxicos: {0}': '  - Lexical errors: {0}',
  '  - Tiempo: {0}ms': '  - Time: {0}ms',
  'Fase 2: Análisis Sintáctico...': 'Phase 2: Syntactic Analysis...',
  '  - Nodos parseados: {0}': '  - Nodes parsed: {0}',
  '  - Statements generados: {0}': '  - Statements generated: {0}',
  '  - AST generado: {0}': '  - AST generated: {0}',
  '  - Errores sintácticos: {0}': '  - Syntax errors: {0}',
  'Fase 3: Análisis Semántico...': 'Phase 3: Semantic Analysis...',
  '  - Variables en tabla: {0}': '  - Variables in table: {0}',
  '  - Errores semánticos: {0}': '  - Semantic errors: {0}',
  '  - Advertencias: {0}': '  - Warnings: {0}',
  'Fase 4: Optimización...': 'Phase 4: Optimization...',
  '  - Optimizaciones aplicadas: {0}': '  - Optimizations applied: {0}',
  '  - Constantes plegadas: {0}': '  - Folded constants: {0}',
  '  - Código muerto eliminado: {0}': '  - Dead code removed: {0}',
  '  - Expresiones simplificadas: {0}': '  - Simplified expressions: {0}',
  '  - Reducción de tamaño: {0}%': '  - Size reduction: {0}%',
  '  - Optimización deshabilitada (nivel 0)':
      '  - Optimization disabled (level 0)',
  'Fase 5: Generación de Código...': 'Phase 5: Code Generation...',
  '  - Líneas de código: {0}': '  - Lines of code: {0}',
  '  - Variables utilizadas: {0}': '  - Variables used: {0}',
  '  - Error en generación: {0}': '  - Generation error: {0}',
  'Error durante la generación de código: {0}':
      'Error during code generation: {0}',
  'Compilación completada en {0}ms': 'Compilation completed in {0}ms',
  'Validación Estructural': 'Structural Validation',
  'Análisis Léxico': 'Lexical Analysis',
  'Análisis Sintáctico': 'Syntactic Analysis',
  'Análisis Semántico': 'Semantic Analysis',
  'Carácter inesperado encontrado': 'Unexpected character found',
  'Comentario no terminado': 'Unterminated comment',
  'Número inválido': 'Invalid number',
  'Identificador inválido': 'Invalid identifier',
  'Secuencia de escape inválida': 'Invalid escape sequence',
  'Número demasiado grande': 'Number too large',
  'Literal de carácter vacío': 'Empty character literal',
  'Literal de carácter con múltiples caracteres':
      'Character literal with multiple characters',
  'Especificador de formato inválido': 'Invalid format specifier',
  'Token inesperado': 'Unexpected token',
  'Token faltante': 'Missing token',
  'Paréntesis desbalanceados': 'Unbalanced parentheses',
  'Llaves desbalanceadas': 'Unbalanced braces',
  'Corchetes desbalanceados': 'Unbalanced brackets',
  'Expresión inválida': 'Invalid expression',
  'Punto y coma faltante': 'Missing semicolon',
  'Asignación inválida': 'Invalid assignment',
  'Declaración inválida': 'Invalid declaration',
  'Sentencia inválida': 'Invalid statement',
  'Variable no declarada': 'Undeclared variable',
  'Declaración duplicada': 'Duplicate declaration',
  'Tipos incompatibles': 'Incompatible types',
  'Operación inválida': 'Invalid operation',
  'Variable no inicializada': 'Uninitialized variable',
  'Variable no utilizada': 'Unused variable',
  'Conversión de tipo inválida': 'Invalid type conversion',
  'División por cero': 'Division by zero',
  'Índice de arreglo inválido': 'Invalid array index',
  'Variable fuera de alcance': 'Variable out of scope',
  'Función no reconocida': 'Unrecognized function',
  'Falta nodo de inicio': 'Missing start node',
  'Falta nodo de fin': 'Missing end node',
  'Múltiples nodos de inicio': 'Multiple start nodes',
  'Nodo desconectado': 'Disconnected node',
  'Conexión inválida': 'Invalid connection',
  'Posible bucle infinito': 'Possible infinite loop',
  'Nodo inalcanzable': 'Unreachable node',
  'Rama de decisión inválida': 'Invalid decision branch',
  'Falta ruta de retorno': 'Missing return path',
  'Dependencia cíclica': 'Cyclic dependency',
  'Construcción no soportada': 'Unsupported construct',
  'Generación de código fallida': 'Code generation failed',
  'Error en plantilla': 'Template error',
  'Error desconocido': 'Unknown error',
  '        REPORTE DE ANÁLISIS LÉXICO': '        LEXICAL ANALYSIS REPORT',
  '📊 Resumen:': '📊 Summary:',
  '   • Nodos analizados: {0}': '   • Nodes analyzed: {0}',
  '   • Tokens extraídos: {0}': '   • Tokens extracted: {0}',
  '   • Errores encontrados: {0}': '   • Errors found: {0}',
  '❌ Errores:': '❌ Errors:',
  '📝 Tokens por nodo:': '📝 Tokens per node:',
  '   Nodo: {0} ({1})': '   Node: {0} ({1})',
  '   Texto: "{0}"': '   Text: "{0}"',
  '   Tokens:': '   Tokens:',
  '📋 Tabla de Símbolos:': '📋 Symbol Table:',
  'Plegado: {0} → {1}': 'Folded: {0} → {1}',
  'Eliminado: if con condición constante {0}':
      'Removed: if with constant condition {0}',
  'Eliminado: while con condición siempre falsa':
      'Removed: while with a condition that is always false',
  'Eliminado: for con condición siempre falsa':
      'Removed: for with a condition that is always false',
  'Eliminado: código después de return': 'Removed: code after return',
  'Eliminado: else vacío': 'Removed: empty else',
  'Simplificado: {0} → {1}': 'Simplified: {0} → {1}',
  'Simplificado: doble negación': 'Simplified: double negation',
  'Simplificado: doble negación lógica': 'Simplified: double logical negation',
  'La variable \'{0}\' ya ha sido declarada.':
      'Variable \'{0}\' has already been declared.',
  'Función no reconocida: {0}': 'Unrecognized function: {0}',
  'Variable no declarada: {0}': 'Undeclared variable: {0}',
  'Variable ya declarada: {0}': 'Variable already declared: {0}',
  'Incompatibilidad de tipos: se esperaba {0}, pero se encontró {1}':
      'Type mismatch: {0} was expected, but {1} was found',
  'Operación inválida: {0} no puede aplicarse a {1} y {2}':
      'Invalid operation: {0} cannot be applied to {1} and {2}',
  'Variable posiblemente no inicializada: {0}':
      'Variable possibly not initialized: {0}',
  'Variable declarada pero no usada: {0}':
      'Variable declared but not used: {0}',
  'División por cero detectada': 'Division by zero detected',
  'El índice del arreglo debe ser entero, pero es {0}':
      'The array index must be an integer, but it is {0}',
  'Variable fuera de alcance: {0}': 'Variable out of scope: {0}',
  'No se puede convertir de {0} a {1}': 'Cannot convert from {0} to {1}',
  'El índice del arreglo debe ser de tipo entero, pero es {0}':
      'The array index must be of integer type, but it is {0}',
  '           REPORTE DE ANÁLISIS SEMÁNTICO':
      '           SEMANTIC ANALYSIS REPORT',
  '   Errores: {0}': '   Errors: {0}',
  '   Advertencias: {0}': '   Warnings: {0}',
  '   Variables declaradas: {0}': '   Variables declared: {0}',
  '     En nodo: {0}': '     In node: {0}',
  '📋 TABLA DE SÍMBOLOS:': '📋 SYMBOL TABLE:',
  '     Inicializado: {0}': '     Initialized: {0}',
  '     Usado: {0}': '     Used: {0}',
  '🔤 TIPOS DE VARIABLES:': '🔤 VARIABLE TYPES:',
  'Se esperaba ":"': 'Expected ":"',
  'Falta el operando derecho': 'The right operand is missing',
  'Se esperaba \']\'': 'Expected \']\'',
  'Solo se pueden llamar funciones con identificadores':
      'Functions can only be called with identifiers',
  'Se esperaba \')\'': 'Expected \')\'',
  'Token inesperado: {0}': 'Unexpected token: {0}',
  'Se esperaba \'}\'': 'Expected \'}\'',
  'Expresión de condición inválida': 'Invalid condition expression',
  'Se esperaba un tipo de dato': 'A data type was expected',
  'Se esperaba un identificador': 'An identifier was expected',
  'Se esperaba un identificador después de la coma':
      'An identifier was expected after the comma',
  'Se esperaba una condición': 'A condition was expected',
  'Se esperaba "while" o "mientras"': 'Expected "while" or "mientras"',
  '║           REPORTE DE ANÁLISIS SINTÁCTICO                    ║':
      '║           SYNTACTIC ANALYSIS REPORT                         ║',
  '║ Estado: {0}': '║ Status: {0}',
  '║ Tiempo: {0}ms': '║ Time: {0}ms',
  '║ Nodos analizados: {0}': '║ Nodes analyzed: {0}',
  '║ Statements generados: {0}': '║ Statements generated: {0}',
  '║ ERRORES:': '║ ERRORS:',
  '║      Línea {0}, Col {1}': '║      Line {0}, Col {1}',
  '║ AST GENERADO:': '║ GENERATED AST:',
  '║   No se generó AST debido a errores':
      '║   No AST was generated because of errors',
  'El diagrama está vacío. Agrega al menos un nodo de inicio.':
      'The diagram is empty. Add at least a start node.',
  'Invitado': 'Guest',
  'El conector \'{0}\' no tiene conexiones. Los conectores deben ser puntos de entrada o salida.':
      'Connector \'{0}\' has no connections. Connectors must be entry or exit points.',
  'El conector \'{0}\' no tiene un conector correspondiente con la misma etiqueta.':
      'Connector \'{0}\' has no matching connector with the same label.',
  'Se recomienda etiquetar los conectores para identificar su destino.':
      'Labeling the connectors is recommended to identify their destination.',
  'El nodo de modo paralelo \'{0}\' debe tener al menos 2 salidas para representar procesos paralelos.':
      'Parallel mode node \'{0}\' must have at least 2 outputs to represent parallel processes.',
  'El nodo de modo paralelo \'{0}\' debe tener al menos una entrada.':
      'Parallel mode node \'{0}\' must have at least one input.',
  'El nodo de límite de bucle \'{0}\' debe tener 2 salidas: una para continuar el bucle y otra para salir.':
      'Loop limit node \'{0}\' must have 2 outputs: one to continue the loop and another to leave it.',
  'El nodo de límite de bucle \'{0}\' debe tener al menos una entrada.':
      'Loop limit node \'{0}\' must have at least one input.',
  'El nodo de operación manual \'{0}\' debe tener al menos una entrada.':
      'Manual operation node \'{0}\' must have at least one input.',
  'El nodo de operación manual \'{0}\' debe tener al menos una salida.':
      'Manual operation node \'{0}\' must have at least one output.',
  'El subproceso \'{0}\' debe tener al menos una entrada.':
      'Subprocess \'{0}\' must have at least one input.',
  'El subproceso \'{0}\' debe tener al menos una salida.':
      'Subprocess \'{0}\' must have at least one output.',
  'Se recomienda nombrar el subproceso para identificar la función que representa.':
      'Naming the subprocess is recommended to identify the function it represents.',
  'El símbolo de almacenamiento \'{0}\' debe tener al menos una conexión de entrada o salida.':
      'Storage symbol \'{0}\' must have at least one input or output connection.',
  'Nodo {0} no es alcanzable desde ningún nodo de Inicio (camino sin acceso).':
      'Node {0} cannot be reached from any Start node (path without access).',
  'Nodo {0} es alcanzable desde Inicio pero no tiene ningún camino que llegue a un nodo de Fin (camino sin fin detectado).':
      'Node {0} can be reached from Start but has no path that leads to an End node (path without an end detected).',
  'El diagrama debe tener un nodo terminal de inicio (Inicio o Start).':
      'The diagram must have a start terminal node (Start).',
  'El diagrama solo puede tener un nodo terminal de inicio.':
      'The diagram can have only one start terminal node.',
  'El diagrama debe tener al menos un nodo terminal de fin (Fin o End).':
      'The diagram must have at least one end terminal node (End).',
  'El nodo terminal de inicio debe tener al menos una conexión de salida.':
      'The start terminal node must have at least one outgoing connection.',
  'Un nodo terminal de fin no puede tener conexiones de salida.':
      'An end terminal node cannot have outgoing connections.',
  'El nodo de decisión \'{0}\' no tiene conexiones de salida.':
      'Decision node \'{0}\' has no outgoing connections.',
  'El nodo de decisión \'{0}\' debe tener al menos dos salidas (verdadero/falso).':
      'Decision node \'{0}\' must have at least two outputs (true/false).',
  'El nodo de bucle \'{0}\' debe tener al menos una conexión de entrada.':
      'Loop node \'{0}\' must have at least one incoming connection.',
  'El nodo de bucle \'{0}\' debe tener al menos una conexión de salida.':
      'Loop node \'{0}\' must have at least one outgoing connection.',
  'El nodo de bucle \'{0}\' debería tener una conexión de retorno para formar un ciclo.':
      'Loop node \'{0}\' should have a return connection to form a cycle.',
  'El nodo \'{0}\' ({1}) debe tener al menos una conexión entrante o saliente.':
      'Node \'{0}\' ({1}) must have at least one incoming or outgoing connection.',
  'El nodo \'{0}\' no tiene conexiones entrantes.':
      'Node \'{0}\' has no incoming connections.',
  'El nodo \'{0}\' no tiene conexiones salientes.':
      'Node \'{0}\' has no outgoing connections.',
  'Preparación/Inicialización': 'Preparation/Initialization',
  '1 error': '1 error',
  '{0} errores': '{0} errors',
  '1 advertencia': '1 warning',
  '{0} advertencias': '{0} warnings',
  ', se esperaba {0}': ', {0} was expected',
  '✅ EXITOSO': '✅ SUCCESSFUL',
  '❌ CON ERRORES': '❌ WITH ERRORS',
  '✅ VÁLIDO': '✅ VALID',
  'Sí': 'Yes',
  'No': 'No',
  'Ingrese {0}: ': 'Enter {0}: ',
  '"{0}" no es un arreglo, pero "{1}" lo usa con corchetes. Decláralo con su tamaño, por ejemplo: {2} {0}[5].':
      '"{0}" is not an array, but "{1}" uses it with brackets. Declare it with its size, for example: {2} {0}[5].',
  '"{0}" es un arreglo: en "{1}" usa {0}[posición].':
      '"{0}" is an array: in "{1}" use {0}[position].',
  '"{0}" es una lista de textos: en "{1}" usa {0}[posición].':
      '"{0}" is a list of texts: in "{1}" use {0}[position].',
  '"{0}" es una matriz: en "{1}" usa {0}[fila][columna].':
      '"{0}" is a matrix: in "{1}" use {0}[row][column].',
  '"{0}" tiene {2} dimensiones: en "{1}" usa {2} índices.':
      '"{0}" has {2} dimensions: in "{1}" use {2} indexes.',
  // Estructuras
  'La estructura necesita un nombre, por ejemplo: struct Punto { int x; int y; }':
      'The struct needs a name, for example: struct Point { int x; int y; }',
  'Hay dos estructuras llamadas "{0}". Cambia el nombre de una.':
      'There are two structs named "{0}". Rename one of them.',
  'Falta ";" después de la estructura "{0}".':
      'Missing ";" after the struct "{0}".',
  'No se reconoce el campo "{0}" de la estructura "{1}". Escríbelo como en "int x;".':
      'The field "{0}" of the struct "{1}" is not recognized. Write it as in "int x;".',
  'La estructura "{0}" no tiene campos.': 'The struct "{0}" has no fields.',
  'La estructura "{0}" no puede contenerse a sí misma. Usa un puntero: struct {0} *siguiente.':
      'The struct "{0}" cannot contain itself. Use a pointer: struct {0} *next.',
  'No existe la estructura "{0}". Agrega un proceso que la declare: struct {0} { int x; }':
      'The struct "{0}" does not exist. Add a process that declares it: struct {0} { int x; }',
  'No se sabe qué estructura devuelve la función "{0}". Guárdala en una variable y devuelve esa variable.':
      'It is not clear which struct the function "{0}" returns. Store it in a variable and return that variable.',
  '"{0}" y "{1}" son estructuras distintas: no se pueden copiar.':
      '"{0}" and "{1}" are different structs: they cannot be copied.',
  '"{0}" es una estructura: en "{1}" usa uno de sus campos, por ejemplo {0}.{2}.':
      '"{0}" is a struct: in "{1}" use one of its fields, for example {0}.{2}.',
  '"{0}" no es un arreglo, pero "{1}" lo usa con corchetes.':
      '"{0}" is not an array, but "{1}" uses it with brackets.',
  '"{0}" no es una estructura, pero "{1}" usa su campo "{2}".':
      '"{0}" is not a struct, but "{1}" uses its field "{2}".',
  '"{0}" es un puntero: en "{1}" usa {0}->{2}.':
      '"{0}" is a pointer: in "{1}" use {0}->{2}.',
  '"{0}" no es un puntero: en "{1}" usa {0}.{2}.':
      '"{0}" is not a pointer: in "{1}" use {0}.{2}.',
  '"{0}" no tiene el campo "{1}". Sus campos son: {2}.':
      '"{0}" has no field "{1}". Its fields are: {2}.',
  // Tamaño de los arreglos
  'El arreglo "{0}" necesita un tamaño mayor que cero, por ejemplo: {1}.':
      'The array "{0}" needs a size greater than zero, for example: {1}.',
  'El tamaño de "{0}" debe ser un número entero, pero es "{1}".':
      'The size of "{0}" must be an integer, but it is "{1}".',
  'Con valores iniciales, el tamaño de "{0}" debe ser un número. Escribe el número o asigna los valores después.':
      'With initial values, the size of "{0}" must be a number. Write the number or assign the values afterwards.',
  'La función "{0}" usa "{1}" como tamaño de "{2}". Escribe "{1}" como parámetro antes de "{2}".':
      'The function "{0}" uses "{1}" as the size of "{2}". Write "{1}" as a parameter before "{2}".',
  'El arreglo "{0}" se usa antes de declararse.':
      'The array "{0}" is used before it is declared.',
  'El arreglo "{0}" solo existe dentro de la decisión o el ciclo donde se declara. Decláralo antes.':
      'The array "{0}" only exists inside the decision or loop where it is declared. Declare it earlier.',
  '"{0}" todavía no tiene un valor cuando da el tamaño de "{1}". Asígnalo o léelo antes.':
      '"{0}" does not have a value yet when it gives the size of "{1}". Assign it or read it first.',
};
