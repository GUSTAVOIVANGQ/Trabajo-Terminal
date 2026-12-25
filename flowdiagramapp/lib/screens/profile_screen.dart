import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_service.dart';
import '../services/theme_service.dart';
import '../services/sync_service.dart';
import '../services/database_service.dart';
import '../services/auto_save_settings_service.dart';
import '../models/user_model.dart';
import 'login_screen.dart';
import 'admin_metrics_screen.dart';
import '../widgets/gradient_scaffold.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';
import '../l10n/app_text.dart';

part 'profile/profile_preferences.dart';
part 'profile/profile_image.dart';
part 'profile/profile_account.dart';
part 'profile/profile_tour.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

abstract class _ProfileScreenStateBase extends State<ProfileScreen> {
  final AuthService _authService = AuthService();
  final SyncService _syncService = SyncService();
  final DatabaseService _databaseService = DatabaseService();
  final AutoSaveSettingsService _autoSaveSettingsService =
      AutoSaveSettingsService();
  final ImagePicker _imagePicker = ImagePicker();
  bool _isSyncing = false;
  bool _isDeleting = false;
  bool _isPickingImage = false;
  String? _profileImagePath;
  bool _autoSaveEnabled = false;
  bool _updatingAutoSavePreference = false;
  bool _telemetryConsent = false;
  bool _updatingTelemetryConsent = false;
  bool _crashReportsConsent = false;
  bool _updatingCrashReportsConsent = false;
  bool _autoSyncEnabled = false;

  final GlobalKey _avatarKey = GlobalKey();
  final GlobalKey _settingsKey = GlobalKey();
  final GlobalKey _syncKey = GlobalKey();
}

class _ProfileScreenState extends _ProfileScreenStateBase
    with
        _ProfilePreferencesMixin,
        _ProfileImageMixin,
        _ProfileAccountMixin,
        _ProfileTourMixin {
  @override
  void initState() {
    super.initState();
    _loadProfileImage();
    _loadAutoSavePreference();
    _loadTelemetryConsent();
    _loadCrashReportsConsent();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkFirstTimeProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;
    if (user == null) {
      return const LoginScreen();
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GradientScaffold(
      title: tr('Mi Perfil'),
      actions: [
        IconButton(
          icon: const Icon(Icons.settings),
          onPressed: () {
            if (_settingsKey.currentContext != null) {
              Scrollable.ensureVisible(_settingsKey.currentContext!,
                  duration: const Duration(milliseconds: 500));
            }
          },
        )
      ],
      body: Container(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.only(
                top: 32.0, left: 16, right: 16, bottom: 24),
            child: Column(
              children: [
                // Tarjeta de perfil con avatar superpuesto
                Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 50),
                      width: double.infinity,
                      padding: const EdgeInsets.only(
                          top: 60, left: 24, right: 24, bottom: 24),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E293B) : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color:
                                Colors.black.withOpacity(isDark ? 0.3 : 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          const SizedBox(height: 8),
                          Text(
                            user.displayName.isEmpty
                                ? tr('Usuario')
                                : user.displayName,
                            style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : Colors.black87),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '@${user.email.split("@")[0]}',
                            style: TextStyle(
                                fontSize: 16,
                                color: isDark
                                    ? Colors.grey[400]
                                    : Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                    // Imagen de perfil circular sobresaliendo arriba
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                            color:
                                isDark ? const Color(0xFF1E293B) : Colors.white,
                            width: 4),
                      ),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          GestureDetector(
                            onTap: _isPickingImage
                                ? null
                                : _pickAndSaveProfileImage,
                            child: CircleAvatar(
                              radius: 50,
                              backgroundColor:
                                  user.isAdmin ? Colors.purple : Colors.blue,
                              foregroundImage: _profileImagePath != null
                                  ? FileImage(File(_profileImagePath!))
                                  : null,
                              child: _profileImagePath == null
                                  ? Text(
                                      user.displayName.isNotEmpty
                                          ? user.displayName
                                              .substring(0, 1)
                                              .toUpperCase()
                                          : 'U',
                                      style: const TextStyle(
                                        fontSize: 32,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                          Positioned(
                            right: -4,
                            bottom: -4,
                            child: Material(
                              color: Theme.of(context).primaryColor,
                              shape: const CircleBorder(),
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: _isPickingImage
                                    ? null
                                    : _pickAndSaveProfileImage,
                                child: Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: _isPickingImage
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.photo_camera,
                                          size: 18,
                                          color: Colors.white,
                                        ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                _buildGradientButton(
                  text: tr('Editar Perfil'),
                  colors: [const Color(0xFF6A11CB), const Color(0xFF2575FC)],
                  onTap: () => _showUserDetailsDialog(),
                ),

                const SizedBox(height: 24),

                _buildSectionCard(
                  title: tr('Información de la cuenta'),
                  children: [
                    _buildListTile(
                        icon: Icons.email_outlined,
                        title: user.email,
                        subtitle: tr('Correo electrónico')),
                    _buildListTile(
                        icon: Icons.person_outline,
                        title: user.displayName.isNotEmpty
                            ? user.displayName
                            : tr('Usuario'),
                        subtitle: tr('Nombre de usuario')),
                    _buildListTile(
                        icon: Icons.calendar_today_outlined,
                        title: DateFormat("dd/MM/yyyy").format(user.createdAt),
                        subtitle: tr('Fecha de registro')),
                    _buildListTile(
                        icon: Icons.access_time_outlined,
                        title: DateFormat("dd/MM/yyyy HH:mm")
                            .format(user.lastLogin),
                        subtitle: tr('Último acceso')),
                  ],
                ),

                /*_buildSectionCard(
                  title: 'Mis Métricas',
                  children: [
                    ListTile(
                      leading: const Icon(Icons.analytics_outlined),
                      title: const Text('Ver estadísticas de uso y progreso'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.of(context).push(MaterialPageRoute(builder: (context) => const MetricsScreen()));
                      },
                    ),
                    if (user.metrics.isNotEmpty) ...[
                      const Divider(height: 1),
                      if (user.metrics.containsKey("diagramas_creados"))
                        _buildListTile(icon: Icons.account_tree, title: user.metrics["diagramas_creados"].toString(), subtitle: 'Diagramas creados'),
                      if (user.metrics.containsKey("codigo_generado"))
                        _buildListTile(icon: Icons.code, title: user.metrics["codigo_generado"].toString(), subtitle: 'Código generado'),
                      if (user.metrics.containsKey("total_validaciones"))
                        _buildListTile(icon: Icons.check_circle, title: user.metrics["total_validaciones"].toString(), subtitle: 'Validaciones realizadas'),
                    ]
                  ],
                ),*/

                /*_buildSectionCard(
                  title: 'Seguridad',
                  children: [
                    ListTile(
                      leading: const Icon(Icons.security_outlined),
                      title: const Text('Cambiar contraseña, sesiones'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _showComingSoonToast('Seguridad'),
                    ),
                  ],
                ),

                _buildSectionCard(
                  title: 'Cuentas conectadas',
                  children: [
                    ListTile(
                      leading: const Icon(Icons.link_outlined),
                      title: Row(
                        children: [
                          _buildIconBadge(Icons.code, isDark ? Colors.white : Colors.black),
                          const SizedBox(width: 8),
                          _buildIconBadge(Icons.brush, Colors.blue),
                          const SizedBox(width: 8),
                          _buildIconBadge(Icons.g_mobiledata, Colors.red),
                        ],
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _showComingSoonToast('Cuentas conectadas'),
                    ),
                  ],
                ),*/

                _buildSectionCard(
                  key: _settingsKey,
                  title: tr('Configuración general'),
                  children: [
                    ListenableBuilder(
                      listenable: ThemeService(),
                      builder: (context, child) {
                        return ListTile(
                          leading: const Icon(Icons.palette_outlined),
                          title: Text(tr('Tema')),
                          trailing: DropdownButtonHideUnderline(
                            child: DropdownButton<AppThemeMode>(
                              value: ThemeService().currentTheme,
                              items: [
                                DropdownMenuItem(
                                  value: AppThemeMode.light,
                                  child: Text(tr('Modo Claro')),
                                ),
                                DropdownMenuItem(
                                  value: AppThemeMode.dark,
                                  child: Text(tr('Modo Oscuro')),
                                ),
                                DropdownMenuItem(
                                  value: AppThemeMode.system,
                                  child: Text(tr('Seguir sistema')),
                                ),
                              ],
                              onChanged: (AppThemeMode? mode) {
                                if (mode != null) {
                                  ThemeService().setTheme(mode);
                                }
                              },
                            ),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    SwitchListTile.adaptive(
                      secondary: const Icon(Icons.save_as_outlined),
                      title: Text(tr('Autoguardado (2s)')),
                      subtitle: Text(_updatingAutoSavePreference
                          ? tr('Guardando...')
                          : tr('Guarda cambios automáticamente')),
                      value: _autoSaveEnabled,
                      onChanged: _updatingAutoSavePreference
                          ? null
                          : _updateAutoSavePreference,
                    ),
                    const Divider(height: 1),
                    SwitchListTile.adaptive(
                      secondary: const Icon(Icons.analytics_outlined),
                      title: Text(tr('Telemetría de uso')),
                      value: user.isGuest ? false : _telemetryConsent,
                      onChanged: user.isGuest || _updatingTelemetryConsent
                          ? null
                          : _updateTelemetryConsent,
                    ),
                    const Divider(height: 1),
                    SwitchListTile.adaptive(
                      secondary: const Icon(Icons.bug_report_outlined),
                      title: Text(tr('Reportes de fallos')),
                      value: user.isGuest ? false : _crashReportsConsent,
                      onChanged: user.isGuest || _updatingCrashReportsConsent
                          ? null
                          : _updateCrashReportsConsent,
                    ),
                  ],
                ),

                _buildSectionCard(
                  key: _syncKey,
                  title: tr('Datos'),
                  children: [
                    SwitchListTile.adaptive(
                      secondary: _isSyncing
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.cloud_sync, color: Colors.blue),
                      title: Text(tr('Sincronizar datos')),
                      subtitle: Text(user.isGuest
                          ? tr('No disponible para invitados')
                          : tr(
                              'Respalda tus diagramas en la nube automáticamente')),
                      value: _autoSyncEnabled,
                      onChanged: user.isGuest || _isSyncing
                          ? null
                          : (bool value) {
                              setState(() {
                                _autoSyncEnabled = value;
                              });
                              if (value) {
                                _performSync();
                              }
                            },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: _isDeleting
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.red))
                          : const Icon(Icons.delete_forever, color: Colors.red),
                      title: Text(
                          user.isGuest
                              ? tr('Eliminar datos locales')
                              : tr('Eliminar cuenta'),
                          style: const TextStyle(color: Colors.red)),
                      trailing:
                          const Icon(Icons.chevron_right, color: Colors.red),
                      enabled: !_isDeleting,
                      onTap: user.isGuest
                          ? _deleteGuestData
                          : _showDeleteAccountDialog,
                    ),
                  ],
                ),

                if (user.isAdmin) ...[
                  _buildSectionCard(
                    title: tr('Administración'),
                    children: [
                      ListTile(
                        leading: const Icon(Icons.admin_panel_settings,
                            color: Colors.purple),
                        title: Text(tr('Panel de Administración')),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.of(context).push(MaterialPageRoute(
                              builder: (context) =>
                                  const AdminMetricsScreen()));
                        },
                      ),
                    ],
                  ),
                ],

                const SizedBox(height: 16),

                _buildGradientButton(
                  text: tr('Cerrar Sesión'),
                  colors: [Colors.red.shade400, Colors.red.shade700],
                  onTap: _signOut,
                ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGradientButton(
      {required String text,
      required List<Color> colors,
      required VoidCallback onTap}) {
    return Container(
      width: double.infinity,
      height: 50,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: colors),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: colors.last.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(25),
          onTap: onTap,
          child: Center(
            child: Text(
              text,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard(
      {required String title, required List<Widget> children, Key? key}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      key: key,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.02),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding:
                const EdgeInsets.only(left: 16, top: 16, right: 16, bottom: 8),
            child: Text(
              title,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87),
            ),
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _buildListTile(
      {required IconData icon,
      required String title,
      required String subtitle}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListTile(
      leading: Icon(icon, color: isDark ? Colors.grey[400] : Colors.grey[700]),
      title: Text(title,
          style: TextStyle(
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white : Colors.black87)),
      subtitle: Text(subtitle,
          style:
              TextStyle(color: isDark ? Colors.grey[400] : Colors.grey[600])),
    );
  }
}
