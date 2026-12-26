part of '../flow_diagram_canvas_final.dart';

/// Detección de qué elemento del lienzo (nodo, conexión, manejador o punto
/// de anclaje) se encuentra bajo una posición de pantalla.
mixin _CanvasHitTestMixin on _FlowDiagramCanvasStateBase {
  Offset _applySnapping(Offset position) {
    final snappedX = (position.dx / FlowDiagramPainter.gridSize).round() *
        FlowDiagramPainter.gridSize;
    final snappedY = (position.dy / FlowDiagramPainter.gridSize).round() *
        FlowDiagramPainter.gridSize;
    return Offset(snappedX, snappedY);
  }

  /// Detecta si [position] (pantalla) toca uno de los 4 handles de esquina del nodo seleccionado.
  /// Devuelve la esquina: 'topLeft','topRight','bottomLeft','bottomRight' o null.
  String? _findResizeHandleAtPosition(Offset position) {
    final sel = widget.selectedNode;
    if (sel == null) return null;

    final localPos = position - widget.panOffset;
    final scaledPos =
        Offset(localPos.dx / widget.scale, localPos.dy / widget.scale);
    final hitR = _resizeHandleHitRadius / widget.scale;

    final corners = <String, Offset>{
      'topLeft': sel.position,
      'topRight': sel.position + Offset(sel.size.width, 0),
      'bottomLeft': sel.position + Offset(0, sel.size.height),
      'bottomRight': sel.position + Offset(sel.size.width, sel.size.height),
    };

    for (final entry in corners.entries) {
      if ((scaledPos - entry.value).distance <= hitR) return entry.key;
    }
    return null;
  }

  /// Detecta si el toque fue sobre uno de los 4 puntos de conexión del nodo seleccionado.
  /// Retorna la dirección ('top', 'bottom', 'left', 'right') o null si no fue en un punto.
  String? _findConnectionPointAtPosition(Offset position) {
    final selectedNode = widget.selectedNode;
    if (selectedNode == null) return null;

    final localPosition = position - widget.panOffset;
    final scaledPosition = Offset(
      localPosition.dx / widget.scale,
      localPosition.dy / widget.scale,
    );

    // Los 4 puntos de conexión con su dirección
    final Map<String, Offset> connectionPoints = {
      'top': selectedNode.getInputPoint(),
      'bottom': selectedNode.getOutputPoint(),
      'left': selectedNode.getLeftPoint(),
      'right': selectedNode.getRightPoint(),
    };

    // Ajustar el radio de hit-test según la escala actual
    final adjustedHitRadius = _connectionPointHitRadius / widget.scale;

    for (final entry in connectionPoints.entries) {
      final distance = (scaledPosition - entry.value).distance;
      if (distance <= adjustedHitRadius) {
        return entry.key;
      }
    }

    return null;
  }

  DiagramNode? _findNodeAtPosition(Offset position) {
    // Convertimos la posición del tap a coordenadas del canvas teniendo en cuenta el desplazamiento y la escala
    final localPosition = position - widget.panOffset;
    final scaledPosition = Offset(
      localPosition.dx / widget.scale,
      localPosition.dy / widget.scale,
    );

    print('Buscando nodo en posición original: $position');
    print(
        'Posición ajustada para buscar: $scaledPosition (con panOffset: ${widget.panOffset}, scale: ${widget.scale})');

    // Revisamos los nodos en orden inverso para que los que están encima (dibujados último) tengan prioridad
    for (int i = widget.nodes.length - 1; i >= 0; i--) {
      final node = widget.nodes[i];

      // Verificar si el punto está dentro del nodo
      if (node.containsPoint(scaledPosition)) {
        print('Nodo encontrado: ${node.type} en posición ${node.position}');
        print(
            'Tamaño del nodo: ${node.size}, Distancia al centro: ${(scaledPosition - (node.position + Offset(node.size.width / 2, node.size.height / 2))).distance}');
        return node;
      }
    }
    print('Ningún nodo encontrado en posición $scaledPosition');
    return null;
  }

  Connection? _findConnectionAtPosition(Offset position) {
    final localPosition = position - widget.panOffset;
    final scaledPosition = Offset(
      localPosition.dx / widget.scale,
      localPosition.dy / widget.scale,
    );

    const double hitDistance = 10.0;

    for (final connection in widget.connections) {
      final points = connection.getConnectionPoints();
      if (points.length < 2) continue;

      final start = points[0];
      final end = points[1];

      // Si es una flecha cuadrada (loop-back), verificar todos los segmentos
      if (connection.isLoopBack) {
        final offset = 40.0;
        final midY = (start.dy + end.dy) / 2;

        // Crear los puntos del camino cuadrado
        final point1 = Offset(start.dx - offset, start.dy);
        final point2 = Offset(start.dx - offset, midY);
        final point3 = Offset(end.dx - offset, midY);
        final point4 = Offset(end.dx - offset, end.dy);

        // Verificar cada segmento del camino cuadrado
        final segments = [
          [start, point1],
          [point1, point2],
          [point2, point3],
          [point3, point4],
          [point4, end],
        ];

        for (final segment in segments) {
          final distance =
              _distanceToLine(scaledPosition, segment[0], segment[1]);
          if (distance < hitDistance) {
            return connection;
          }
        }
      } else {
        // Usar la ruta ortogonal con midPointOffset si existe
        final seed =
            connection.source.id.hashCode ^ connection.target.id.hashCode;
        final route = _getOrthogonalRoute(
            start, end, connection.source, connection.target,
            seed: seed, midOffset: connection.midPointOffset);

        Offset currentStart = start;
        bool hit = false;

        for (final nextPoint in route) {
          final distance =
              _distanceToLine(scaledPosition, currentStart, nextPoint);
          if (distance < hitDistance) {
            hit = true;
            break;
          }
          currentStart = nextPoint;
        }

        if (hit) return connection;
      }
    }

    return null;
  }

  double _distanceToLine(Offset point, Offset lineStart, Offset lineEnd) {
    final double lineLength = (lineEnd - lineStart).distance;
    if (lineLength == 0) return double.infinity;

    final double t = ((point.dx - lineStart.dx) * (lineEnd.dx - lineStart.dx) +
            (point.dy - lineStart.dy) * (lineEnd.dy - lineStart.dy)) /
        (lineLength * lineLength);

    if (t < 0) return (point - lineStart).distance;
    if (t > 1) return (point - lineEnd).distance;

    final projection = Offset(
      lineStart.dx + t * (lineEnd.dx - lineStart.dx),
      lineStart.dy + t * (lineEnd.dy - lineStart.dy),
    );

    return (point - projection).distance;
  }

  /// Detecta si [position] (pantalla) está sobre el handle de la conexión seleccionada.
  /// Devuelve la conexión si hay hit, o null.
  _HandleHit? _findHandleAtPosition(Offset position) {
    final sel = widget.selectedConnection;
    if (sel == null || sel.isLoopBack) return null;

    final localPos = position - widget.panOffset;
    final scaledPos =
        Offset(localPos.dx / widget.scale, localPos.dy / widget.scale);

    final pts = sel.getConnectionPoints();
    if (pts.length < 2) return null;
    final start = pts[0];
    final end = pts[1];

    final seed = sel.source.id.hashCode ^ sel.target.id.hashCode;
    final route = _getOrthogonalRoute(start, end, sel.source, sel.target,
        seed: seed, midOffset: sel.midPointOffset);

    if (route.isEmpty) return null;

    final hitRadius = 28.0 / widget.scale;
    Offset prev = start;

    for (int i = 0; i < route.length; i++) {
      final wp = route[i];
      final len = (wp - prev).distance;
      if (len > 10) {
        final center = (prev + wp) / 2;
        if ((scaledPos - center).distance <= hitRadius) {
          _HandleType type = _HandleType.mid;
          if (i == 0)
            type = _HandleType.source;
          else if (i == route.length - 1) type = _HandleType.target;
          return _HandleHit(sel, type);
        }
      }
      prev = wp;
    }
    return null;
  }

  // ── Detecta si la posición está sobre el endpoint handle (source o target) ──
  // Devuelve 'source', 'target', o null
  String? _findEndpointHandleAtPosition(Offset position) {
    final sel = widget.selectedConnection;
    if (sel == null) return null;

    final localPos = position - widget.panOffset;
    final scaledPos =
        Offset(localPos.dx / widget.scale, localPos.dy / widget.scale);

    final pts = sel.getConnectionPoints();
    if (pts.length < 2) return null;

    final hitRadius = 30.0 / widget.scale;

    if ((scaledPos - pts[0]).distance <= hitRadius) return 'source';
    if ((scaledPos - pts[1]).distance <= hitRadius) return 'target';
    return null;
  }

  // ── Encuentra el nodo más cercano a la posición (en coordenadas canvas) ──
  // Excluye los nodos source/target de la conexión que se arrastra
  DiagramNode? _findNearestNodeForEndpoint(Offset canvasPos) {
    final conn = _draggingEndpointConnection;
    DiagramNode? nearest;
    double minDist = 80.0; // umbral máximo en px de canvas

    for (final node in widget.nodes) {
      // Excluir el nodo opuesto para evitar self-loops accidentales
      if (conn != null) {
        if (_isDraggingSourceEndpoint && node == conn.target) continue;
        if (!_isDraggingSourceEndpoint && node == conn.source) continue;
      }
      final center =
          node.position + Offset(node.size.width / 2, node.size.height / 2);
      final dist = (canvasPos - center).distance;
      if (dist < minDist) {
        minDist = dist;
        nearest = node;
      }
    }
    return nearest;
  }

  // ── Convierte posición de pantalla a coordenadas canvas ──
  Offset _screenToCanvas(Offset screenPos) {
    final local = screenPos - widget.panOffset;
    return Offset(local.dx / widget.scale, local.dy / widget.scale);
  }

  // ── Calcula el anchor más cercano al punto en el nodo iluminado ──
  String _nearestAnchorForPoint(DiagramNode node, Offset canvasPos) {
    final points = {
      'top': node.getInputPoint(),
      'bottom': node.getOutputPoint(),
      'left': node.getLeftPoint(),
      'right': node.getRightPoint(),
    };
    String best = 'bottom';
    double minDist = double.infinity;
    for (final e in points.entries) {
      final d = (canvasPos - e.value).distance;
      if (d < minDist) {
        minDist = d;
        best = e.key;
      }
    }
    return best;
  }

  // ── Aplica la reconexión del endpoint al nodo/anchor detectado ──
  void _applyEndpointReconnect() {
    final conn = _draggingEndpointConnection;
    final hovNode = _endpointHoveredNode;
    if (conn == null) return;

    if (hovNode != null && _endpointHoveredAnchor != null) {
      final anchor = _anchorFromString(_endpointHoveredAnchor!);
      setState(() {
        if (_isDraggingSourceEndpoint) {
          // Reconectar source: creamos una nueva conexión con source cambiado
          // No podemos cambiar source (final), así que notificamos al padre
          // Aquí marcamos los campos que sí podemos cambiar
          conn.sourceAnchor = anchor;
          conn.midPointOffset = null;
          conn.sourceOffset = 0.0;
        } else {
          conn.targetAnchor = anchor;
          conn.midPointOffset = null;
          conn.targetOffset = 0.0;
        }
      });
      // Notificar al padre para reconexión completa (cambio de nodo)
      if (_isDraggingSourceEndpoint && hovNode != conn.source) {
        widget.onEndpointReconnect?.call(conn, hovNode, true);
      } else if (!_isDraggingSourceEndpoint && hovNode != conn.target) {
        widget.onEndpointReconnect?.call(conn, hovNode, false);
      }
      widget.onConnectionDragEnd?.call();
    }
    // Si no hay nodo, la flecha vuelve al estado original (no cambia nada)

    setState(() {
      _isDraggingEndpoint = false;
      _draggingEndpointConnection = null;
      _endpointDragCurrentPos = null;
      _endpointHoveredNode = null;
      _endpointHoveredAnchor = null;
    });
  }

  ConnectionAnchor _anchorFromString(String s) {
    switch (s) {
      case 'top':
        return ConnectionAnchor.top;
      case 'bottom':
        return ConnectionAnchor.bottom;
      case 'left':
        return ConnectionAnchor.left;
      case 'right':
        return ConnectionAnchor.right;
      default:
        return ConnectionAnchor.auto;
    }
  }
}
