part of '../profile_screen.dart';

/// Acciones de cuenta: cerrar sesión, sincronizar, eliminar cuenta y
/// diálogos de datos del usuario.
mixin _ProfileAccountMixin on _ProfileScreenStateBase {
  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr('Cerrar Sesión')),
        content: Text(tr('¿Estás seguro de que deseas cerrar sesión?')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(tr('Cancelar')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(tr('Cerrar Sesión')),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _authService.signOut();
      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  /// Ejecuta sincronización inteligente
  Future<void> _performSync() async {
    setState(() => _isSyncing = true);

    try {
      final result = await _syncService.syncDiagrams();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result.success
                  ? tr(
                      '✓ Sincronización completada: {0} subidos, {1} descargados',
                      [
                          result.uploaded,
                          result.downloaded
                        ])
                  : tr('⚠ Sincronización parcial: {0}',
                      [result.errors.join(", ")]),
            ),
            backgroundColor: result.success ? Colors.green : Colors.orange,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(tr('Error: {0}', [e.toString()])),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSyncing = false);
      }
    }
  }

  /// Muestra diálogo para eliminar cuenta
  Future<void> _showDeleteAccountDialog() async {
    final passwordController = TextEditingController();
    String? errorMessage;
    String progressMessage = '';
    bool isProcessing = false;

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.warning_amber_rounded,
                  color: Colors.red, size: 28),
              const SizedBox(width: 8),
              Text(tr('Eliminar cuenta')),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('⚠️ Esta acción es IRREVERSIBLE'),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  tr('Se eliminarán permanentemente:\n'
                      '• Tu cuenta de usuario\n'
                      '• Todos tus diagramas sincronizados\n'
                      '• Tus datos de uso\n'
                      '• Todos los datos asociados'),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  enabled: !isProcessing,
                  decoration: InputDecoration(
                    labelText: tr('Confirma tu contraseña'),
                    hintText: tr('Ingresa tu contraseña actual'),
                    border: const OutlineInputBorder(),
                    errorText: errorMessage,
                    prefixIcon: const Icon(Icons.lock),
                  ),
                ),
                if (progressMessage.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          progressMessage,
                          style:
                              TextStyle(color: Colors.grey[600], fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed:
                  isProcessing ? null : () => Navigator.pop(context, false),
              child: Text(tr('Cancelar')),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              onPressed: isProcessing
                  ? null
                  : () async {
                      if (passwordController.text.isEmpty) {
                        setDialogState(() {
                          errorMessage = tr('Ingresa tu contraseña');
                        });
                        return;
                      }

                      setDialogState(() {
                        isProcessing = true;
                        errorMessage = null;
                        progressMessage = tr('Iniciando...');
                      });

                      // Se lee antes: al borrar la cuenta ya no hay usuario.
                      final userId = _authService.currentUser?.uid;

                      try {
                        await _authService.deleteAccountAndAllData(
                          password: passwordController.text,
                          onProgress: (message) {
                            if (context.mounted) {
                              setDialogState(() {
                                progressMessage = message;
                              });
                            }
                          },
                        );

                        // Eliminar datos locales también
                        if (userId != null) {
                          await _databaseService.deleteDiagramsByUser(userId);
                        }

                        if (context.mounted) {
                          Navigator.pop(context, true);
                        }
                      } catch (e) {
                        if (context.mounted) {
                          setDialogState(() {
                            isProcessing = false;
                            progressMessage = '';
                            errorMessage =
                                e.toString().replaceAll('Exception: ', '');
                          });
                        }
                      }
                    },
              child: isProcessing
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(tr('Eliminar cuenta')),
            ),
          ],
        ),
      ),
    );

    passwordController.dispose();

    if (confirmed == true && mounted) {
      // Cuenta eliminada exitosamente, redirigir a login
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('Tu cuenta ha sido eliminada')),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  /// Elimina datos locales para usuarios invitados
  Future<void> _deleteGuestData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr('Eliminar datos locales')),
        content: Text(
          tr('¿Estás seguro de que deseas eliminar todos tus diagramas guardados localmente?\n\n'
              'Esta acción no se puede deshacer.'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr('Cancelar')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr('Eliminar')),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isDeleting = true);

    try {
      final user = _authService.currentUser;
      if (user != null) {
        await _databaseService.deleteDiagramsByUser(user.uid);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(tr('✓ Datos locales eliminados')),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(tr('Error: {0}', [e.toString()])),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isDeleting = false);
      }
    }
  }

  void _showUserDetailsDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final user = _authService.currentUser;
            if (user == null) return const SizedBox.shrink();

            // Buenas prácticas de seguridad: Enmascarar el ID de usuario
            final String maskedUid = user.uid.length > 8
                ? '${user.uid.substring(0, 4)}****${user.uid.substring(user.uid.length - 4)}'
                : '****';

            final isDark = Theme.of(context).brightness == Brightness.dark;

            return AlertDialog(
              backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
              title: Row(
                children: [
                  Icon(Icons.security,
                      color: isDark ? Colors.blue[300] : Colors.blue),
                  const SizedBox(width: 8),
                  Text(tr('Datos del Usuario'),
                      style: TextStyle(
                          color: isDark ? Colors.white : Colors.black87)),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline,
                              color: Colors.red, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              tr('Información confidencial. No compartas tu ID.'),
                              style: const TextStyle(
                                  color: Colors.red, fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildDialogInfoRow(Icons.badge_outlined,
                        tr('ID de Usuario'), maskedUid, isDark),
                    const Divider(),
                    _buildDialogInfoRow(
                        Icons.email_outlined, tr('Email'), user.email, isDark),
                    const Divider(),
                    _buildDialogInfoRow(
                      Icons.person_outline,
                      tr('Nombre'),
                      user.displayName.isNotEmpty
                          ? user.displayName
                          : tr('No especificado'),
                      isDark,
                      trailing: IconButton(
                        icon: const Icon(Icons.edit,
                            size: 18, color: Colors.blue),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        tooltip: tr('Editar nombre'),
                        onPressed: () async {
                          await _showEditNameDialog();
                          setDialogState(
                              () {}); // Refresca los datos en el diálogo
                        },
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(tr('Cerrar')),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showEditNameDialog() async {
    final user = _authService.currentUser;
    if (user == null || user.isGuest) return;

    final TextEditingController nameController =
        TextEditingController(text: user.displayName);
    bool isSaving = false;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          return AlertDialog(
            backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
            title: Text(tr('Editar Nombre'),
                style:
                    TextStyle(color: isDark ? Colors.white : Colors.black87)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  enabled: !isSaving,
                  decoration: InputDecoration(
                    labelText: tr('Nuevo nombre'),
                    border: const OutlineInputBorder(),
                    labelStyle: TextStyle(
                        color: isDark ? Colors.grey[400] : Colors.grey[600]),
                  ),
                  style:
                      TextStyle(color: isDark ? Colors.white : Colors.black87),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: isSaving ? null : () => Navigator.pop(context),
                child: Text(tr('Cancelar')),
              ),
              FilledButton(
                onPressed: isSaving
                    ? null
                    : () async {
                        final newName = nameController.text.trim();
                        if (newName.isEmpty || newName == user.displayName) {
                          Navigator.pop(context);
                          return;
                        }

                        setDialogState(() => isSaving = true);
                        try {
                          await _authService.updateDisplayName(newName);
                          if (mounted) {
                            setState(() {}); // Actualiza la pantalla principal
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text(
                                      tr('Nombre actualizado correctamente')),
                                  backgroundColor: Colors.green),
                            );
                          }
                        } catch (e) {
                          if (mounted) {
                            setDialogState(() => isSaving = false);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text(e.toString()),
                                  backgroundColor: Colors.red),
                            );
                          }
                        }
                      },
                child: isSaving
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : Text(tr('Guardar')),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDialogInfoRow(
      IconData icon, String label, String value, bool isDark,
      {Widget? trailing}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon,
              size: 20, color: isDark ? Colors.grey[400] : Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.grey[400] : Colors.grey[600])),
                const SizedBox(height: 2),
                Text(value,
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: isDark ? Colors.white : Colors.black87)),
              ],
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }
}
