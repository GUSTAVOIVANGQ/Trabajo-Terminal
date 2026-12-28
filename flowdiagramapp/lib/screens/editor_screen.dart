import 'dart:async';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../widgets/flow_diagram_canvas_final.dart';
import '../widgets/programming_concepts_palette.dart';
import '../widgets/editor_side_panel.dart';
import '../widgets/node_editor_dialog.dart';
import '../widgets/validation_result_dialog.dart';
import '../widgets/compiler_results_dialog.dart'; // Dialog del conversor
import 'load_diagram_screen.dart';
import '../widgets/save_diagram_dialog.dart';
import '../widgets/zoom_controls.dart';
import '../models/diagram_node.dart';
import '../models/diagram_text.dart';
import '../models/diagram_view.dart';
import '../models/flow_keywords.dart';
import '../models/node_placement.dart';
import '../models/diagram_validator.dart';
import '../models/saved_diagram.dart';
import '../models/terminal_info.dart';
import '../models/node_dialog_result.dart';
import '../services/database_service.dart';
import '../services/metrics_service.dart'; // Nueva importación
import '../services/diagram_layout.dart';
import '../services/diagram_export_service.dart'; // Importación para exportación
import '../services/auth_service.dart'; // Importación para autenticación
import '../services/auto_save_settings_service.dart';
import '../services/diagram_language_service.dart';
import '../compiler/compiler.dart'; // Conversor completo
import '../interactive_tutorials/auto_tutorial_models.dart';
import '../interactive_tutorials/auto_tutorial_controller.dart';
import '../interactive_tutorials/auto_tutorial_script.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';
import '../l10n/app_text.dart';

part 'editor/editor_history.dart';
part 'editor/editor_connections.dart';
part 'editor/editor_nodes.dart';
part 'editor/editor_concepts.dart';
part 'editor/editor_compile.dart';
part 'editor/editor_persistence.dart';
part 'editor/editor_export.dart';
part 'editor/editor_tour.dart';
part 'editor/editor_layout.dart';

// Límites y parámetros del editor
const double _minZoomScale = 0.2;
const double _maxZoomScale = 5.0;
const double _zoomStep = 0.1;

/// Alto que ocupa la barra del nodo o la flecha seleccionada.
const double _selectionToolbarSpace = 72.0;
const int _maxHistoryStates = 100;
const Duration _autoSaveInterval = Duration(seconds: 2);

class EditorScreen extends StatefulWidget {
  final SavedDiagram? initialDiagram;

  /// Si se proporciona, abre el editor vacío y lanza el tutorial automático.
  final AutoTutorialDefinition? autoTutorial;

  const EditorScreen({super.key, this.initialDiagram, this.autoTutorial});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

abstract class _EditorScreenStateBase extends State<EditorScreen> {
  /// Compila el diagrama. Ver el código, exportarlo y compartirlo pasan por
  /// aquí, así que los tres muestran siempre lo mismo.
  CompilationResult _compileDiagram() {
    return DiagramCompilerPipeline(
      options: const CompilerOptions(
        optimizationLevel: 2, // Nivel estándar de optimización
        generateComments: true,
        strictTypeChecking: false,
      ),
    ).compile(nodes, connections);
  }

  final List<DiagramNode> nodes = [];
  final List<Connection> connections = [];
  DiagramNode? selectedNode;
  Connection? selectedConnection; // Nueva propiedad para conexión seleccionada
  DiagramNode? connectionStart;
  Offset panOffset = Offset.zero;
  double currentScale = 1.0;
  bool isConnecting = false;

  /// Mientras nadie toque el editor, la vista se reajusta si el lienzo cambia
  /// de tamaño (por ejemplo, al terminar de cerrarse el teclado).
  bool _keepDiagramFitted = false;

  // Variables para manejar zoom con punto focal
  double _scaleStart = 1.0;
  Offset _focalPointStart = Offset.zero;
  Offset _panOffsetStart = Offset.zero;

  // Para control de guardado
  SavedDiagram? currentDiagram;
  final DatabaseService _databaseService = DatabaseService();
  final MetricsService _metricsService = MetricsService(); // Nuevo servicio
  final AuthService _authService = AuthService(); // Servicio de autenticación
  final AutoSaveSettingsService _autoSaveSettingsService =
      AutoSaveSettingsService();
  bool _hasUnsavedChanges = false;
  bool _autoSaveEnabled = false;
  bool _isAutoSaving = false;
  Timer? _autoSaveTimer;

  final List<_DiagramHistorySnapshot> _history = [];
  int _historyIndex = -1;
  int _savedHistoryIndex = -1;
  bool _isApplyingHistory = false;
  bool _showPageBoundary = true; // Estado del límite de página

  bool get _canUndo => _historyIndex > 0;
  bool get _canRedo =>
      _historyIndex >= 0 && _historyIndex < _history.length - 1;

  // GlobalKey para capturar el canvas y exportar
  final GlobalKey _canvasKey = GlobalKey();

  // Keys para el Tour de la App
  final GlobalKey _editorSidePanelKey = GlobalKey();
  final GlobalKey _editorSaveKey = GlobalKey();
  final GlobalKey _editorCompileKey = GlobalKey();
  final GlobalKey _editorZoomKey = GlobalKey();

  // ── Tutorial automático ──────────────────────────────────────────────────
  late final AutoTutorialController _tutorialController;

  /// Obtiene el ID del usuario actual (o 'guest' para invitados)
  String? _getCurrentUserId() => _authService.currentUser?.uid;

  // Obtener nombre legible del tipo de nodo
  String _getNodeTypeName(NodeType type) {
    switch (type) {
      case NodeType.terminal:
        return 'Terminal';
      case NodeType.process:
        return tr('Proceso');
      case NodeType.decision:
        return tr('Decisión');
      case NodeType.preparation:
        return tr('Preparación');
      case NodeType.data:
        return tr('Dato');
      case NodeType.predefinedProcess:
        return tr('Subproceso/Función');
      default:
        return type.isoName;
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }
}

class _EditorScreenState extends _EditorScreenStateBase
    with
        _EditorHistoryMixin,
        _EditorConnectionsMixin,
        _EditorNodesMixin,
        _EditorConceptsMixin,
        _EditorCompileMixin,
        _EditorPersistenceMixin,
        _EditorExportMixin,
        _EditorTourMixin,
        _EditorLayoutMixin,
        WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Inicializar el controlador de tutorial automático
    _tutorialController = AutoTutorialController(
      onAddNode: (
          {required type, required nodeId, required position, content}) async {
        if (!mounted) return;
        await _addTutorialNode(
          type: type,
          nodeId: nodeId,
          position: position,
          content: content,
        );
      },
      onConnectNodes: ({required sourceId, required targetId}) async {
        if (!mounted) return;
        await _createConnectionByIds(
          sourceId: sourceId,
          targetId: targetId,
        );
      },
      onRunValidation: () async {
        if (!mounted) return;
        _compileWithFullPipeline();
      },
      onViewGeneratedCode: () async {
        if (!mounted) return;
        _compileWithFullPipeline();
      },
      onSaveDiagram: () async {
        if (!mounted) return;
        _showSaveDiagramDialog();
      },
    );

    // Si se proporciona un diagrama inicial, cargarlo
    if (widget.initialDiagram != null) {
      _loadDiagram(widget.initialDiagram!);
    } else {
      _resetHistoryFromCurrentState();
    }

    _initializeAutoSave();

    // Arrancar tutorial automático tras el primer frame
    if (widget.autoTutorial != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Future.delayed(const Duration(milliseconds: 400), () {
          if (mounted) {
            _tutorialController.startTutorial(widget.autoTutorial!, context);
          }
        });
      });
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _checkFirstTimeEditor();
      });
    }
  }

  @override
  void didChangeMetrics() {
    if (_keepDiagramFitted) _fitDiagramAfterLayout();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _autoSaveTimer?.cancel();
    _tutorialController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyZ, control: true): _undo,
        const SingleActivator(LogicalKeyboardKey.keyY, control: true): _redo,
        const SingleActivator(
          LogicalKeyboardKey.keyZ,
          control: true,
          shift: true,
        ): _redo,
      },
      child: Focus(
        autofocus: true,
        child: Listener(
          onPointerDown: (_) => _keepDiagramFitted = false,
          child: Scaffold(
            appBar: AppBar(
              title: Text(currentDiagram?.name ?? tr('Diagrama de Flujo'),
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
              elevation: 0,
              iconTheme: const IconThemeData(color: Colors.white),
              flexibleSpace: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF4A00E0),
                      Color(0xFF8E2DE2),
                      Color(0xFF4CA1AF)
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => _handleBackNavigation(context),
              ),
              actions: _buildAppBarActions(),
            ),
            body: Row(
              children: [
                // Panel lateral con pestañas para símbolos y conceptos
                Container(
                  key: _editorSidePanelKey,
                  child: EditorSidePanel(
                    onNodeSelected: (nodeType) {
                      // No seleccionar automáticamente el nodo si estamos en modo conexión
                      _addNode(nodeType, autoSelect: !isConnecting);
                    },
                    onConceptSelected: (conceptType) {
                      _addConcept(conceptType);
                    },
                  ),
                ),

                // Área principal del canvas
                Expanded(
                  child: Stack(
                    children: [
                      _buildCanvas(),

                      // Indicador visual cuando estamos en modo conexión
                      if (isConnecting) _buildConnectingIndicator(),

                      // ── Toolbar flotante de nodo seleccionado ──
                      if (selectedNode != null && !isConnecting)
                        _buildSelectedNodeToolbar(),

                      // ── Toolbar de conexión seleccionada ──
                      if (selectedConnection != null && !isConnecting)
                        _buildSelectedConnectionToolbar(),

                      // ── Barra de control del tutorial automático ──
                      ListenableBuilder(
                        listenable: _tutorialController,
                        builder: (ctx, _) {
                          if (!_tutorialController.state.isActive) {
                            return const SizedBox.shrink();
                          }
                          return Positioned(
                            bottom: 100 + MediaQuery.of(context).padding.bottom,
                            left: 0,
                            right: 0,
                            child: Center(
                              child: AutoTutorialControlBar(
                                controller: _tutorialController,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            floatingActionButton: _buildZoomControls(),
          ),
        ),
      ),
    );
  }
}
