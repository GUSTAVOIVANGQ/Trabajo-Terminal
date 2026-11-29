part of '../editor_screen.dart';

/// Instantánea del diagrama usada por el historial de deshacer/rehacer.
class _DiagramHistorySnapshot {
  final List<DiagramNode> nodes;
  final List<Connection> connections;
  final String? selectedNodeId;

  const _DiagramHistorySnapshot({
    required this.nodes,
    required this.connections,
    required this.selectedNodeId,
  });
}

/// Historial de cambios del editor: instantáneas, deshacer y rehacer.
mixin _EditorHistoryMixin on _EditorScreenStateBase {
  List<DiagramNode> _cloneNodes(List<DiagramNode> sourceNodes) {
    return sourceNodes
        .map(
          (node) => node.copyWith(
            position: Offset(node.position.dx, node.position.dy),
            metadata: Map<String, dynamic>.from(node.metadata),
          ),
        )
        .toList();
  }

  List<Connection> _cloneConnections(
    List<Connection> sourceConnections,
    Map<String, DiagramNode> nodeById,
  ) {
    final clonedConnections = <Connection>[];

    for (final connection in sourceConnections) {
      final source = nodeById[connection.source.id];
      final target = nodeById[connection.target.id];

      if (source == null || target == null) continue;

      clonedConnections.add(
        Connection(
          source: source,
          target: target,
          label: connection.label,
          isLoopBack: connection.isLoopBack,
          sourceAnchor: connection.sourceAnchor,
          targetAnchor: connection.targetAnchor,
        ),
      );
    }

    return clonedConnections;
  }

  _DiagramHistorySnapshot _createSnapshotFromCurrentState() {
    final snapshotNodes = _cloneNodes(nodes);
    final nodeById = {for (final node in snapshotNodes) node.id: node};
    final snapshotConnections = _cloneConnections(connections, nodeById);

    return _DiagramHistorySnapshot(
      nodes: snapshotNodes,
      connections: snapshotConnections,
      selectedNodeId: selectedNode?.id,
    );
  }

  void _applySnapshot(_DiagramHistorySnapshot snapshot) {
    _isApplyingHistory = true;

    final restoredNodes = _cloneNodes(snapshot.nodes);
    final restoredNodeById = {for (final node in restoredNodes) node.id: node};
    final restoredConnections =
        _cloneConnections(snapshot.connections, restoredNodeById);

    nodes
      ..clear()
      ..addAll(restoredNodes);
    connections
      ..clear()
      ..addAll(restoredConnections);

    selectedNode = snapshot.selectedNodeId != null
        ? restoredNodeById[snapshot.selectedNodeId!]
        : null;
    selectedConnection = null;
    connectionStart = null;
    isConnecting = false;

    _isApplyingHistory = false;
  }

  void _updateUnsavedChangesFlagFromHistory() {
    _hasUnsavedChanges =
        _savedHistoryIndex < 0 || _historyIndex != _savedHistoryIndex;
  }

  void _resetHistoryFromCurrentState() {
    _history
      ..clear()
      ..add(_createSnapshotFromCurrentState());
    _historyIndex = 0;
    _savedHistoryIndex = 0;
    _updateUnsavedChangesFlagFromHistory();
  }

  void _recordHistoryState() {
    if (_isApplyingHistory) return;

    if (_historyIndex >= 0 && _historyIndex < _history.length - 1) {
      _history.removeRange(_historyIndex + 1, _history.length);
      if (_savedHistoryIndex > _historyIndex) {
        _savedHistoryIndex = -1;
      }
    }

    _history.add(_createSnapshotFromCurrentState());
    _historyIndex = _history.length - 1;

    if (_history.length > _maxHistoryStates) {
      _history.removeAt(0);
      _historyIndex--;

      if (_savedHistoryIndex >= 0) {
        _savedHistoryIndex--;
        if (_savedHistoryIndex < 0) {
          _savedHistoryIndex = -1;
        }
      }
    }

    _updateUnsavedChangesFlagFromHistory();
  }

  void _markCurrentStateAsSavedInHistory() {
    _savedHistoryIndex = _historyIndex;
    _updateUnsavedChangesFlagFromHistory();
  }

  void _undo() {
    if (!_canUndo) return;

    setState(() {
      _historyIndex--;
      _applySnapshot(_history[_historyIndex]);
      _updateUnsavedChangesFlagFromHistory();
    });
  }

  void _redo() {
    if (!_canRedo) return;

    setState(() {
      _historyIndex++;
      _applySnapshot(_history[_historyIndex]);
      _updateUnsavedChangesFlagFromHistory();
    });
  }
}
