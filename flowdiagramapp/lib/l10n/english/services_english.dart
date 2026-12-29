/// Resultados del compilador, métricas, cuentas y exportación.
const Map<String, String> servicesEnglish = {
  'General': 'Overview',
  'Léxico': 'Lexical',
  'Sintáctico': 'Syntactic',
  'Semántico': 'Semantic',
  'Optimización': 'Optimization',
  'Código': 'Code',
  'Ejecutar': 'Run',
  'Validación Estructural con Errores': 'Structural Validation with Errors',
  'Compilación Exitosa': 'Compilation Successful',
  'Compilación con Errores': 'Compilation with Errors',
  'Tiempo total: {0}ms': 'Total time: {0}ms',
  'Insertar código': 'Insert code',
  'Reporte copiado al portapapeles': 'Report copied to the clipboard',
  'Copiar Reporte': 'Copy Report',
  'La validación estructural falló. Corrige los errores antes de ejecutar el análisis léxico.':
      'The structural validation failed. Fix the errors before running the lexical analysis.',
  'No hay resultados de análisis léxico':
      'There are no lexical analysis results',
  '📊 Resumen del Análisis Léxico': '📊 Lexical Analysis Summary',
  'Identificadores': 'Identifiers',
  'Literales': 'Literals',
  'Operadores': 'Operators',
  '🔤 Flujo de Tokens': '🔤 Token Stream',
  '📦 Tokens por Nodo': '📦 Tokens per Node',
  'Nodo: {0}': 'Node: {0}',
  '{0} tokens • {1}': '{0} tokens • {1}',
  'La validación estructural falló. Corrige los errores antes de ejecutar el análisis sintáctico.':
      'The structural validation failed. Fix the errors before running the syntactic analysis.',
  'No hay resultados de análisis sintáctico':
      'There are no syntactic analysis results',
  '📊 Resumen del Análisis Sintáctico': '📊 Syntactic Analysis Summary',
  'Nodos AST': 'AST Nodes',
  'Expresiones': 'Expressions',
  'Sentencias': 'Statements',
  'Errores': 'Errors',
  '🌳 Árbol de Sintaxis Abstracta (AST)': '🌳 Abstract Syntax Tree (AST)',
  '📋 Análisis por Nodo': '📋 Analysis per Node',
  'Sintaxis válida - {0} sentencias': 'Valid syntax - {0} statements',
  'AST': 'AST',
  'La validación estructural falló. Corrige los errores antes de ejecutar el análisis semántico.':
      'The structural validation failed. Fix the errors before running the semantic analysis.',
  'No hay resultados de análisis semántico':
      'There are no semantic analysis results',
  '📊 Resumen del Análisis Semántico': '📊 Semantic Analysis Summary',
  'Símbolos': 'Symbols',
  'Variables': 'Variables',
  'Advertencias': 'Warnings',
  '📋 Tabla de Símbolos': '📋 Symbol Table',
  'Categoría': 'Category',
  'Inicializado': 'Initialized',
  'Usado': 'Used',
  'Scope': 'Scope',
  'Global': 'Global',
  'Local': 'Local',
  '❌ Errores Semánticos': '❌ Semantic Errors',
  '⚠️ Advertencias': '⚠️ Warnings',
  'La validación estructural falló. Corrige los errores antes de ejecutar las optimizaciones.':
      'The structural validation failed. Fix the errors before running the optimizations.',
  'Optimización no ejecutada\n(nivel de optimización = 0)':
      'Optimization not run\n(optimization level = 0)',
  '📊 Resumen de Optimización': '📊 Optimization Summary',
  'Const. Plegadas': 'Folded Const.',
  'Cód. Muerto': 'Dead Code',
  'Simplificadas': 'Simplified',
  'Flujo Ctrl.': 'Control Flow',
  'Reducción': 'Reduction',
  '🔄 Pasadas de Optimización': '🔄 Optimization Passes',
  '📋 Cambios Aplicados': '📋 Applied Changes',
  'Generación de código detenida debido a errores en la validación estructural.':
      'Code generation stopped because of errors in the structural validation.',
  'Generación de código pendiente (Fase 5)':
      'Code generation pending (Phase 5)',
  'Código C Generado': 'Generated C Code',
  'Código copiado al portapapeles': 'Code copied to the clipboard',
  'Copiar': 'Copy',
  '🔎 Validación Estructural (Fase 0)': '🔎 Structural Validation (Phase 0)',
  'Validación estructural ✓': 'Structural validation ✓',
  'Errores ({0})': 'Errors ({0})',
  'Advertencias ({0})': 'Warnings ({0})',
  '📊 Métricas de Compilación': '📊 Compilation Metrics',
  'Nodos': 'Nodes',
  '⏱️ Tiempos por Fase': '⏱️ Time per Phase',
  '📋 Log de Compilación': '📋 Compilation Log',
  '❌ Errores': '❌ Errors',
  '{0}: {1}ms': '{0}: {1}ms',
  'En el nodo: {0}': 'In node: {0}',
  'En el nodo: {0} (línea {1})': 'In node: {0} (line {1})',
  'Código inyectado en OnlineGDB': 'Code inserted in OnlineGDB',
  'Cargando OnlineGDB…': 'Loading OnlineGDB…',
  'El código generado se insertará automáticamente':
      'The generated code will be inserted automatically',
  '¡Vaya! Sin conexión': 'Oops! No connection',
  'Parece que perdiste la conexión a internet.\nConéctate para ejecutar tu código en OnlineGDB.':
      'It looks like you lost your internet connection.\nConnect to run your code in OnlineGDB.',
  'Reintentar conexión': 'Retry connection',
  'Copiar código C en su lugar': 'Copy the C code instead',
  'Error al cargar OnlineGDB. {0}': 'Error loading OnlineGDB. {0}',
  'Reintentar': 'Retry',
  'Compilación con errores': 'Compilation with errors',
  'Corrige los errores del compilador antes de\nejecutar en OnlineGDB.':
      'Fix the compiler errors before\nrunning in OnlineGDB.',
  'Copiar código C': 'Copy C code',
  'Sin conexión a internet. Si ya iniciaste sesión antes, usa "Continuar última sesión" para trabajar offline.':
      'No internet connection. If you have signed in before, use "Continue last session" to work offline.',
  'Error al iniciar sesión': 'Error signing in',
  'Error al iniciar sesión: {0}': 'Error signing in: {0}',
  'No hay sesión guardada. Conéctate a internet para iniciar sesión.':
      'There is no saved session. Connect to the internet to sign in.',
  'La sesión expiró. Conéctate a internet para iniciar sesión nuevamente.':
      'The session expired. Connect to the internet to sign in again.',
  'Los datos de sesión no coinciden. Inicia sesión nuevamente.':
      'The session data does not match. Sign in again.',
  'Se requiere conexión a internet para registrar un nuevo usuario':
      'An internet connection is required to register a new user',
  'Error al crear usuario': 'Error creating the user',
  'Error al registrar usuario: {0}': 'Error registering the user: {0}',
  'Se requiere conexión a internet para eliminar la cuenta':
      'An internet connection is required to delete the account',
  'No hay usuario autenticado': 'There is no authenticated user',
  'Los usuarios invitados no tienen cuenta que eliminar. Cierra sesión para salir.':
      'Guest users have no account to delete. Sign out to leave.',
  'No se puede verificar el email del usuario':
      'The user\'s email could not be verified',
  'Verificando credenciales...': 'Checking credentials...',
  'Eliminando diagramas sincronizados...': 'Deleting synced diagrams...',
  'Eliminando datos de usuario...': 'Deleting user data...',
  'Eliminando datos de uso...': 'Deleting usage data...',
  'Eliminando cuenta de autenticación...':
      'Deleting the authentication account...',
  'Limpiando datos locales...': 'Clearing local data...',
  'Cuenta eliminada exitosamente': 'Account deleted successfully',
  'Contraseña incorrecta. Verifica e intenta de nuevo.':
      'Wrong password. Check it and try again.',
  'Por seguridad, cierra sesión e inicia sesión nuevamente antes de eliminar tu cuenta.':
      'For your security, sign out and sign in again before deleting your account.',
  'Demasiados intentos. Espera un momento e intenta de nuevo.':
      'Too many attempts. Wait a moment and try again.',
  'Error de autenticación: {0}': 'Authentication error: {0}',
  'Error al eliminar cuenta: {0}': 'Error deleting the account: {0}',
  'Se requiere conexión a internet para actualizar tu nombre.':
      'An internet connection is required to update your name.',
  'Los usuarios invitados no pueden cambiar su nombre.':
      'Guest users cannot change their name.',
  'Error al actualizar el nombre: {0}': 'Error updating the name: {0}',
  'Se requiere conexión a internet para sincronizar':
      'An internet connection is required to sync',
  'No hay usuario autenticado en Firebase':
      'There is no authenticated user in Firebase',
  'Error al sincronizar usuario: {0}': 'Error syncing the user: {0}',
  'Sin conexión a internet': 'No internet connection',
  'No existe una cuenta con este correo electrónico.':
      'There is no account with this email.',
  'Contraseña incorrecta.': 'Wrong password.',
  'El formato del correo electrónico no es válido.':
      'The email format is not valid.',
  'Esta cuenta ha sido deshabilitada.': 'This account has been disabled.',
  'Demasiados intentos fallidos. Intenta más tarde.':
      'Too many failed attempts. Try again later.',
  'El correo ya está registrado. Intenta iniciar sesión.':
      'This email is already registered. Try signing in.',
  'El método de autenticación no está habilitado.':
      'This sign-in method is not enabled.',
  'Error de red. Verifica tu conexión a internet.':
      'Network error. Check your internet connection.',
  'Permisos de almacenamiento denegados. Por favor, habilita los permisos en Configuración de la app.':
      'Storage permissions denied. Please enable the permissions in the app settings.',
  'Error al decodificar imagen PNG': 'Error decoding the PNG image',
  'Generado: {0}': 'Generated: {0}',
  'Diagrama de Flujo - {0}': 'Flowchart - {0}',
  'PDF generado y enviado al sistema para guardar/compartir':
      'PDF generated and sent to the system to save/share',
  'El código a exportar está vacío': 'The code to export is empty',
  'Error al exportar archivo .c: {0}': 'Error exporting the .c file: {0}',
  'Error al exportar proyecto JSON: {0}':
      'Error exporting the JSON project: {0}',
  'El archivo no es un proyecto válido de FlowCode.':
      'The file is not a valid FlowCode project.',
  'Proyecto importado': 'Imported project',
  'Nodo fuente no encontrado: {0}': 'Source node not found: {0}',
  'Nodo destino no encontrado: {0}': 'Target node not found: {0}',
  'Error al importar proyecto: {0}': 'Error importing the project: {0}',
  'El código a compartir está vacío': 'The code to share is empty',
  'Código C generado por FlowCode: {0}': 'C code generated by FlowCode: {0}',
  'FlowCode - Código C - {0}': 'FlowCode - C code - {0}',
  'Permisos no requeridos en esta plataforma':
      'No permissions are required on this platform',
  'Android 13+: Las imágenes se guardarán en Galería > FlowDiagramApp':
      'Android 13+: Images will be saved in Gallery > FlowDiagramApp',
  'Android 10+: Las imágenes se guardarán en Galería > FlowDiagramApp':
      'Android 10+: Images will be saved in Gallery > FlowDiagramApp',
  'Permisos de almacenamiento concedidos': 'Storage permissions granted',
  'Se requieren permisos de almacenamiento': 'Storage permissions are required',
  'Galería > Pictures > FlowDiagramApp': 'Gallery > Pictures > FlowDiagramApp',
  'Imágenes: Galería > FlowDiagramApp\nPDF y Código: Carpeta de Descargas (Downloads)':
      'Images: Gallery > FlowDiagramApp\nPDF and Code: Downloads folder',
  'Carpeta de descargas o documentos del sistema':
      'Downloads folder or system documents',
  'Error al convertir imagen renderizada a bytes PNG':
      'Error converting the rendered image to PNG bytes',
  'Usuario no autenticado': 'User not authenticated',
  'Subidos: {0}, Descargados: {1}, Conflictos: {2}':
      'Uploaded: {0}, Downloaded: {1}, Conflicts: {2}',
  'Los usuarios invitados no pueden sincronizar. Inicia sesión con una cuenta.':
      'Guest users cannot sync. Sign in with an account.',
  'Error subiendo {0}: {1}': 'Error uploading {0}: {1}',
  'Error actualizando {0}: {1}': 'Error updating {0}: {1}',
  'Error descargando {0}: {1}': 'Error downloading {0}: {1}',
  'Error descargando diagrama desde Firebase: {0}':
      'Error downloading a diagram from Firebase: {0}',
  'Error general de sincronización: {0}': 'General sync error: {0}',
  'Los usuarios invitados no pueden sincronizar': 'Guest users cannot sync',
  'Error descargando diagrama: {0}': 'Error downloading the diagram: {0}',
  'Validación estructural ✗': 'Structural validation ✗',
  'Advertencia': 'Warning',
  'completada': 'completed',
  'Fase': 'Phase',
};
