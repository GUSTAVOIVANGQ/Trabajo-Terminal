import 'package:shared_preferences/shared_preferences.dart';
import '../models/tutorial_step.dart';
import '../l10n/app_text.dart';

/// Servicio para gestionar el estado y progreso del tutorial
class TutorialService {
  static const String _legacyKeyFirstTime = 'tutorial_first_time';
  static const String _keyFirstTimePrefix = 'tutorial_first_time_';
  static const String _keyCompletedTutorials = 'tutorial_completed_';

  String _resolveTutorialUserKey(String? userId) {
    if (userId == null || userId.trim().isEmpty) {
      return 'guest';
    }
    return userId.trim();
  }

  String _buildFirstTimeKey(String? userId) {
    final tutorialUserKey = _resolveTutorialUserKey(userId);
    return '$_keyFirstTimePrefix$tutorialUserKey';
  }

  /// Verifica si es la primera vez que el usuario usa la app
  Future<bool> isFirstTime({String? userId}) async {
    final prefs = await SharedPreferences.getInstance();
    final tutorialUserKey = _resolveTutorialUserKey(userId);
    final firstTimeKey = _buildFirstTimeKey(tutorialUserKey);
    final firstTimeValue = prefs.getBool(firstTimeKey);
    if (firstTimeValue != null) {
      return firstTimeValue;
    }

    // Compatibilidad con versiones anteriores solo para modo invitado.
    if (tutorialUserKey == 'guest') {
      final legacyValue = prefs.getBool(_legacyKeyFirstTime);
      if (legacyValue != null) {
        await prefs.setBool(firstTimeKey, legacyValue);
        return legacyValue;
      }
    }

    return true;
  }

  /// Marca que el usuario ya ha visto el tutorial inicial
  Future<void> markFirstTimeComplete({String? userId}) async {
    final prefs = await SharedPreferences.getInstance();
    final firstTimeKey = _buildFirstTimeKey(userId);
    await prefs.setBool(firstTimeKey, false);
    await prefs.remove(_legacyKeyFirstTime);
  }

  /// Verifica si un tutorial específico ha sido completado
  Future<bool> isTutorialCompleted(String tutorialId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('$_keyCompletedTutorials$tutorialId') ?? false;
  }

  /// Marca un tutorial como completado
  Future<void> markTutorialComplete(String tutorialId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('$_keyCompletedTutorials$tutorialId', true);
  }

  /// Reinicia el progreso del tutorial (útil para testing)
  Future<void> resetTutorialProgress() async {
    final prefs = await SharedPreferences.getInstance();
    // Limpiar todos los tutoriales completados
    final keys = prefs.getKeys();
    for (var key in keys) {
      if (key.startsWith(_keyCompletedTutorials) ||
          key.startsWith(_keyFirstTimePrefix)) {
        await prefs.remove(key);
      }
    }
    await prefs.setBool(_legacyKeyFirstTime, true);
  }

  /// Obtiene todos los tutoriales disponibles
  List<TutorialPage> getAllTutorials() {
    return [
      _getWelcomeTutorial(),
      _getBasicsTutorial(),
      _getStartNodeTutorial(),
      _getEndNodeTutorial(),
      _getProcessNodeTutorial(),
      _getDecisionNodeTutorial(),
      _getInputNodeTutorial(),
      _getOutputNodeTutorial(),
      _getVariableNodeTutorial(),
      _getLoopNodeTutorial(),
      _getConnectorNodeTutorial(),
      _getCommentNodeTutorial(),
      _getSubprocessNodeTutorial(),
      _getConnectionsTutorial(),
      _getValidationTutorial(),
      _getCodeGenerationTutorial(),
    ];
  }

  /// Tutorial de bienvenida
  TutorialPage _getWelcomeTutorial() {
    return TutorialPage(
      id: 'welcome',
      title: tr('¡Bienvenido a FlowCode!'),
      subtitle: tr('Aprende a crear algoritmos de forma visual'),
      category: TutorialCategory.welcome,
      estimatedMinutes: 3,
      steps: [
        TutorialStep(
          title: tr('¿Qué es un diagrama de flujo?'),
          description: tr(
              'Un diagrama de flujo es una representación visual de un algoritmo o proceso. Utiliza símbolos estándar conectados por flechas para mostrar el orden de las operaciones.'),
          keyPoints: [
            tr('Representación visual de algoritmos'),
            tr('Fácil de entender y comunicar'),
            tr('Ayuda a identificar errores lógicos'),
          ],
        ),
        TutorialStep(
          title: tr('¿Qué puedes hacer aquí?'),
          description: tr(
              'Con esta aplicación podrás:\n\n• Diseñar algoritmos usando símbolos visuales\n• Generar código en lenguaje C automáticamente\n• Validar la estructura de tus diagramas\n• Guardar y cargar tus proyectos'),
          keyPoints: [
            tr('Editor visual intuitivo'),
            tr('Generación automática de código'),
            tr('Validación en tiempo real'),
          ],
        ),
        TutorialStep(
          title: tr('Taxonomía de Bloom - Nivel: Comprensión'),
          description: tr(
              'Esta aplicación te ayudará a COMPRENDER los conceptos básicos de programación. Aprenderás a:\n\n• Identificar diferentes tipos de operaciones\n• Distinguir entre estructuras de control\n• Comparar diferentes enfoques algorítmicos\n• Explicar el flujo de ejecución'),
          keyPoints: [
            tr('Identificar: Reconocer símbolos y su función'),
            tr('Distinguir: Diferenciar tipos de operaciones'),
            tr('Comparar: Analizar diferentes soluciones'),
          ],
        ),
        TutorialStep(
          title: tr('¿Listo para empezar?'),
          description: tr(
              'A continuación, explorarás los conceptos básicos y cada tipo de nodo disponible. ¡Tómate tu tiempo y practica!'),
          keyPoints: [
            tr('Aprende a tu propio ritmo'),
            tr('Practica con ejemplos'),
            tr('Consulta el tutorial cuando lo necesites'),
          ],
        ),
      ],
    );
  }

  /// Tutorial de conceptos básicos
  TutorialPage _getBasicsTutorial() {
    return TutorialPage(
      id: 'basics',
      title: tr('Conceptos Básicos'),
      subtitle: tr('Fundamentos de los diagramas de flujo'),
      category: TutorialCategory.basics,
      estimatedMinutes: 5,
      steps: [
        TutorialStep(
          title: tr('Flujo de Ejecución'),
          description: tr(
              'Los diagramas de flujo se leen de arriba hacia abajo y de izquierda a derecha. El flujo de ejecución sigue las flechas que conectan los símbolos.'),
          keyPoints: [
            tr('Inicio: Todo diagrama comienza con un nodo de inicio'),
            tr('Secuencia: Las operaciones se ejecutan en orden'),
            tr('Fin: Todo diagrama termina con un nodo de fin'),
          ],
        ),
        TutorialStep(
          title: tr('Tipos de Operaciones'),
          description: tr(
              'Existen diferentes tipos de operaciones en un algoritmo:\n\n• Entrada: Recibir datos del usuario\n• Proceso: Realizar cálculos o transformaciones\n• Decisión: Elegir entre diferentes caminos\n• Salida: Mostrar resultados'),
          keyPoints: [
            tr('Entrada: Leer datos'),
            tr('Proceso: Calcular'),
            tr('Decisión: Elegir'),
            tr('Salida: Mostrar'),
          ],
        ),
        TutorialStep(
          title: tr('Conexiones'),
          description: tr(
              'Las flechas conectan los símbolos y muestran el orden de ejecución. Cada flecha puede tener una etiqueta que indica una condición o el tipo de salida.'),
          keyPoints: [
            tr('Las flechas indican el orden'),
            tr('Las etiquetas especifican condiciones'),
            tr('Todo nodo debe estar conectado'),
          ],
        ),
      ],
    );
  }

  /// Tutorial del nodo de inicio
  TutorialPage _getStartNodeTutorial() {
    return TutorialPage(
      id: 'node_start',
      title: tr('Nodo de Inicio'),
      subtitle: tr('Símbolo: Óvalo verde'),
      category: TutorialCategory.nodes,
      estimatedMinutes: 2,
      steps: [
        TutorialStep(
          title: tr('Identifica el Nodo de Inicio'),
          description: tr(
              'El nodo de inicio es un óvalo verde que marca el comienzo de tu algoritmo. Es el primer símbolo que se ejecuta.'),
          nodeType: 'start',
          keyPoints: [
            tr('Forma: Óvalo'),
            tr('Color: Verde'),
            tr('Posición: Al principio del diagrama'),
            tr('Conexiones: Solo tiene salidas, no entradas'),
          ],
        ),
        TutorialStep(
          title: tr('Reglas del Nodo de Inicio'),
          description: tr(
              'Todo diagrama DEBE tener exactamente un nodo de inicio. No puede tener más de uno ni puede faltar.'),
          keyPoints: [
            tr('Obligatorio: Debe existir'),
            tr('Único: Solo uno por diagrama'),
            tr('Sin entradas: No recibe conexiones de entrada'),
          ],
          example: tr('INICIO\n  ↓\n(siguiente operación)'),
        ),
      ],
    );
  }

  /// Tutorial del nodo de fin
  TutorialPage _getEndNodeTutorial() {
    return TutorialPage(
      id: 'node_end',
      title: tr('Nodo de Fin'),
      subtitle: tr('Símbolo: Óvalo rojo'),
      category: TutorialCategory.nodes,
      estimatedMinutes: 2,
      steps: [
        TutorialStep(
          title: tr('Identifica el Nodo de Fin'),
          description: tr(
              'El nodo de fin es un óvalo rojo que marca el final de tu algoritmo. Indica que el programa ha terminado.'),
          nodeType: 'end',
          keyPoints: [
            tr('Forma: Óvalo'),
            tr('Color: Rojo'),
            tr('Posición: Al final del diagrama'),
            tr('Conexiones: Solo tiene entradas, no salidas'),
          ],
        ),
        TutorialStep(
          title: tr('Reglas del Nodo de Fin'),
          description: tr(
              'Todo diagrama DEBE tener al menos un nodo de fin. Puede tener varios si hay múltiples puntos de salida.'),
          keyPoints: [
            tr('Obligatorio: Debe existir al menos uno'),
            tr('Múltiple: Puede haber varios'),
            tr('Sin salidas: No tiene conexiones de salida'),
          ],
          example: tr('(operación anterior)\n  ↓\n FIN'),
        ),
      ],
    );
  }

  /// Tutorial del nodo de proceso
  TutorialPage _getProcessNodeTutorial() {
    return TutorialPage(
      id: 'node_process',
      title: tr('Nodo de Proceso'),
      subtitle: tr('Símbolo: Rectángulo azul'),
      category: TutorialCategory.nodes,
      estimatedMinutes: 4,
      steps: [
        TutorialStep(
          title: tr('Identifica el Nodo de Proceso'),
          description: tr(
              'El nodo de proceso es un rectángulo azul que representa operaciones de cálculo, asignaciones o transformaciones de datos.'),
          nodeType: 'process',
          keyPoints: [
            tr('Forma: Rectángulo'),
            tr('Color: Azul'),
            tr('Uso: Operaciones y cálculos'),
          ],
        ),
        TutorialStep(
          title: tr('Tipos de Operaciones'),
          description: tr(
              'Un nodo de proceso puede realizar:\n\n• Asignaciones: edad = 25\n• Operaciones matemáticas: suma = a + b\n• Incrementos: contador = contador + 1\n• Decrementos: contador = contador - 1'),
          keyPoints: [
            tr('Asignación simple'),
            tr('Operaciones aritméticas (+, -, *, /, %)'),
            tr('Modificación de variables'),
          ],
          example: tr('suma = a + b\nresultado = suma * 2'),
        ),
        TutorialStep(
          title: tr('Distingue entre Asignación y Comparación'),
          description: tr(
              'IMPORTANTE: No confundas:\n\n• = (asignación): Guarda un valor en una variable\n• == (comparación): Compara dos valores (se usa en decisiones)'),
          keyPoints: [
            tr('Asignación (=): Para guardar valores'),
            tr('Comparación (==): Para condiciones'),
            tr('El proceso usa asignación (=)'),
          ],
        ),
      ],
    );
  }

  /// Tutorial del nodo de decisión
  TutorialPage _getDecisionNodeTutorial() {
    return TutorialPage(
      id: 'node_decision',
      title: tr('Nodo de Decisión'),
      subtitle: tr('Símbolo: Rombo naranja'),
      category: TutorialCategory.nodes,
      estimatedMinutes: 5,
      steps: [
        TutorialStep(
          title: tr('Identifica el Nodo de Decisión'),
          description: tr(
              'El nodo de decisión es un rombo naranja que representa una pregunta o condición. Permite que el programa tome diferentes caminos según la respuesta.'),
          nodeType: 'decision',
          keyPoints: [
            tr('Forma: Rombo'),
            tr('Color: Naranja'),
            tr('Uso: Preguntas y condiciones'),
            tr('Salidas: Múltiples caminos (Sí/No, Verdadero/Falso)'),
          ],
        ),
        TutorialStep(
          title: tr('Tipos de Condiciones'),
          description: tr(
              'Puedes hacer diferentes tipos de preguntas:\n\n• Comparación: ¿edad > 18?\n• Igualdad: ¿nombre == "Juan"?\n• Rango: ¿10 < edad < 20?\n• Existencia: ¿variable existe?\n• Lógicas: ¿edad > 18 Y salario > 1000?'),
          keyPoints: [
            tr('Comparación: >, <, >=, <='),
            tr('Igualdad: ==, !='),
            tr('Lógica: Y (&&), O (||), NO (!)'),
          ],
        ),
        TutorialStep(
          title: tr('Compara Operadores Lógicos'),
          description: tr(
              'Los operadores lógicos combinan condiciones:\n\n• Y (&&): Ambas condiciones deben ser verdaderas\n• O (||): Al menos una condición debe ser verdadera\n• NO (!): Invierte el resultado'),
          keyPoints: [
            tr('Y (&&): Todas verdaderas'),
            tr('O (||): Al menos una verdadera'),
            tr('NO (!): Invierte el resultado'),
          ],
          example: tr('¿edad >= 18 Y salario > 1000?\n  ↙ Sí    No ↘'),
        ),
      ],
    );
  }

  /// Tutorial del nodo de entrada
  TutorialPage _getInputNodeTutorial() {
    return TutorialPage(
      id: 'node_input',
      title: tr('Nodo de Entrada'),
      subtitle: tr('Símbolo: Paralelogramo verde'),
      category: TutorialCategory.nodes,
      estimatedMinutes: 3,
      steps: [
        TutorialStep(
          title: tr('Identifica el Nodo de Entrada'),
          description: tr(
              'El nodo de entrada es un paralelogramo verde inclinado hacia la derecha. Se usa para leer datos del usuario o de un archivo.'),
          nodeType: 'input',
          keyPoints: [
            tr('Forma: Paralelogramo (→)'),
            tr('Color: Verde'),
            tr('Uso: Leer datos del usuario'),
          ],
        ),
        TutorialStep(
          title: tr('Tipos de Entrada'),
          description: tr(
              'Puedes leer diferentes tipos de datos:\n\n• Enteros: Leer edad\n• Decimales: Leer precio\n• Texto: Leer nombre\n• Múltiples valores: Leer a, b, c'),
          keyPoints: [
            tr('Leer un valor'),
            tr('Leer múltiples valores'),
            tr('Especificar tipo de dato'),
          ],
          example: tr('Leer edad\nLeer nombre, apellido'),
        ),
        TutorialStep(
          title: tr('Distingue Entrada de Salida'),
          description: tr(
              'No confundas:\n\n• Entrada (→): El usuario INGRESA datos\n• Salida (←): El programa MUESTRA datos'),
          keyPoints: [
            tr('Entrada: Usuario → Programa'),
            tr('Salida: Programa → Usuario'),
            tr('Direcciones opuestas'),
          ],
        ),
      ],
    );
  }

  /// Tutorial del nodo de salida
  TutorialPage _getOutputNodeTutorial() {
    return TutorialPage(
      id: 'node_output',
      title: tr('Nodo de Salida'),
      subtitle: tr('Símbolo: Paralelogramo azul'),
      category: TutorialCategory.nodes,
      estimatedMinutes: 3,
      steps: [
        TutorialStep(
          title: tr('Identifica el Nodo de Salida'),
          description: tr(
              'El nodo de salida es un paralelogramo azul inclinado hacia la izquierda. Se usa para mostrar resultados al usuario o escribir en un archivo.'),
          nodeType: 'output',
          keyPoints: [
            tr('Forma: Paralelogramo (←)'),
            tr('Color: Azul'),
            tr('Uso: Mostrar resultados'),
          ],
        ),
        TutorialStep(
          title: tr('Tipos de Salida'),
          description: tr(
              'Puedes mostrar:\n\n• Mensajes: Mostrar "Hola Mundo"\n• Variables: Mostrar resultado\n• Expresiones: Mostrar a + b\n• Múltiples valores: Mostrar nombre, edad'),
          keyPoints: [
            tr('Mostrar mensajes'),
            tr('Mostrar variables'),
            tr('Mostrar resultados de cálculos'),
          ],
          example: tr('Mostrar "La suma es:"\nMostrar suma'),
        ),
      ],
    );
  }

  /// Tutorial del nodo de variable
  TutorialPage _getVariableNodeTutorial() {
    return TutorialPage(
      id: 'node_variable',
      title: tr('Nodo de Variable'),
      subtitle: tr('Símbolo: Hexágono morado'),
      category: TutorialCategory.nodes,
      estimatedMinutes: 4,
      steps: [
        TutorialStep(
          title: tr('Identifica el Nodo de Variable'),
          description: tr(
              'El nodo de variable es un hexágono morado que se usa para declarar variables antes de usarlas en el programa.'),
          nodeType: 'variable',
          keyPoints: [
            tr('Forma: Hexágono'),
            tr('Color: Morado'),
            tr('Uso: Declarar variables'),
          ],
        ),
        TutorialStep(
          title: tr('Tipos de Declaración'),
          description: tr(
              'Puedes declarar:\n\n• Variable simple: int edad\n• Con inicialización: int edad = 0\n• Constante: const float PI = 3.14159\n• Arreglo: int numeros[10]'),
          keyPoints: [
            tr('Declarar sin valor inicial'),
            tr('Declarar con valor inicial'),
            tr('Declarar constantes'),
            tr('Declarar arreglos'),
          ],
        ),
        TutorialStep(
          title: tr('Compara Tipos de Datos'),
          description: tr(
              'Tipos de datos disponibles:\n\n• int: Números enteros (1, 2, 100)\n• float: Decimales (3.14, 2.5)\n• char: Caracteres (\'a\', \'X\')\n• bool: Verdadero/Falso\n• string: Texto ("Hola")'),
          keyPoints: [
            tr('int: Enteros sin decimales'),
            tr('float/double: Números con decimales'),
            tr('char: Un solo carácter'),
            tr('bool: true o false'),
          ],
          example: tr('int edad = 0\nfloat precio = 19.99\nchar letra = \'A\''),
        ),
      ],
    );
  }

  /// Tutorial del nodo de bucle
  TutorialPage _getLoopNodeTutorial() {
    return TutorialPage(
      id: 'node_loop',
      title: tr('Nodo de Preparación/Bucle'),
      subtitle: tr('Símbolo: Hexágono amarillo'),
      category: TutorialCategory.nodes,
      estimatedMinutes: 5,
      steps: [
        TutorialStep(
          title: tr('Identifica el Nodo de Preparación'),
          description: tr(
              'El nodo de preparación es un hexágono amarillo usado para inicializar contadores y configurar bucles (ciclos repetitivos).'),
          nodeType: 'loop',
          keyPoints: [
            tr('Forma: Hexágono'),
            tr('Color: Amarillo'),
            tr('Uso: Inicialización y bucles'),
          ],
        ),
        TutorialStep(
          title: tr('Tipos de Bucles'),
          description: tr(
              'Existen diferentes formas de repetir operaciones:\n\n• FOR: Repetir un número conocido de veces\n• WHILE: Repetir mientras una condición sea verdadera\n• DO-WHILE: Repetir al menos una vez'),
          keyPoints: [
            tr('FOR: Número fijo de repeticiones'),
            tr('WHILE: Condición al inicio'),
            tr('DO-WHILE: Condición al final'),
          ],
        ),
        TutorialStep(
          title: tr('Distingue los Tipos de Bucle'),
          description: tr(
              'Compara las diferencias:\n\n• FOR: "Cuenta del 1 al 10"\n• WHILE: "Mientras haya datos"\n• DO-WHILE: "Hacer al menos una vez"'),
          keyPoints: [
            tr('FOR: Repeticiones contadas'),
            tr('WHILE: Puede no ejecutarse'),
            tr('DO-WHILE: Se ejecuta al menos una vez'),
          ],
          example: tr('FOR i = 1 TO 10\n  Mostrar i\nFIN FOR'),
        ),
      ],
    );
  }

  /// Tutorial del nodo conector
  TutorialPage _getConnectorNodeTutorial() {
    return TutorialPage(
      id: 'node_connector',
      title: tr('Nodo Conector'),
      subtitle: tr('Símbolo: Círculo índigo'),
      category: TutorialCategory.nodes,
      estimatedMinutes: 3,
      steps: [
        TutorialStep(
          title: tr('Identifica el Nodo Conector'),
          description: tr(
              'El nodo conector es un círculo índigo que permite dividir diagramas grandes en secciones. Conecta partes que están en diferentes áreas del diagrama.'),
          nodeType: 'connector',
          keyPoints: [
            tr('Forma: Círculo'),
            tr('Color: Índigo'),
            tr('Uso: Conectar secciones separadas'),
          ],
        ),
        TutorialStep(
          title: tr('Tipos de Conectores'),
          description: tr(
              'Los conectores tienen direcciones:\n\n• Entrada (←): Llega de otra sección\n• Salida (→): Va hacia otra sección\n• Bidireccional (⇄): Ambas direcciones'),
          keyPoints: [
            tr('Entrada: Origen de conexión'),
            tr('Salida: Destino de conexión'),
            tr('Etiqueta: Identificador común'),
          ],
          example: tr('→ A (en una página)\n← A (en otra página)'),
        ),
        TutorialStep(
          title: tr('Reglas de los Conectores'),
          description: tr(
              'Para usar conectores correctamente:\n\n• Usa la misma etiqueta en origen y destino\n• Debe haber al menos 2 conectores con la misma etiqueta\n• Evita ciclos infinitos'),
          keyPoints: [
            tr('Etiquetas coincidentes'),
            tr('Emparejamiento correcto'),
            tr('Evitar bucles infinitos'),
          ],
        ),
      ],
    );
  }

  /// Tutorial del nodo de comentario
  TutorialPage _getCommentNodeTutorial() {
    return TutorialPage(
      id: 'node_comment',
      title: tr('Nodo de Comentario'),
      subtitle: tr('Símbolo: Rectángulo con esquina doblada'),
      category: TutorialCategory.nodes,
      estimatedMinutes: 2,
      steps: [
        TutorialStep(
          title: tr('Identifica el Nodo de Comentario'),
          description: tr(
              'El nodo de comentario es un rectángulo amarillo con una esquina doblada. Se usa para agregar notas explicativas al diagrama sin afectar la lógica.'),
          nodeType: 'comment',
          keyPoints: [
            tr('Forma: Rectángulo con esquina doblada'),
            tr('Color: Amarillo'),
            tr('Uso: Documentación y notas'),
          ],
        ),
        TutorialStep(
          title: tr('Tipos de Comentarios'),
          description: tr(
              'Puedes agregar:\n\n• Comentario simple: // Nota breve\n• Comentario de bloque: /* Explicación larga */\n• Comentario de sección: Para organizar\n• Nota importante: NOTA: Información crítica'),
          keyPoints: [
            tr('Documentar el código'),
            tr('Explicar decisiones'),
            tr('Organizar secciones'),
          ],
          example: tr('// Este proceso calcula el total\nMOSTRAR "Hola"'),
        ),
      ],
    );
  }

  /// Tutorial del nodo de subproceso
  TutorialPage _getSubprocessNodeTutorial() {
    return TutorialPage(
      id: 'node_subprocess',
      title: tr('Nodo de Subproceso'),
      subtitle: tr('Símbolo: Rectángulo con doble línea'),
      category: TutorialCategory.nodes,
      estimatedMinutes: 3,
      steps: [
        TutorialStep(
          title: tr('Identifica el Nodo de Subproceso'),
          description: tr(
              'El nodo de subproceso es un rectángulo morado con doble línea vertical. Representa una función o procedimiento que se define en otro lugar.'),
          nodeType: 'subprocess',
          keyPoints: [
            tr('Forma: Rectángulo con líneas dobles'),
            tr('Color: Morado'),
            tr('Uso: Llamar funciones'),
          ],
        ),
        TutorialStep(
          title: tr('Tipos de Subprocesos'),
          description: tr(
              'Puedes definir:\n\n• Función sin parámetros: calcularTotal()\n• Función con parámetros: sumar(a, b)\n• Función con retorno: resultado = obtenerValor()'),
          keyPoints: [
            tr('Reutilización de código'),
            tr('Modularización'),
            tr('Parámetros y retornos'),
          ],
          example:
              tr('calcularPromedio(notas)\nresultado = obtenerMaximo(lista)'),
        ),
      ],
    );
  }

  /// Tutorial de conexiones
  TutorialPage _getConnectionsTutorial() {
    return TutorialPage(
      id: 'connections',
      title: tr('Conexiones entre Nodos'),
      subtitle: tr('Cómo conectar los símbolos'),
      category: TutorialCategory.connections,
      estimatedMinutes: 4,
      steps: [
        TutorialStep(
          title: tr('Crear Conexiones'),
          description: tr(
              'Para conectar nodos:\n\n1. Mantén presionado el primer nodo\n2. Arrastra hacia el nodo destino\n3. Las flechas muestran el orden de ejecución'),
          keyPoints: [
            tr('Mantener presionado'),
            tr('Arrastrar hacia destino'),
            tr('Soltar en el nodo objetivo'),
          ],
        ),
        TutorialStep(
          title: tr('Etiquetas en Conexiones'),
          description: tr(
              'Algunas conexiones necesitan etiquetas:\n\n• Decisiones: "Sí" / "No"\n• Condiciones: "Verdadero" / "Falso"\n• Casos múltiples: "Caso 1", "Caso 2"'),
          keyPoints: [
            tr('Etiquetar salidas de decisiones'),
            tr('Usar etiquetas descriptivas'),
            tr('Mantener consistencia'),
          ],
        ),
        TutorialStep(
          title: tr('Reglas de Conexión'),
          description: tr(
              'Reglas importantes:\n\n• Inicio: Solo tiene salidas\n• Fin: Solo tiene entradas\n• Decisión: Debe tener múltiples salidas\n• Otros: Pueden tener entradas y salidas'),
          keyPoints: [
            tr('Inicio: Sin entradas'),
            tr('Fin: Sin salidas'),
            tr('Decisión: Múltiples salidas'),
          ],
        ),
      ],
    );
  }

  /// Tutorial de validación
  TutorialPage _getValidationTutorial() {
    return TutorialPage(
      id: 'validation',
      title: tr('Validación de Diagramas'),
      subtitle: tr('Verifica que tu diagrama sea correcto'),
      category: TutorialCategory.validation,
      estimatedMinutes: 4,
      steps: [
        TutorialStep(
          title: tr('¿Qué es la Validación?'),
          description: tr(
              'La validación verifica que tu diagrama siga las reglas lógicas y estructurales de los diagramas de flujo.'),
          keyPoints: [
            tr('Verificación automática'),
            tr('Detección de errores'),
            tr('Sugerencias de corrección'),
          ],
        ),
        TutorialStep(
          title: tr('Errores Comunes'),
          description: tr(
              'El validador detecta:\n\n• Falta de nodo de inicio o fin\n• Nodos sin conexiones\n• Decisiones sin múltiples salidas\n• Bucles infinitos\n• Conectores sin emparejar'),
          keyPoints: [
            tr('Errores estructurales'),
            tr('Errores lógicos'),
            tr('Advertencias de estilo'),
          ],
        ),
        TutorialStep(
          title: tr('Identificar y Corregir Errores'),
          description: tr(
              'Cuando valides tu diagrama:\n\n1. Lee el mensaje de error\n2. Identifica el nodo problemático\n3. Corrige según las sugerencias\n4. Valida nuevamente'),
          keyPoints: [
            tr('Leer mensajes con atención'),
            tr('Corregir uno a uno'),
            tr('Validar después de cada cambio'),
          ],
        ),
      ],
    );
  }

  /// Tutorial de generación de código
  TutorialPage _getCodeGenerationTutorial() {
    return TutorialPage(
      id: 'code_generation',
      title: tr('Generación de Código'),
      subtitle: tr('De diagrama a código en C'),
      category: TutorialCategory.codeGeneration,
      estimatedMinutes: 4,
      steps: [
        TutorialStep(
          title: tr('¿Cómo se Genera el Código?'),
          description: tr(
              'La aplicación traduce automáticamente tu diagrama de flujo a código en lenguaje C funcional.'),
          keyPoints: [
            tr('Traducción automática'),
            tr('Código funcional'),
            tr('Listo para compilar'),
          ],
        ),
        TutorialStep(
          title: tr('Del Diagrama al Código'),
          description: tr(
              'Cada nodo se convierte en código C:\n\n• Proceso → Asignación o cálculo\n• Decisión → if/else\n• Entrada → scanf()\n• Salida → printf()\n• Bucle → for/while'),
          keyPoints: [
            tr('Traducción directa'),
            tr('Estructura preservada'),
            tr('Sintaxis correcta'),
          ],
          example: tr('Diagrama: "Leer edad"\nCódigo:\nprintf("Ingrese edad: ");\nscanf("%d", &edad);'),
        ),
        TutorialStep(
          title: tr('Compara Diagrama vs Código'),
          description: tr(
              'Aprende a relacionar:\n\n• Símbolos → Estructuras de control\n• Conexiones → Flujo de ejecución\n• Decisiones → Condicionales\n• Bucles → Ciclos repetitivos'),
          keyPoints: [
            tr('Relación uno a uno'),
            tr('Misma lógica'),
            tr('Diferente representación'),
          ],
        ),
      ],
    );
  }
}
