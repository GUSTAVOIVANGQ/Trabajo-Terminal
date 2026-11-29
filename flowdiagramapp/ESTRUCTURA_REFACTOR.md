# Estructura del código reorganizado

El código de `lib/` se reorganizó por responsabilidades. Esta es la versión
publicada en Google Play como 1.0.0 (código de versión 3). La funcionalidad
de la app es la misma: los métodos se movieron de archivo sin cambiar su
lógica y se eliminó el código que la app no usaba.

## Reglas que se siguieron

- Las capas no cambian: `models`, `services`, `compiler`, `screens`, `widgets`.
- Cada archivo original conserva su ruta y su nombre, así que los `import`
  y la documentación existente siguen siendo válidos.
- Cuando un archivo era muy grande, sus piezas se movieron a una subcarpeta
  con el mismo nombre, usando `part` / `part of`.
- Clases con estado de pantalla (`State`): se dividen en `mixin` por responsabilidad.
- Clases del compilador: se dividen en `extension` por fase interna.
- Clases de solo métodos estáticos: sus auxiliares pasan a funciones privadas.

## Dónde quedó cada cosa

| Archivo principal | Piezas |
|---|---|
| `screens/editor_screen.dart` | `screens/editor/`: historial, conexiones, nodos, conceptos, compilación, guardado, exportación, recorrido guiado, secciones visuales |
| `screens/profile_screen.dart` | `screens/profile/`: preferencias, foto, cuenta, recorrido guiado |
| `screens/admin_metrics_screen.dart` | `screens/admin_metrics/`: resumen, usuarios, analítica, exportación |
| `widgets/flow_diagram_canvas_final.dart` | `widgets/flow_diagram_canvas/`: rutas de conexión, detección de toques, pintor (auxiliares, nodos, conexiones) |
| `widgets/compiler_results_dialog.dart` | `widgets/compiler_results/`: pestañas y widgets compartidos |
| `services/template_definitions.dart` | `services/templates/`: plantillas por nivel del temario y de rendimiento |
| `models/code_generator.dart` | `models/code_generator/`: switch, ciclos, subprocesos, formato de sentencias |
| `models/diagram_validator.dart` | `models/validation/`: reglas ISO 5807, símbolos, terminales y conexiones, flujo |
| `compiler/lexical_analyzer.dart` | `compiler/lexical/` |
| `compiler/syntax_analyzer.dart` | `compiler/syntax/` |
| `compiler/semantic_analyzer.dart` | `compiler/semantic/` |
| `compiler/code_optimizer.dart` | `compiler/optimizer/` |
| `compiler/code_generator_advanced.dart` | `compiler/code_generation/` |
| `compiler/ast_nodes.dart` | `compiler/ast/` |
| `compiler/compiler_errors.dart` | `compiler/errors/` |

## Código eliminado (la app no lo cargaba)

Ningún archivo de esta lista era alcanzable desde `main.dart`:

- Sistema de ejercicios: `exercise_model`, `exercise_service`, `exercises_screen`,
  `exercise_question_screen`, `exercise_result_dialog`.
- Tutoriales interactivos antiguos: `interactive_tutorial_session_screen` y las
  carpetas `interactive_tutorials/models`, `providers` y `services`.
- Ejecución local de C: `c_execution_service`, `execution_tab`.
- Pantallas sin uso: `admin_setup_screen`, `debug_screen`, `profile_screen_new`,
  `metrics_screen`.
- Otros: `export_service`, `tutorial_event_service`, `metrics_chart_widget`,
  `optimized_canvas_improvements`, `variable_node_dialog`.
- Métodos privados sin referencias y los tutoriales `_parOImpar` y `_burbuja`,
  que estaban desactivados.
- Dependencias sin ningún `import`: `provider`, `lottie`, `confetti`, `fl_chart`.
- Archivos sueltos de la raíz (`scratch/`, scripts de parches de un solo uso) y
  pruebas que ya no compilaban porque apuntaban a archivos inexistentes.

Todo lo eliminado sigue disponible en el historial de git, en el commit
`a940bc9` y anteriores.
