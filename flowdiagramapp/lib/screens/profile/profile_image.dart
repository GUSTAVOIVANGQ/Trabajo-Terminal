part of '../profile_screen.dart';

/// Foto de perfil: carga, selección y copia al almacenamiento local.
mixin _ProfileImageMixin on _ProfileScreenStateBase {
  String _getProfileImageStorageKey(UserModel user) {
    return 'profile_image_path_${user.uid}';
  }

  Future<void> _loadProfileImage() async {
    final user = _authService.currentUser;
    if (user == null) return;

    final prefs = await SharedPreferences.getInstance();
    final storageKey = _getProfileImageStorageKey(user);
    final savedPath = prefs.getString(storageKey);

    if (savedPath == null) return;

    final savedFile = File(savedPath);
    if (!await savedFile.exists()) {
      await prefs.remove(storageKey);
      return;
    }

    if (mounted) {
      setState(() {
        _profileImagePath = savedPath;
      });
    }
  }

  Future<String> _copyImageToLocalStorage(
      String sourcePath, UserModel user) async {
    final appDirectory = await getApplicationDocumentsDirectory();
    final profileImagesDirectory = Directory(
      p.join(appDirectory.path, 'profile_images'),
    );

    if (!await profileImagesDirectory.exists()) {
      await profileImagesDirectory.create(recursive: true);
    }

    final extension =
        p.extension(sourcePath).isNotEmpty ? p.extension(sourcePath) : '.jpg';
    final targetPath = p.join(
      profileImagesDirectory.path,
      '${user.uid}_avatar$extension',
    );

    final copiedFile = await File(sourcePath).copy(targetPath);
    return copiedFile.path;
  }

  Future<void> _pickAndSaveProfileImage() async {
    if (_isPickingImage) return;

    final user = _authService.currentUser;
    if (user == null) return;

    setState(() => _isPickingImage = true);

    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1200,
      );

      if (pickedFile == null) return;

      final localImagePath = await _copyImageToLocalStorage(
        pickedFile.path,
        user,
      );

      final prefs = await SharedPreferences.getInstance();
      final storageKey = _getProfileImageStorageKey(user);
      final previousImagePath = prefs.getString(storageKey);
      await prefs.setString(storageKey, localImagePath);

      if (previousImagePath != null && previousImagePath != localImagePath) {
        final previousFile = File(previousImagePath);
        if (await previousFile.exists()) {
          await previousFile.delete();
        }
      }

      if (mounted) {
        setState(() {
          _profileImagePath = localImagePath;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(tr('Foto de perfil actualizada localmente')),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(tr('No se pudo actualizar la foto: {0}', [e])),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isPickingImage = false);
      }
    }
  }
}
