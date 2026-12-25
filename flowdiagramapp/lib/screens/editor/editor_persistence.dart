part of '../editor_screen.dart';

/// Carga, guardado, autoguardado y navegación con cambios sin guardar.
mixin _EditorPersistenceMixin
    on
        _EditorScreenStateBase,
        _EditorHistoryMixin,
        _EditorConnectionsMixin,
        _EditorNodesMixin {
  void _loadDiagram(SavedDiagram diagram) {
    final loadedNodes = _cloneNodes(diagram.nodes);
    final loadedNodeById = {for (final node in loadedNodes) node.id: node};
    final loadedConnections =
        _cloneConnections(diagram.connections, loadedNodeById);

    setState(() {
      nodes.clear();
      connections.clear();

      // Agregar nodos y conexiones del diagrama cargado
      nodes.addAll(loadedNodes);
      connections.addAll(loadedConnections);
      selectedNode = null;
      selectedConnection = null;
      connectionStart = null;
      isConnecting = false;

      // Almacenar referencia al diagrama actual. Guardar una plantilla crea
      // un diagrama propio en lugar de modificarla.
      currentDiagram =
          diagram.isTemplate ? diagram.copyFromTemplate() : diagram;
      _hasUnsavedChanges = false;
    });

    _resetHistoryFromCurrentState();

    _keepDiagramFitted = true;
    _fitDiagramAfterLayout();
  }

  Future<void> _initializeAutoSave() async {
    final userId = _authService.currentUser?.uid;
    final enabled =
        await _autoSaveSettingsService.isAutoSaveEnabled(userId: userId);

    if (!mounted) return;

    _autoSaveEnabled = enabled;
    _configureAutoSaveTimer();
  }

  void _configureAutoSaveTimer() {
    _autoSaveTimer?.cancel();

    if (!_autoSaveEnabled) {
      return;
    }

    _autoSaveTimer = Timer.periodic(_autoSaveInterval, (_) {
      _performAutoSave();
    });
  }

  /// Si el diagrama ya está guardado y basta con actualizarlo.
  bool get _isStored => currentDiagram?.isStored ?? false;

  Future<void> _performAutoSave() async {
    if (!_autoSaveEnabled || _isAutoSaving || !_hasUnsavedChanges) {
      return;
    }

    _isAutoSaving = true;

    try {
      final now = DateTime.now();
      final userId = _getCurrentUserId();

      if (!_isStored) {
        final String draftName = currentDiagram?.name ??
            'borrador_${DateFormat('yyyyMMdd_HHmmss').format(now)}';
        final draftDiagram = SavedDiagram(
          name: draftName,
          description: currentDiagram?.description ?? 'Autoguardado',
          createdAt: now,
          updatedAt: now,
          nodes: nodes,
          connections: connections,
          userId: userId,
        );

        final id = await _databaseService.saveDiagram(draftDiagram);

        if (!mounted) return;

        setState(() {
          currentDiagram = draftDiagram.copyWith(id: id);
          _markCurrentStateAsSavedInHistory();
        });
      } else {
        final updatedDiagram = currentDiagram!.copyWith(
          updatedAt: now,
          nodes: nodes,
          connections: connections,
          userId: currentDiagram!.userId ?? userId,
        );

        await _databaseService.updateDiagram(updatedDiagram);

        if (!mounted) return;

        setState(() {
          currentDiagram = updatedDiagram;
          _markCurrentStateAsSavedInHistory();
        });
      }
    } catch (_) {
      // El autoguardado no debe bloquear la edición si falla.
    } finally {
      _isAutoSaving = false;
    }
  }

  // Control de navegación hacia atrás con verificación de cambios sin guardar
  Future<void> _handleBackNavigation(BuildContext context) async {
    if (!_hasUnsavedChanges) {
      Navigator.pop(context);
      return;
    }

    final bool shouldDiscard = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('¿Descartar cambios?'),
            content: const Text(
              'Hay cambios sin guardar. ¿Estás seguro de que quieres salir sin guardar?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: FilledButton.styleFrom(backgroundColor: Colors.red),
                child: const Text('Descartar'),
              ),
            ],
          ),
        ) ??
        false;

    if (shouldDiscard && mounted) {
      Navigator.pop(context);
    }
  }

  // Mostrar diálogo para guardar el diagrama
  Future<void> _showSaveDiagramDialog() async {
    final Map<String, dynamic>? result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => SaveDiagramDialog(
        initialName: currentDiagram?.name,
        initialDescription: currentDiagram?.description,
        isUpdate: _isStored,
      ),
    );

    if (result != null && mounted) {
      final now = DateTime.now();
      final userId = _getCurrentUserId(); // Obtener userId actual

      try {
        if (!_isStored) {
          // Crear un nuevo diagrama con el userId del usuario actual
          final newDiagram = SavedDiagram(
            name: result['name'],
            description: result['description'],
            createdAt: now,
            updatedAt: now,
            nodes: nodes,
            connections: connections,
            userId: userId, // Asignar el userId
          );

          final id = await _databaseService.saveDiagram(newDiagram);
          setState(() {
            currentDiagram = newDiagram.copyWith(id: id);
            _markCurrentStateAsSavedInHistory();
          });
          // _showSnackBar('Diagrama guardado correctamente');
        } else {
          // Actualizar diagrama existente (mantener userId original o asignar si no tiene)
          final updatedDiagram = currentDiagram!.copyWith(
            name: result['name'],
            description: result['description'],
            updatedAt: now,
            nodes: nodes,
            connections: connections,
            userId:
                currentDiagram!.userId ?? userId, // Mantener userId o asignar
          );

          await _databaseService.updateDiagram(updatedDiagram);
          setState(() {
            currentDiagram = updatedDiagram;
            _markCurrentStateAsSavedInHistory();
          });
          // _showSnackBar('Diagrama actualizado correctamente');
        }
      } catch (e) {
        // _showSnackBar('Error al guardar: ${e.toString()}');
      }
    }
  }

  // Navegar a la pantalla de carga de diagramas
  Future<void> _navigateToLoadDiagram(BuildContext context) async {
    // Verificar si hay cambios sin guardar
    if (_hasUnsavedChanges) {
      final bool? shouldProceed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Cambios sin guardar'),
          content: const Text(
            'Hay cambios sin guardar. ¿Deseas guardar antes de continuar?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('No guardar'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await _showSaveDiagramDialog();
              },
              child: const Text('Guardar'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(null),
              child: const Text('Cancelar'),
            ),
          ],
        ),
      );

      if (shouldProceed == null) {
        return; // Operación cancelada
      }

      if (shouldProceed) {
        // El usuario eligió guardar, esperamos a que termine
        await _showSaveDiagramDialog();
      }
    }

    // Ahora navegamos a la pantalla de carga
    if (!mounted) return;

    final result = await Navigator.push<SavedDiagram?>(
      context,
      MaterialPageRoute(builder: (context) => const LoadDiagramScreen()),
    );

    // Si se seleccionó un diagrama, cargarlo
    if (result != null && mounted) {
      _loadDiagram(result);
    }
  }
}
