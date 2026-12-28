import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/diagram_node.dart';
import '../models/diagram_text.dart';
import '../themes/app_themes.dart';
import '../services/diagram_language_service.dart';
import '../services/theme_service.dart';
import 'dart:math' as math;

part 'flow_diagram_canvas/connection_routing.dart';
part 'flow_diagram_canvas/canvas_hit_testing.dart';
part 'flow_diagram_canvas/painter_overlays.dart';
part 'flow_diagram_canvas/painter_nodes.dart';
part 'flow_diagram_canvas/painter_connections.dart';

class FlowDiagramCanvas extends StatefulWidget {
  final List<DiagramNode> nodes;
  final List<Connection> connections;
  final DiagramNode? selectedNode;
  final Connection? selectedConnection;
  final Offset panOffset;
  final double scale;
  final bool showPageBoundary;

  /// Si se está eligiendo el destino de una flecha: arrastrar solo mueve el
  /// diagrama, para no unir ni mover nodos sin querer.
  final bool isConnecting;
  final Function(DragUpdateDetails) onPanUpdate;
  final Function(ScaleStartDetails)? onScaleStart;
  final Function(ScaleUpdateDetails) onScaleUpdate;
  final Function(DiagramNode?) onNodeTap;
  final Function(DiagramNode) onNodeLongPress;
  final Function(DiagramNode, Offset) onNodeDragUpdate;
  final ValueChanged<bool>? onNodeDragEnd;
  final Function(Connection)? onConnectionTap;
  final Function(Connection)? onConnectionLongPress;
  final Function(DiagramNode, String)? onConnectionPointTap;
  // Se llama al terminar de mover una flecha o uno de sus extremos.
  final VoidCallback? onConnectionDragEnd;
  // Se llama al soltar un extremo de la flecha en otro nodo, por el lado
  // indicado. Si no es una unión válida, basta con no cambiar nada.
  final void Function(Connection connection, DiagramNode node,
      {required bool isSource,
      required ConnectionAnchor anchor})? onEndpointReconnect;
  final GlobalKey? canvasKey;

  const FlowDiagramCanvas({
    super.key,
    required this.nodes,
    required this.connections,
    this.selectedNode,
    this.selectedConnection,
    required this.panOffset,
    required this.scale,
    this.showPageBoundary = false,
    this.isConnecting = false,
    required this.onPanUpdate,
    this.onScaleStart,
    required this.onScaleUpdate,
    required this.onNodeTap,
    required this.onNodeLongPress,
    required this.onNodeDragUpdate,
    this.onNodeDragEnd,
    this.onConnectionTap,
    this.onConnectionLongPress,
    this.onConnectionPointTap,
    this.onConnectionDragEnd,
    this.onEndpointReconnect,
    this.canvasKey,
  });

  @override
  State<FlowDiagramCanvas> createState() => _FlowDiagramCanvasState();
}

const double _minNodeWidth = 50.0;
const double _minNodeHeight = 30.0;
const double _resizeHandleHitRadius = 18.0;
// Radio visual de los puntos de conexión
// Radio de hit-test ampliado para facilitar el toque en móvil
const double _connectionPointHitRadius = 18.0;

abstract class _FlowDiagramCanvasStateBase extends State<FlowDiagramCanvas>
    with TickerProviderStateMixin {
  DiagramNode? draggingNode;
  Offset? dragStart;
  Offset? nodeDragStart;
  Offset? currentDragPosition;
  bool isLongPressing = false;
  bool isSnappingEnabled = false;
  bool isDragging = false;

  // ── Handle drag de segmento medio de flecha ──
  Connection? _draggingHandleConnection;
  _HandleType? _draggingHandleType;
  bool _isDraggingHandle = false;
  double _handleDragStartValue = 0.0; // valor al inicio del drag

  // ── Endpoint handle drag (reconexión de extremos de flecha) ──
  Connection? _draggingEndpointConnection;
  bool _isDraggingSourceEndpoint = false; // true = source, false = target
  bool _isDraggingEndpoint = false;
  Offset?
      _endpointDragCurrentPos; // posición actual del extremo mientras se arrastra
  DiagramNode? _endpointHoveredNode; // nodo iluminado bajo el cursor
  String?
      _endpointHoveredAnchor; // punto de anclaje más cercano en el nodo iluminado

  // ── Resize handle drag (redimensionar nodo) ──
  DiagramNode? _resizingNode;
  String? _resizeCorner; // 'topLeft','topRight','bottomLeft','bottomRight'
  bool _isDraggingResize = false;
  Offset? _resizeDragStart;
  Offset? _resizeNodeStartPos;
  Size? _resizeNodeStartSize;

  // Para optimizar el rendimiento del canvas
  late AnimationController _dragController;
}

class _FlowDiagramCanvasState extends _FlowDiagramCanvasStateBase
    with _CanvasHitTestMixin {
  @override
  void initState() {
    super.initState();
    _dragController = AnimationController(
      duration: const Duration(milliseconds: 16), // 60 FPS
      vsync: this,
    );
  }

  @override
  void dispose() {
    _dragController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (details) {
        setState(() {
          dragStart = details.localPosition;
          isDragging = false;
        });

        final node = _findNodeAtPosition(details.localPosition);
        if (node != null) {
          print('TapDown en nodo: ${node.type}');
        }
      },
      onScaleStart: (details) {
        print('onScaleStart en ${details.localFocalPoint}');

        if (widget.isConnecting) {
          setState(() {
            dragStart = details.localFocalPoint;
          });
          widget.onScaleStart?.call(details);
          return;
        }

        // ── Detectar inicio de drag sobre resize handle de esquina ──
        final resizeCorner =
            _findResizeHandleAtPosition(details.localFocalPoint);
        if (resizeCorner != null && widget.selectedNode != null) {
          setState(() {
            _resizingNode = widget.selectedNode;
            _resizeCorner = resizeCorner;
            _isDraggingResize = true;
            _resizeDragStart = details.localFocalPoint;
            _resizeNodeStartPos = widget.selectedNode!.position;
            _resizeNodeStartSize = widget.selectedNode!.size;
            dragStart = details.localFocalPoint;
            isDragging = false;
          });
          return;
        }

        // ── Detectar inicio de drag sobre endpoint handle (reconexión) ──
        if (widget.selectedConnection != null) {
          final endpointSide =
              _findEndpointHandleAtPosition(details.localFocalPoint);
          if (endpointSide != null) {
            HapticFeedback.lightImpact(); // Agregar vibración aquí
            final conn = widget.selectedConnection!;
            final pts = conn.getConnectionPoints();
            setState(() {
              _isDraggingEndpoint = true;
              _draggingEndpointConnection = conn;
              _isDraggingSourceEndpoint = endpointSide == 'source';
              _endpointDragCurrentPos =
                  _isDraggingSourceEndpoint ? pts[0] : pts[1];
              dragStart = details.localFocalPoint;
              isDragging = false;
            });
            return;
          }
        }

        // ── Detectar inicio de drag sobre handle de flecha ──
        final hit = _findHandleAtPosition(details.localFocalPoint);
        if (hit != null) {
          final handleConn = hit.connection;
          final pts = handleConn.getConnectionPoints();

          setState(() {
            _draggingHandleConnection = handleConn;
            _draggingHandleType = hit.type;
            _isDraggingHandle = true;
            dragStart = details.localFocalPoint;
            isDragging = false;

            if (hit.type == _HandleType.source) {
              _handleDragStartValue = handleConn.sourceOffset;
            } else if (hit.type == _HandleType.target) {
              _handleDragStartValue = handleConn.targetOffset;
            } else {
              final kind = _getMidSegmentKind(handleConn, pts[0], pts[1]);
              if (kind == _MidSegmentKind.horizontal) {
                _handleDragStartValue =
                    handleConn.midPointOffset ?? ((pts[0].dy + pts[1].dy) / 2);
              } else {
                _handleDragStartValue =
                    handleConn.midPointOffset ?? ((pts[0].dx + pts[1].dx) / 2);
              }
            }
          });
          return; // No procesar como nodo drag ni pan
        }
        final node = _findNodeAtPosition(details.localFocalPoint);

        if (node != null) {
          print('Iniciando arrastre del nodo: ${node.type}');
          setState(() {
            draggingNode = node;
            dragStart = details.localFocalPoint;
            nodeDragStart = node.position;
            currentDragPosition = node.position; // Inicializar posición actual
          });
          // Notificar al padre para seleccionar este nodo inmediatamente
          widget.onNodeTap(node);

          // Iniciar animación para feedback visual
          _dragController.repeat();
        } else {
          setState(() {
            dragStart = details.localFocalPoint;
          });
          // Notificar al padre que inicia un gesto de escala/pan (no sobre un nodo)
          widget.onScaleStart?.call(details);
        }
      },
      onScaleUpdate: (details) {
        // Si el gesto ha movido lo suficiente, considerarlo como un arrastre
        if (dragStart != null &&
            (details.localFocalPoint - dragStart!).distance > 3.0) {
          isDragging = true;
        }

        // ── Drag de resize de nodo ──
        if (_isDraggingResize &&
            _resizingNode != null &&
            _resizeDragStart != null) {
          final rawDelta = details.localFocalPoint - _resizeDragStart!;
          final delta = rawDelta / widget.scale;
          final startPos = _resizeNodeStartPos!;
          final startSize = _resizeNodeStartSize!;

          double newX = startPos.dx;
          double newY = startPos.dy;
          double newW = startSize.width;
          double newH = startSize.height;

          switch (_resizeCorner!) {
            case 'topLeft':
              newX = startPos.dx + delta.dx;
              newY = startPos.dy + delta.dy;
              newW = startSize.width - delta.dx;
              newH = startSize.height - delta.dy;
              break;
            case 'topRight':
              newY = startPos.dy + delta.dy;
              newW = startSize.width + delta.dx;
              newH = startSize.height - delta.dy;
              break;
            case 'bottomLeft':
              newX = startPos.dx + delta.dx;
              newW = startSize.width - delta.dx;
              newH = startSize.height + delta.dy;
              break;
            case 'bottomRight':
              newW = startSize.width + delta.dx;
              newH = startSize.height + delta.dy;
              break;
          }

          // Aplicar mínimos
          if (newW < _minNodeWidth) {
            if (_resizeCorner == 'topLeft' || _resizeCorner == 'bottomLeft') {
              newX = startPos.dx + startSize.width - _minNodeWidth;
            }
            newW = _minNodeWidth;
          }
          if (newH < _minNodeHeight) {
            if (_resizeCorner == 'topLeft' || _resizeCorner == 'topRight') {
              newY = startPos.dy + startSize.height - _minNodeHeight;
            }
            newH = _minNodeHeight;
          }

          setState(() {
            _resizingNode!.position = Offset(newX, newY);
            _resizingNode!.metadata['customWidth'] = newW;
            _resizingNode!.metadata['customHeight'] = newH;
          });
          return;
        }

        // ── Drag de endpoint de flecha (reconexión) ──
        if (_isDraggingEndpoint && _draggingEndpointConnection != null) {
          final canvasPos = _screenToCanvas(details.localFocalPoint);
          final hovNode = _findNearestNodeForEndpoint(canvasPos);
          setState(() {
            _endpointDragCurrentPos = canvasPos;
            _endpointHoveredNode = hovNode;
            _endpointHoveredAnchor = hovNode != null
                ? _nearestAnchorForPoint(hovNode, canvasPos)
                : null;
          });
          return;
        }

        // ── Drag de handle de segmento medio ──
        if (_isDraggingHandle &&
            _draggingHandleConnection != null &&
            _draggingHandleType != null &&
            dragStart != null) {
          final conn = _draggingHandleConnection!;
          final pts = conn.getConnectionPoints();
          final start = pts[0];
          final end = pts[1];
          final startDir = _getFaceDirection(start, conn.source);
          final endDir = _getFaceDirection(end, conn.target);

          final rawDelta = details.localFocalPoint - dragStart!;
          final adjustedDelta = rawDelta / widget.scale;

          setState(() {
            if (_draggingHandleType == _HandleType.source) {
              if (startDir == _ConnectionDirection.top ||
                  startDir == _ConnectionDirection.bottom) {
                conn.sourceOffset = _handleDragStartValue + adjustedDelta.dx;
              } else {
                conn.sourceOffset = _handleDragStartValue + adjustedDelta.dy;
              }
            } else if (_draggingHandleType == _HandleType.target) {
              if (endDir == _ConnectionDirection.top ||
                  endDir == _ConnectionDirection.bottom) {
                conn.targetOffset = _handleDragStartValue + adjustedDelta.dx;
              } else {
                conn.targetOffset = _handleDragStartValue + adjustedDelta.dy;
              }
            } else {
              final kind = _getMidSegmentKind(conn, start, end);
              if (kind == _MidSegmentKind.horizontal) {
                conn.midPointOffset = _handleDragStartValue + adjustedDelta.dy;
              } else if (kind == _MidSegmentKind.vertical) {
                conn.midPointOffset = _handleDragStartValue + adjustedDelta.dx;
              }
            }
          });
          return;
        }

        if (draggingNode != null &&
            dragStart != null &&
            nodeDragStart != null &&
            !isLongPressing) {
          // Si estamos arrastrando un nodo
          final rawDelta = details.localFocalPoint - dragStart!;
          final adjustedDelta = rawDelta / widget.scale;

          // Calcular nueva posición
          final newPosition = nodeDragStart! + adjustedDelta;

          // Actualizar la posición de arrastre temporal para feedback visual
          setState(() {
            currentDragPosition = newPosition;
          });

          // Actualizar posición del nodo de forma más eficiente
          if (mounted) {
            // Usar el AnimationController para suavizar el movimiento
            _dragController.reset();
            _dragController.forward();
          }

          // Notificar al padre del cambio menos frecuentemente para mejor rendimiento
          widget.onNodeDragUpdate(draggingNode!, newPosition);
        } else if (details.scale != 1.0 && !isLongPressing) {
          // Si estamos haciendo zoom
          widget.onScaleUpdate(details);
        } else if (!isLongPressing && details.scale == 1.0) {
          // Si estamos moviendo el canvas (pan)
          widget.onPanUpdate(
            DragUpdateDetails(
              globalPosition: details.localFocalPoint,
              delta: details.focalPointDelta,
            ),
          );
        }
      },
      onScaleEnd: (details) {
        // ── Fin drag de resize ──
        if (_isDraggingResize) {
          setState(() {
            _isDraggingResize = false;
            _resizingNode = null;
            _resizeCorner = null;
            _resizeDragStart = null;
            _resizeNodeStartPos = null;
            _resizeNodeStartSize = null;
          });
          widget.onNodeDragEnd?.call(true); // registrar en historial
          return;
        }

        // ── Fin drag de endpoint ──
        if (_isDraggingEndpoint) {
          _applyEndpointReconnect();
          return;
        }

        // ── Fin drag de handle ──
        if (_isDraggingHandle) {
          setState(() {
            _isDraggingHandle = false;
            _draggingHandleConnection = null;
            _draggingHandleType = null;
          });
          if (isDragging) widget.onConnectionDragEnd?.call();
          return;
        }

        if (draggingNode != null) {
          final bool didMove = currentDragPosition != null &&
              nodeDragStart != null &&
              (currentDragPosition! - nodeDragStart!).distance > 0.5;

          // Detener la animación
          _dragController.stop();

          // Aplicar la posición final al nodo
          if (currentDragPosition != null) {
            draggingNode!.position = currentDragPosition!;
          }

          // Aplicar ajuste a cuadrícula si está habilitado
          if (isSnappingEnabled && currentDragPosition != null) {
            final snappedPosition = _applySnapping(currentDragPosition!);
            draggingNode!.position = snappedPosition;
            widget.onNodeDragUpdate(draggingNode!, snappedPosition);
          }

          // Guardar referencia al nodo arrastrado
          final dragged = draggingNode;

          setState(() {
            draggingNode = null;
            nodeDragStart = null;
            currentDragPosition = null;
          });

          // Mantener el nodo seleccionado después del arrastre
          widget.onNodeTap(dragged);

          // Notificar al padre para registrar historial al terminar el arrastre
          widget.onNodeDragEnd?.call(didMove);
        }
      },
      onLongPress: () {
        // Para iniciar conexión entre nodos
        if (dragStart != null) {
          final node = _findNodeAtPosition(dragStart!);
          if (node != null) {
            setState(() {
              isLongPressing = true;
            });
            widget.onNodeLongPress(node);
          } else {
            // Long-press sobre conexión → abrir opciones avanzadas
            final conn = _findConnectionAtPosition(dragStart!);
            if (conn != null) {
              widget.onConnectionLongPress?.call(conn);
            }
          }
        }
      },
      onLongPressEnd: (details) {
        setState(() {
          isLongPressing = false;
        });
      },
      onTap: () {
        // Seleccionar nodo / conexión sin abrir diálogo
        if (!isLongPressing && dragStart != null && !isDragging) {
          // 1. Punto de conexión del nodo seleccionado
          final connectionPointDir = _findConnectionPointAtPosition(dragStart!);
          if (connectionPointDir != null && widget.selectedNode != null) {
            print('Punto de conexión tocado: $connectionPointDir');
            widget.onConnectionPointTap
                ?.call(widget.selectedNode!, connectionPointDir);
            setState(() {
              isDragging = false;
            });
            return;
          }

          // 2. Nodo
          final node = _findNodeAtPosition(dragStart!);
          print('Tap detectado. Nodo encontrado: ${node?.type}');

          if (node != null) {
            widget.onNodeTap(node);
          } else {
            // 3. Conexión: solo seleccionar, sin diálogo
            final connection = _findConnectionAtPosition(dragStart!);
            if (connection != null && widget.onConnectionTap != null) {
              widget.onConnectionTap!(connection);
            } else {
              // 4. Área vacía: deseleccionar todo
              widget.onNodeTap(null);
              print('Enviando null para deseleccionar');
            }
          }
        }

        setState(() {
          isDragging = false;
        });
      },
      child: Container(
        color: Theme.of(context).colorScheme.surface,
        child: ClipRect(
          child: RepaintBoundary(
            key: widget.canvasKey,
            child: AnimatedBuilder(
              animation: _dragController,
              builder: (context, child) {
                return CustomPaint(
                  painter: FlowDiagramPainter(
                    nodes: widget.nodes,
                    connections: widget.connections,
                    selectedNode: widget.selectedNode,
                    selectedConnection: widget.selectedConnection,
                    draggingHandleConnection:
                        _isDraggingHandle ? _draggingHandleConnection : null,
                    draggingHandleType:
                        _isDraggingHandle ? _draggingHandleType : null,
                    draggingNode: draggingNode,
                    currentDragPosition: currentDragPosition,
                    panOffset: widget.panOffset,
                    scale: widget.scale,
                    showPageBoundary: widget.showPageBoundary,
                    context: context,
                    // Endpoint drag state
                    isDraggingEndpoint: _isDraggingEndpoint,
                    draggingEndpointConnection: _isDraggingEndpoint
                        ? _draggingEndpointConnection
                        : null,
                    isDraggingSourceEndpoint: _isDraggingSourceEndpoint,
                    endpointDragCurrentPos: _endpointDragCurrentPos,
                    endpointHoveredNode: _endpointHoveredNode,
                    endpointHoveredAnchor: _endpointHoveredAnchor,
                  ),
                  child: Container(),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class FlowDiagramPainter extends CustomPainter {
  final List<DiagramNode> nodes;
  final List<Connection> connections;
  final DiagramNode? selectedNode;
  final Connection? selectedConnection;
  final Connection? draggingHandleConnection;
  final _HandleType? draggingHandleType;
  final DiagramNode? draggingNode;
  final Offset? currentDragPosition;
  final Offset panOffset;
  final double scale;
  final bool showPageBoundary;
  final BuildContext? context;
  final ThemeData? themeOverride;
  final bool? isDarkModeOverride;

  // Endpoint drag state
  final bool isDraggingEndpoint;
  final Connection? draggingEndpointConnection;
  final bool isDraggingSourceEndpoint;
  final Offset? endpointDragCurrentPos;
  final DiagramNode? endpointHoveredNode;
  final String? endpointHoveredAnchor;

  static const gridSize = 20.0;
  static const arrowSize = 10.0;

  late final Paint gridPaint;
  late final Paint nodeFillPaint;
  late final Paint nodeStrokePaint;
  late final Paint selectedNodePaint;
  late final Paint draggingNodePaint;
  late final Paint connectionPaint;
  late final TextStyle nodeTextStyle;
  late final Map<String, Color> nodeColors;
  late final bool isDarkMode;

  FlowDiagramPainter({
    required this.nodes,
    required this.connections,
    this.selectedNode,
    this.selectedConnection,
    this.draggingHandleConnection,
    this.draggingHandleType,
    this.draggingNode,
    this.currentDragPosition,
    required this.panOffset,
    required this.scale,
    this.showPageBoundary = false,
    this.context,
    this.themeOverride,
    this.isDarkModeOverride,
    // Endpoint drag
    this.isDraggingEndpoint = false,
    this.draggingEndpointConnection,
    this.isDraggingSourceEndpoint = false,
    this.endpointDragCurrentPos,
    this.endpointHoveredNode,
    this.endpointHoveredAnchor,
  }) {
    // Inicializar colores y paints basados en el tema
    final theme = themeOverride ??
        (context != null ? Theme.of(context!) : ThemeData.light());

    if (isDarkModeOverride != null) {
      isDarkMode = isDarkModeOverride!;
    } else if (context != null) {
      final themeService = ThemeService();
      isDarkMode = themeService.isDarkMode(context!);
    } else {
      isDarkMode = theme.brightness == Brightness.dark;
    }

    nodeColors = AppThemes.getNodeColors(isDarkMode);

    gridPaint = Paint()
      ..color = theme.colorScheme.outline.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    nodeFillPaint = Paint()
      ..color = theme.colorScheme.surface
      ..style = PaintingStyle.fill;

    nodeStrokePaint = Paint()
      ..color = theme.colorScheme.onSurface
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    selectedNodePaint = Paint()
      ..color = theme.colorScheme.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    draggingNodePaint = Paint()
      ..color = theme.colorScheme.primary.withOpacity(0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    connectionPaint = Paint()
      ..color = theme.colorScheme.onSurface
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    nodeTextStyle = TextStyle(
      fontSize: 14,
      color: theme.colorScheme.onSurface,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Aplicar transformación para pan y zoom
    canvas.save();
    canvas.translate(panOffset.dx, panOffset.dy);
    canvas.scale(scale);

    // Dibujar cuadrícula
    _drawGrid(canvas, size);

    // Dibujar área de página
    if (showPageBoundary) {
      _drawPageBoundary(canvas);
    }

    // Dibujar conexiones
    for (final connection in connections) {
      _drawConnection(canvas, connection);
    }

    // Dibujar nodos
    for (final node in nodes) {
      _drawNode(canvas, node);
    }

    // ── Overlay de endpoint drag ──
    if (isDraggingEndpoint &&
        draggingEndpointConnection != null &&
        endpointDragCurrentPos != null) {
      _drawEndpointDragOverlay(canvas);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(FlowDiagramPainter oldDelegate) {
    // Al manejar listas mutables, el repintado incondicional evita bugs
    // de visualización que ocurren al agregar/borrar elementos o arrastrar handles.
    return true;
  }
}
