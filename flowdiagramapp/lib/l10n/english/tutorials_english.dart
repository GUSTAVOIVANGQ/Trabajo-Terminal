/// Guías y tutoriales interactivos.
const Map<String, String> tutorialsEnglish = {
  'Saltar tutorial': 'Skip tutorial',
  'Reanudar': 'Resume',
  'Pausar': 'Pause',
  'Tutorial {0}/{1}': 'Tutorial {0}/{1}',
  'Básico': 'Basic',
  'Intermedio': 'Intermediate',
  'Avanzado': 'Advanced',
  'Demostración': 'Demonstration',
  'Observa cómo FlowCode construye diagramas automáticamente y genera código C paso a paso.':
      'Watch FlowCode build diagrams automatically and generate C code step by step.',
  '~{0} min': '~{0} min',
  'Hola Mundo': 'Hello World',
  'Crea tu primer diagrama y genera código C en 60 segundos.':
      'Create your first diagram and generate C code in 60 seconds.',
  'Observa cómo se construye un diagrama de flujo paso a paso y se traduce automáticamente a código C.':
      'Watch how a flowchart is built step by step and translated automatically into C code.',
  'Panel de símbolos ISO 5807': 'ISO 5807 symbol panel',
  'Este panel contiene las figuras del estándar ISO 5807. Los de la categoría "Básicos" generan código C automáticamente.':
      'This panel contains the shapes of the ISO 5807 standard. The ones in the "Basic" category generate C code automatically.',
  'Barra de herramientas': 'Toolbar',
  'Botones de guardar 💾, compilar </> y exportar. El compilador traduce el diagrama a código C funcional.':
      'Buttons to save 💾, compile </> and export. The compiler translates the diagram into working C code.',
  'Área de trabajo': 'Work area',
  'Aquí colocas los nodos. Haz zoom con los botones flotantes y desplázate arrastrando el fondo del canvas.':
      'This is where you place the nodes. Zoom with the floating buttons and move around by dragging the background of the canvas.',
  'Símbolo Terminal': 'Terminal symbol',
  'El óvalo Terminal representa Inicio y Fin del algoritmo. ¡Observa cómo se agrega automáticamente al canvas!':
      'The Terminal oval represents the Start and End of the algorithm. Watch how it is added to the canvas automatically!',
  'Nodo Inicio creado': 'Start node created',
  'El nodo Terminal "Inicio" aparece en el canvas. En C genera la función main() con sus llaves de apertura.':
      'The "Start" Terminal node appears on the canvas. In C it generates the main() function with its opening brace.',
  'Símbolo Dato (E/S)': 'Data symbol (I/O)',
  'El paralelogramo Dato representa entrada/salida. En C genera printf() para salida o scanf() para entrada.':
      'The Data parallelogram represents input/output. In C it generates printf() for output or scanf() for input.',
  'Nodo de Salida creado': 'Output node created',
  'Se agrega un nodo Dato con printf("Hola Mundo\\n"). Este será el mensaje que imprimirá el programa en C.':
      'A Data node with printf("Hello World\\\n") is added. This is the message the C program will print.',
  'printf("Hola Mundo\\n")': 'printf("Hello World\\\n")',
  'Terminal también es Fin': 'Terminal is also End',
  'El mismo símbolo Terminal cierra el algoritmo. En C genera return 0; indicando que el programa terminó correctamente.':
      'The same Terminal symbol closes the algorithm. In C it generates return 0; to show that the program finished correctly.',
  'Nodo Fin creado': 'End node created',
  'El nodo Fin cierra el flujo. En C genera la llave de cierre de main() y return 0;':
      'The End node closes the flow. In C it generates the closing brace of main() and return 0;',
  'Conectando los nodos': 'Connecting the nodes',
  'Las flechas definen el orden de ejecución. Sin conexiones el compilador no puede generar código.':
      'The arrows set the order of execution. Without connections the compiler cannot generate code.',
  'Inicio → Salida': 'Start → Output',
  'La flecha conecta el Inicio con printf. Después de iniciar, el programa ejecuta la salida de datos.':
      'The arrow connects Start to printf. After starting, the program runs the data output.',
  'Salida → Fin': 'Output → End',
  'La segunda flecha cierra el flujo. Todo nodo del diagrama debe tener un camino hacia el nodo Fin.':
      'The second arrow closes the flow. Every node in the diagram must have a path to the End node.',
  'Guardar el diagrama 💾': 'Save the diagram 💾',
  'Pulsa el ícono de guardar para persistir el diagrama en SQLite. Puedes cargarlo después desde el botón de carpeta.':
      'Tap the save icon to store the diagram on your device. You can load it later with the folder button.',
  'Deshacer acción': 'Undo an action',
  'Si te equivocas, puedes deshacer el último cambio con este botón o usando Ctrl+Z.':
      'If you make a mistake, you can undo the last change with this button or with Ctrl+Z.',
  'Rehacer acción': 'Redo an action',
  'Recupera una acción deshecha con este botón o usando Ctrl+Y.':
      'Bring back an undone action with this button or with Ctrl+Y.',
  'Cargar diagrama 📂': 'Load a diagram 📂',
  'Abre la lista de diagramas guardados en la base de datos para continuar editándolos.':
      'Opens the list of saved diagrams so you can keep editing them.',
  'Exportar ⬇️': 'Export ⬇️',
  'Puedes descargar tu diagrama como imagen PNG, JPG, documento PDF o incluso como archivo de código C.':
      'You can download your diagram as a PNG or JPG image, a PDF document or even as a C code file.',
  '¿Cómo funciona el compilador?': 'How does the compiler work?',
  '5 fases: Análisis léxico → Sintáctico → Semántico → Representación intermedia → Generación de código C.':
      '5 phases: Lexical analysis → Syntactic → Semantic → Intermediate representation → C code generation.',
  'Generando código C': 'Generating C code',
  '¡El compilador ejecuta ahora! Traduce el diagrama completo a un programa C funcional.':
      'The compiler is running now! It translates the whole diagram into a working C program.',
  '¡Tutorial completado! 🎉': 'Tutorial completed! 🎉',
  'Has creado tu primer diagrama funcional. Prueba con los tutoriales "Par o Impar" y "Ordenamiento Burbuja".':
      'You have created your first working diagram. Try the "Even or Odd" and "Bubble Sort" tutorials.',
  'Acerca de la applicación': 'About the app',
  'Funcionalidades Principales': 'Main Features',
  'Símbolos de Nodos': 'Node Symbols',
  'Conexiones': 'Connections',
  'Validación': 'Validation',
  'Generación de Código': 'Code Generation',
  'Centro de Ayuda': 'Help Center',
  'Aquí encontrarás guías para crear diagramas de flujo y usar las funciones de la aplicación.':
      'Here you will find guides to create flowcharts and use the features of the app.',
  '{0}/{1} completadas': '{0}/{1} completed',
  'Tour interactivo de la App': 'Interactive App Tour',
  'Un recorrido rápido por las áreas principales de la aplicación.':
      'A quick tour of the main areas of the app.',
  '{0} min': '{0} min',
  '{0} pasos': '{0} steps',
  'Acerca de las Guías': 'About the Guides',
  'Propósito de las Guías': 'Purpose of the Guides',
  'Estas guías están diseñadas para ayudarte a familiarizarte con las funcionalidades de la aplicación de forma rápida y sencilla.':
      'These guides are designed to help you get to know the features of the app quickly and easily.',
  '¿Qué encontrarás aquí?': 'What will you find here?',
  '• Descripción de los símbolos y su uso.':
      '• Description of the symbols and how to use them.',
  '• Cómo realizar diferentes operaciones.':
      '• How to perform different operations.',
  '• Ejemplos de diagramas de flujo.': '• Flowchart examples.',
  '• Cómo seguir el flujo de un diagrama.':
      '• How to follow the flow of a diagram.',
  'Explora las guías a tu ritmo para sacar el máximo provecho de la aplicación.':
      'Explore the guides at your own pace to get the most out of the app.',
  'Paso {0} de {1}': 'Step {0} of {1}',
  'Puntos Clave': 'Key Points',
  'Ejemplo': 'Example',
  'Finalizar': 'Finish',
  'Aprende a crear algoritmos de forma visual':
      'Learn to create algorithms visually',
  '¿Qué es un diagrama de flujo?': 'What is a flowchart?',
  'Un diagrama de flujo es una representación visual de un algoritmo o proceso. Utiliza símbolos estándar conectados por flechas para mostrar el orden de las operaciones.':
      'A flowchart is a visual representation of an algorithm or process. It uses standard symbols connected by arrows to show the order of the operations.',
  'Representación visual de algoritmos': 'Visual representation of algorithms',
  'Fácil de entender y comunicar': 'Easy to understand and communicate',
  'Ayuda a identificar errores lógicos': 'Helps to identify logic errors',
  '¿Qué puedes hacer aquí?': 'What can you do here?',
  'Con esta aplicación podrás:\n\n• Diseñar algoritmos usando símbolos visuales\n• Generar código en lenguaje C automáticamente\n• Validar la estructura de tus diagramas\n• Guardar y cargar tus proyectos':
      'With this app you can:\n\n• Design algorithms using visual symbols\n• Generate C code automatically\n• Validate the structure of your diagrams\n• Save and load your projects',
  'Validación en tiempo real': 'Real-time validation',
  'Taxonomía de Bloom - Nivel: Comprensión':
      'Bloom\'s Taxonomy - Level: Understanding',
  'Esta aplicación te ayudará a COMPRENDER los conceptos básicos de programación. Aprenderás a:\n\n• Identificar diferentes tipos de operaciones\n• Distinguir entre estructuras de control\n• Comparar diferentes enfoques algorítmicos\n• Explicar el flujo de ejecución':
      'This app will help you UNDERSTAND the basic concepts of programming. You will learn to:\n\n• Identify different types of operations\n• Distinguish between control structures\n• Compare different algorithmic approaches\n• Explain the flow of execution',
  'Identificar: Reconocer símbolos y su función':
      'Identify: Recognize symbols and what they do',
  'Distinguir: Diferenciar tipos de operaciones':
      'Distinguish: Tell types of operations apart',
  'Comparar: Analizar diferentes soluciones':
      'Compare: Analyze different solutions',
  '¿Listo para empezar?': 'Ready to start?',
  'A continuación, explorarás los conceptos básicos y cada tipo de nodo disponible. ¡Tómate tu tiempo y practica!':
      'Next, you will explore the basic concepts and each type of node available. Take your time and practice!',
  'Aprende a tu propio ritmo': 'Learn at your own pace',
  'Practica con ejemplos': 'Practice with examples',
  'Consulta el tutorial cuando lo necesites':
      'Check the tutorial whenever you need it',
  'Conceptos Básicos': 'Basic Concepts',
  'Fundamentos de los diagramas de flujo': 'Flowchart fundamentals',
  'Flujo de Ejecución': 'Flow of Execution',
  'Los diagramas de flujo se leen de arriba hacia abajo y de izquierda a derecha. El flujo de ejecución sigue las flechas que conectan los símbolos.':
      'Flowcharts are read from top to bottom and from left to right. The flow of execution follows the arrows that connect the symbols.',
  'Inicio: Todo diagrama comienza con un nodo de inicio':
      'Start: Every diagram begins with a start node',
  'Secuencia: Las operaciones se ejecutan en orden':
      'Sequence: Operations run in order',
  'Fin: Todo diagrama termina con un nodo de fin':
      'End: Every diagram finishes with an end node',
  'Tipos de Operaciones': 'Types of Operations',
  'Existen diferentes tipos de operaciones en un algoritmo:\n\n• Entrada: Recibir datos del usuario\n• Proceso: Realizar cálculos o transformaciones\n• Decisión: Elegir entre diferentes caminos\n• Salida: Mostrar resultados':
      'There are different types of operations in an algorithm:\n\n• Input: Receive data from the user\n• Process: Perform calculations or transformations\n• Decision: Choose between different paths\n• Output: Show results',
  'Entrada: Leer datos': 'Input: Read data',
  'Proceso: Calcular': 'Process: Calculate',
  'Decisión: Elegir': 'Decision: Choose',
  'Salida: Mostrar': 'Output: Show',
  'Las flechas conectan los símbolos y muestran el orden de ejecución. Cada flecha puede tener una etiqueta que indica una condición o el tipo de salida.':
      'Arrows connect the symbols and show the order of execution. Each arrow can have a label that states a condition or the type of output.',
  'Las flechas indican el orden': 'Arrows show the order',
  'Las etiquetas especifican condiciones': 'Labels specify conditions',
  'Todo nodo debe estar conectado': 'Every node must be connected',
  'Nodo de Inicio': 'Start Node',
  'Símbolo: Óvalo verde': 'Symbol: Green oval',
  'Identifica el Nodo de Inicio': 'Identify the Start Node',
  'El nodo de inicio es un óvalo verde que marca el comienzo de tu algoritmo. Es el primer símbolo que se ejecuta.':
      'The start node is a green oval that marks the beginning of your algorithm. It is the first symbol to run.',
  'Forma: Óvalo': 'Shape: Oval',
  'Color: Verde': 'Color: Green',
  'Posición: Al principio del diagrama':
      'Position: At the beginning of the diagram',
  'Conexiones: Solo tiene salidas, no entradas':
      'Connections: It only has outputs, no inputs',
  'Reglas del Nodo de Inicio': 'Start Node Rules',
  'Todo diagrama DEBE tener exactamente un nodo de inicio. No puede tener más de uno ni puede faltar.':
      'Every diagram MUST have exactly one start node. It cannot have more than one, and it cannot be missing.',
  'Obligatorio: Debe existir': 'Required: It must exist',
  'Único: Solo uno por diagrama': 'Unique: Only one per diagram',
  'Sin entradas: No recibe conexiones de entrada':
      'No inputs: It takes no incoming connections',
  'INICIO\n  ↓\n(siguiente operación)': 'START\n  ↓\n(next operation)',
  'Nodo de Fin': 'End Node',
  'Símbolo: Óvalo rojo': 'Symbol: Red oval',
  'Identifica el Nodo de Fin': 'Identify the End Node',
  'El nodo de fin es un óvalo rojo que marca el final de tu algoritmo. Indica que el programa ha terminado.':
      'The end node is a red oval that marks the end of your algorithm. It shows that the program has finished.',
  'Color: Rojo': 'Color: Red',
  'Posición: Al final del diagrama': 'Position: At the end of the diagram',
  'Conexiones: Solo tiene entradas, no salidas':
      'Connections: It only has inputs, no outputs',
  'Reglas del Nodo de Fin': 'End Node Rules',
  'Todo diagrama DEBE tener al menos un nodo de fin. Puede tener varios si hay múltiples puntos de salida.':
      'Every diagram MUST have at least one end node. It can have several if there are multiple exit points.',
  'Obligatorio: Debe existir al menos uno': 'Required: At least one must exist',
  'Múltiple: Puede haber varios': 'Multiple: There can be several',
  'Sin salidas: No tiene conexiones de salida':
      'No outputs: It has no outgoing connections',
  '(operación anterior)\n  ↓\n FIN': '(previous operation)\n  ↓\n END',
  'Nodo de Proceso': 'Process Node',
  'Símbolo: Rectángulo azul': 'Symbol: Blue rectangle',
  'Identifica el Nodo de Proceso': 'Identify the Process Node',
  'El nodo de proceso es un rectángulo azul que representa operaciones de cálculo, asignaciones o transformaciones de datos.':
      'The process node is a blue rectangle that represents calculations, assignments or data transformations.',
  'Forma: Rectángulo': 'Shape: Rectangle',
  'Color: Azul': 'Color: Blue',
  'Uso: Operaciones y cálculos': 'Use: Operations and calculations',
  'Un nodo de proceso puede realizar:\n\n• Asignaciones: edad = 25\n• Operaciones matemáticas: suma = a + b\n• Incrementos: contador = contador + 1\n• Decrementos: contador = contador - 1':
      'A process node can perform:\n\n• Assignments: age = 25\n• Math operations: sum = a + b\n• Increments: counter = counter + 1\n• Decrements: counter = counter - 1',
  'Asignación simple': 'Simple assignment',
  'Operaciones aritméticas (+, -, *, /, %)':
      'Arithmetic operations (+, -, *, /, %)',
  'Modificación de variables': 'Changing variables',
  'suma = a + b\nresultado = suma * 2': 'sum = a + b\nresult = sum * 2',
  'Distingue entre Asignación y Comparación':
      'Tell Assignment and Comparison Apart',
  'IMPORTANTE: No confundas:\n\n• = (asignación): Guarda un valor en una variable\n• == (comparación): Compara dos valores (se usa en decisiones)':
      'IMPORTANT: Don\'t confuse:\n\n• = (assignment): Stores a value in a variable\n• == (comparison): Compares two values (used in decisions)',
  'Asignación (=): Para guardar valores': 'Assignment (=): To store values',
  'Comparación (==): Para condiciones': 'Comparison (==): For conditions',
  'El proceso usa asignación (=)': 'Processes use assignment (=)',
  'Nodo de Decisión': 'Decision Node',
  'Símbolo: Rombo naranja': 'Symbol: Orange diamond',
  'Identifica el Nodo de Decisión': 'Identify the Decision Node',
  'El nodo de decisión es un rombo naranja que representa una pregunta o condición. Permite que el programa tome diferentes caminos según la respuesta.':
      'The decision node is an orange diamond that represents a question or condition. It lets the program take different paths depending on the answer.',
  'Forma: Rombo': 'Shape: Diamond',
  'Color: Naranja': 'Color: Orange',
  'Uso: Preguntas y condiciones': 'Use: Questions and conditions',
  'Salidas: Múltiples caminos (Sí/No, Verdadero/Falso)':
      'Outputs: Multiple paths (Yes/No, True/False)',
  'Tipos de Condiciones': 'Types of Conditions',
  'Puedes hacer diferentes tipos de preguntas:\n\n• Comparación: ¿edad > 18?\n• Igualdad: ¿nombre == "Juan"?\n• Rango: ¿10 < edad < 20?\n• Existencia: ¿variable existe?\n• Lógicas: ¿edad > 18 Y salario > 1000?':
      'You can ask different types of questions:\n\n• Comparison: ¿age > 18?\n• Equality: ¿name == "John"?\n• Range: ¿10 < age < 20?\n• Existence: ¿variable exists?\n• Logical: ¿age > 18 AND salary > 1000?',
  'Comparación: >, <, >=, <=': 'Comparison: >, <, >=, <=',
  'Igualdad: ==, !=': 'Equality: ==, !=',
  'Lógica: Y (&&), O (||), NO (!)': 'Logic: AND (&&), OR (||), NOT (!)',
  'Compara Operadores Lógicos': 'Compare Logical Operators',
  'Los operadores lógicos combinan condiciones:\n\n• Y (&&): Ambas condiciones deben ser verdaderas\n• O (||): Al menos una condición debe ser verdadera\n• NO (!): Invierte el resultado':
      'Logical operators combine conditions:\n\n• AND (&&): Both conditions must be true\n• OR (||): At least one condition must be true\n• NOT (!): Inverts the result',
  'Y (&&): Todas verdaderas': 'AND (&&): All true',
  'O (||): Al menos una verdadera': 'OR (||): At least one true',
  'NO (!): Invierte el resultado': 'NOT (!): Inverts the result',
  '¿edad >= 18 Y salario > 1000?\n  ↙ Sí    No ↘':
      '¿age >= 18 AND salary > 1000?\n  ↙ Yes    No ↘',
  'Nodo de Entrada': 'Input Node',
  'Símbolo: Paralelogramo verde': 'Symbol: Green parallelogram',
  'Identifica el Nodo de Entrada': 'Identify the Input Node',
  'El nodo de entrada es un paralelogramo verde inclinado hacia la derecha. Se usa para leer datos del usuario o de un archivo.':
      'The input node is a green parallelogram slanted to the right. It is used to read data from the user or from a file.',
  'Forma: Paralelogramo (→)': 'Shape: Parallelogram (→)',
  'Uso: Leer datos del usuario': 'Use: Read data from the user',
  'Tipos de Entrada': 'Types of Input',
  'Puedes leer diferentes tipos de datos:\n\n• Enteros: Leer edad\n• Decimales: Leer precio\n• Texto: Leer nombre\n• Múltiples valores: Leer a, b, c':
      'You can read different types of data:\n\n• Integers: Read age\n• Decimals: Read price\n• Text: Read name\n• Multiple values: Read a, b, c',
  'Leer un valor': 'Read one value',
  'Leer múltiples valores': 'Read multiple values',
  'Especificar tipo de dato': 'Specify the data type',
  'Leer edad\nLeer nombre, apellido': 'Read age\nRead name, surname',
  'Distingue Entrada de Salida': 'Tell Input and Output Apart',
  'No confundas:\n\n• Entrada (→): El usuario INGRESA datos\n• Salida (←): El programa MUESTRA datos':
      'Don\'t confuse:\n\n• Input (→): The user ENTERS data\n• Output (←): The program SHOWS data',
  'Entrada: Usuario → Programa': 'Input: User → Program',
  'Salida: Programa → Usuario': 'Output: Program → User',
  'Direcciones opuestas': 'Opposite directions',
  'Nodo de Salida': 'Output Node',
  'Símbolo: Paralelogramo azul': 'Symbol: Blue parallelogram',
  'Identifica el Nodo de Salida': 'Identify the Output Node',
  'El nodo de salida es un paralelogramo azul inclinado hacia la izquierda. Se usa para mostrar resultados al usuario o escribir en un archivo.':
      'The output node is a blue parallelogram slanted to the left. It is used to show results to the user or write to a file.',
  'Forma: Paralelogramo (←)': 'Shape: Parallelogram (←)',
  'Uso: Mostrar resultados': 'Use: Show results',
  'Tipos de Salida': 'Types of Output',
  'Puedes mostrar:\n\n• Mensajes: Mostrar "Hola Mundo"\n• Variables: Mostrar resultado\n• Expresiones: Mostrar a + b\n• Múltiples valores: Mostrar nombre, edad':
      'You can show:\n\n• Messages: Show "Hello World"\n• Variables: Show result\n• Expressions: Show a + b\n• Multiple values: Show name, age',
  'Mostrar mensajes': 'Show messages',
  'Mostrar variables': 'Show variables',
  'Mostrar resultados de cálculos': 'Show calculation results',
  'Mostrar "La suma es:"\nMostrar suma': 'Show "The sum is:"\nShow sum',
  'Nodo de Variable': 'Variable Node',
  'Símbolo: Hexágono morado': 'Symbol: Purple hexagon',
  'Identifica el Nodo de Variable': 'Identify the Variable Node',
  'El nodo de variable es un hexágono morado que se usa para declarar variables antes de usarlas en el programa.':
      'The variable node is a purple hexagon used to declare variables before using them in the program.',
  'Forma: Hexágono': 'Shape: Hexagon',
  'Color: Morado': 'Color: Purple',
  'Uso: Declarar variables': 'Use: Declare variables',
  'Tipos de Declaración': 'Types of Declaration',
  'Puedes declarar:\n\n• Variable simple: int edad\n• Con inicialización: int edad = 0\n• Constante: const float PI = 3.14159\n• Arreglo: int numeros[10]':
      'You can declare:\n\n• Simple variable: int age\n• With initialization: int age = 0\n• Constant: const float PI = 3.14159\n• Array: int numbers[10]',
  'Declarar sin valor inicial': 'Declare without an initial value',
  'Declarar con valor inicial': 'Declare with an initial value',
  'Declarar constantes': 'Declare constants',
  'Declarar arreglos': 'Declare arrays',
  'Compara Tipos de Datos': 'Compare Data Types',
  'Tipos de datos disponibles:\n\n• int: Números enteros (1, 2, 100)\n• float: Decimales (3.14, 2.5)\n• char: Caracteres (\'a\', \'X\')\n• bool: Verdadero/Falso\n• string: Texto ("Hola")':
      'Available data types:\n\n• int: Whole numbers (1, 2, 100)\n• float: Decimals (3.14, 2.5)\n• char: Characters (\'a\', \'X\')\n• bool: True/False\n• string: Text ("Hello")',
  'int: Enteros sin decimales': 'int: Whole numbers without decimals',
  'float/double: Números con decimales': 'float/double: Numbers with decimals',
  'char: Un solo carácter': 'char: A single character',
  'bool: true o false': 'bool: true or false',
  'int edad = 0\nfloat precio = 19.99\nchar letra = \'A\'':
      'int age = 0\nfloat price = 19.99\nchar letter = \'A\'',
  'Nodo de Preparación/Bucle': 'Preparation/Loop Node',
  'Símbolo: Hexágono amarillo': 'Symbol: Yellow hexagon',
  'Identifica el Nodo de Preparación': 'Identify the Preparation Node',
  'El nodo de preparación es un hexágono amarillo usado para inicializar contadores y configurar bucles (ciclos repetitivos).':
      'The preparation node is a yellow hexagon used to initialize counters and set up loops (repeated cycles).',
  'Color: Amarillo': 'Color: Yellow',
  'Uso: Inicialización y bucles': 'Use: Initialization and loops',
  'Tipos de Bucles': 'Types of Loops',
  'Existen diferentes formas de repetir operaciones:\n\n• FOR: Repetir un número conocido de veces\n• WHILE: Repetir mientras una condición sea verdadera\n• DO-WHILE: Repetir al menos una vez':
      'There are different ways to repeat operations:\n\n• FOR: Repeat a known number of times\n• WHILE: Repeat while a condition is true\n• DO-WHILE: Repeat at least once',
  'FOR: Número fijo de repeticiones': 'FOR: Fixed number of repetitions',
  'WHILE: Condición al inicio': 'WHILE: Condition at the start',
  'DO-WHILE: Condición al final': 'DO-WHILE: Condition at the end',
  'Distingue los Tipos de Bucle': 'Tell the Types of Loops Apart',
  'Compara las diferencias:\n\n• FOR: "Cuenta del 1 al 10"\n• WHILE: "Mientras haya datos"\n• DO-WHILE: "Hacer al menos una vez"':
      'Compare the differences:\n\n• FOR: "Count from 1 to 10"\n• WHILE: "While there is data"\n• DO-WHILE: "Do it at least once"',
  'FOR: Repeticiones contadas': 'FOR: Counted repetitions',
  'WHILE: Puede no ejecutarse': 'WHILE: It may not run at all',
  'DO-WHILE: Se ejecuta al menos una vez': 'DO-WHILE: It runs at least once',
  'FOR i = 1 TO 10\n  Mostrar i\nFIN FOR': 'FOR i = 1 TO 10\n  Show i\nEND FOR',
  'Nodo Conector': 'Connector Node',
  'Símbolo: Círculo índigo': 'Symbol: Indigo circle',
  'Identifica el Nodo Conector': 'Identify the Connector Node',
  'El nodo conector es un círculo índigo que permite dividir diagramas grandes en secciones. Conecta partes que están en diferentes áreas del diagrama.':
      'The connector node is an indigo circle that lets you divide large diagrams into sections. It connects parts that are in different areas of the diagram.',
  'Forma: Círculo': 'Shape: Circle',
  'Color: Índigo': 'Color: Indigo',
  'Uso: Conectar secciones separadas': 'Use: Connect separate sections',
  'Tipos de Conectores': 'Types of Connectors',
  'Los conectores tienen direcciones:\n\n• Entrada (←): Llega de otra sección\n• Salida (→): Va hacia otra sección\n• Bidireccional (⇄): Ambas direcciones':
      'Connectors have directions:\n\n• Input (←): Comes from another section\n• Output (→): Goes to another section\n• Two-way (⇄): Both directions',
  'Entrada: Origen de conexión': 'Input: Origin of the connection',
  'Salida: Destino de conexión': 'Output: Destination of the connection',
  'Etiqueta: Identificador común': 'Label: Common identifier',
  '→ A (en una página)\n← A (en otra página)':
      '→ A (on one page)\n← A (on another page)',
  'Reglas de los Conectores': 'Connector Rules',
  'Para usar conectores correctamente:\n\n• Usa la misma etiqueta en origen y destino\n• Debe haber al menos 2 conectores con la misma etiqueta\n• Evita ciclos infinitos':
      'To use connectors correctly:\n\n• Use the same label at the origin and the destination\n• There must be at least 2 connectors with the same label\n• Avoid infinite cycles',
  'Etiquetas coincidentes': 'Matching labels',
  'Emparejamiento correcto': 'Correct pairing',
  'Evitar bucles infinitos': 'Avoid infinite loops',
  'Nodo de Comentario': 'Comment Node',
  'Símbolo: Rectángulo con esquina doblada':
      'Symbol: Rectangle with a folded corner',
  'Identifica el Nodo de Comentario': 'Identify the Comment Node',
  'El nodo de comentario es un rectángulo amarillo con una esquina doblada. Se usa para agregar notas explicativas al diagrama sin afectar la lógica.':
      'The comment node is a yellow rectangle with a folded corner. It is used to add explanatory notes to the diagram without affecting the logic.',
  'Forma: Rectángulo con esquina doblada':
      'Shape: Rectangle with a folded corner',
  'Uso: Documentación y notas': 'Use: Documentation and notes',
  'Tipos de Comentarios': 'Types of Comments',
  'Puedes agregar:\n\n• Comentario simple: // Nota breve\n• Comentario de bloque: /* Explicación larga */\n• Comentario de sección: Para organizar\n• Nota importante: NOTA: Información crítica':
      'You can add:\n\n• Simple comment: // Short note\n• Block comment: /* Long explanation */\n• Section comment: To organize\n• Important note: NOTE: Critical information',
  'Documentar el código': 'Document the code',
  'Explicar decisiones': 'Explain decisions',
  'Organizar secciones': 'Organize sections',
  '// Este proceso calcula el total\nMOSTRAR "Hola"':
      '// This process calculates the total\nSHOW "Hello"',
  'Nodo de Subproceso': 'Subprocess Node',
  'Símbolo: Rectángulo con doble línea': 'Symbol: Rectangle with double line',
  'Identifica el Nodo de Subproceso': 'Identify the Subprocess Node',
  'El nodo de subproceso es un rectángulo morado con doble línea vertical. Representa una función o procedimiento que se define en otro lugar.':
      'The subprocess node is a purple rectangle with a double vertical line. It represents a function or procedure that is defined elsewhere.',
  'Forma: Rectángulo con líneas dobles': 'Shape: Rectangle with double lines',
  'Uso: Llamar funciones': 'Use: Call functions',
  'Tipos de Subprocesos': 'Types of Subprocesses',
  'Puedes definir:\n\n• Función sin parámetros: calcularTotal()\n• Función con parámetros: sumar(a, b)\n• Función con retorno: resultado = obtenerValor()':
      'You can define:\n\n• Function without parameters: calculateTotal()\n• Function with parameters: add(a, b)\n• Function with a return value: result = getValue()',
  'Reutilización de código': 'Code reuse',
  'Modularización': 'Modularization',
  'Parámetros y retornos': 'Parameters and return values',
  'calcularPromedio(notas)\nresultado = obtenerMaximo(lista)':
      'calculateAverage(grades)\nresult = getMaximum(list)',
  'Conexiones entre Nodos': 'Connections Between Nodes',
  'Cómo conectar los símbolos': 'How to connect the symbols',
  'Crear Conexiones': 'Create Connections',
  'Para conectar nodos:\n\n1. Mantén presionado el primer nodo\n2. Arrastra hacia el nodo destino\n3. Las flechas muestran el orden de ejecución':
      'To connect nodes:\n\n1. Press and hold the first node\n2. Drag to the destination node\n3. The arrows show the order of execution',
  'Mantener presionado': 'Press and hold',
  'Arrastrar hacia destino': 'Drag to the destination',
  'Soltar en el nodo objetivo': 'Drop on the target node',
  'Etiquetas en Conexiones': 'Labels on Connections',
  'Algunas conexiones necesitan etiquetas:\n\n• Decisiones: "Sí" / "No"\n• Condiciones: "Verdadero" / "Falso"\n• Casos múltiples: "Caso 1", "Caso 2"':
      'Some connections need labels:\n\n• Decisions: "Yes" / "No"\n• Conditions: "True" / "False"\n• Multiple cases: "Case 1", "Case 2"',
  'Etiquetar salidas de decisiones': 'Label the outputs of decisions',
  'Usar etiquetas descriptivas': 'Use descriptive labels',
  'Mantener consistencia': 'Be consistent',
  'Reglas de Conexión': 'Connection Rules',
  'Reglas importantes:\n\n• Inicio: Solo tiene salidas\n• Fin: Solo tiene entradas\n• Decisión: Debe tener múltiples salidas\n• Otros: Pueden tener entradas y salidas':
      'Important rules:\n\n• Start: It only has outputs\n• End: It only has inputs\n• Decision: It must have multiple outputs\n• Others: They can have inputs and outputs',
  'Inicio: Sin entradas': 'Start: No inputs',
  'Fin: Sin salidas': 'End: No outputs',
  'Decisión: Múltiples salidas': 'Decision: Multiple outputs',
  'Validación de Diagramas': 'Diagram Validation',
  'Verifica que tu diagrama sea correcto': 'Check that your diagram is correct',
  '¿Qué es la Validación?': 'What is Validation?',
  'La validación verifica que tu diagrama siga las reglas lógicas y estructurales de los diagramas de flujo.':
      'Validation checks that your diagram follows the logical and structural rules of flowcharts.',
  'Verificación automática': 'Automatic checking',
  'Detección de errores': 'Error detection',
  'Sugerencias de corrección': 'Suggested corrections',
  'Errores Comunes': 'Common Errors',
  'El validador detecta:\n\n• Falta de nodo de inicio o fin\n• Nodos sin conexiones\n• Decisiones sin múltiples salidas\n• Bucles infinitos\n• Conectores sin emparejar':
      'The validator detects:\n\n• Missing start or end node\n• Nodes without connections\n• Decisions without multiple outputs\n• Infinite loops\n• Unpaired connectors',
  'Errores estructurales': 'Structural errors',
  'Errores lógicos': 'Logic errors',
  'Advertencias de estilo': 'Style warnings',
  'Identificar y Corregir Errores': 'Identify and Fix Errors',
  'Cuando valides tu diagrama:\n\n1. Lee el mensaje de error\n2. Identifica el nodo problemático\n3. Corrige según las sugerencias\n4. Valida nuevamente':
      'When you validate your diagram:\n\n1. Read the error message\n2. Identify the node with the problem\n3. Fix it following the suggestions\n4. Validate again',
  'Leer mensajes con atención': 'Read messages carefully',
  'Corregir uno a uno': 'Fix them one by one',
  'Validar después de cada cambio': 'Validate after each change',
  'De diagrama a código en C': 'From diagram to C code',
  '¿Cómo se Genera el Código?': 'How is the Code Generated?',
  'La aplicación traduce automáticamente tu diagrama de flujo a código en lenguaje C funcional.':
      'The app automatically translates your flowchart into working C code.',
  'Traducción automática': 'Automatic translation',
  'Código funcional': 'Working code',
  'Listo para compilar': 'Ready to compile',
  'Del Diagrama al Código': 'From Diagram to Code',
  'Cada nodo se convierte en código C:\n\n• Proceso → Asignación o cálculo\n• Decisión → if/else\n• Entrada → scanf()\n• Salida → printf()\n• Bucle → for/while':
      'Each node becomes C code:\n\n• Process → Assignment or calculation\n• Decision → if/else\n• Input → scanf()\n• Output → printf()\n• Loop → for/while',
  'Traducción directa': 'Direct translation',
  'Estructura preservada': 'Structure preserved',
  'Sintaxis correcta': 'Correct syntax',
  'Diagrama: "Leer edad"\nCódigo:\nprintf("Ingrese edad: ");\nscanf("%d", &edad);':
      'Diagram: "Read age"\nCode:\nprintf("Enter age: ");\nscanf("%d", &age);',
  'Compara Diagrama vs Código': 'Compare Diagram and Code',
  'Aprende a relacionar:\n\n• Símbolos → Estructuras de control\n• Conexiones → Flujo de ejecución\n• Decisiones → Condicionales\n• Bucles → Ciclos repetitivos':
      'Learn to relate:\n\n• Symbols → Control structures\n• Connections → Flow of execution\n• Decisions → Conditionals\n• Loops → Repeated cycles',
  'Relación uno a uno': 'One-to-one relation',
  'Misma lógica': 'Same logic',
  'Diferente representación': 'Different representation',
};
