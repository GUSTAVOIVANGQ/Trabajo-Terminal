import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_links.dart';
import '../l10n/app_text.dart';
import '../widgets/gradient_scaffold.dart';

/// Qué es la app, su versión y a dónde acudir.
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  static const _icon = 'assets/icon/app_icon.png';

  final Future<PackageInfo> _info = PackageInfo.fromPlatform();
  String _version = '';

  @override
  void initState() {
    super.initState();
    _info.then((info) {
      if (!mounted) return;
      setState(() => _version = info.buildNumber.isEmpty
          ? info.version
          : '${info.version} (${info.buildNumber})');
    }).catchError((_) {});
  }

  Future<bool> _open(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  /// Abre el enlace; si el teléfono no puede, lo copia.
  Future<void> _openOrCopy(Uri uri, String text, String copied) async {
    if (await _open(uri)) return;
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(copied)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GradientScaffold(
      title: tr('Acerca de FlowCode'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(_icon, width: 88, height: 88),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'FlowCode',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          if (_version.isNotEmpty)
            Text(
              tr('Versión {0}', [_version]),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          const SizedBox(height: 16),
          Text(
            tr('Herramienta técnica de apoyo para diseñar diagramas de flujo ISO 5807 y generar código C.'),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.lock_outline),
                  title: Text(tr('Política de privacidad')),
                  trailing: const Icon(Icons.open_in_new),
                  onTap: () => _openOrCopy(
                      privacyPolicyUri,
                      privacyPolicyUri.toString(),
                      tr('Enlace copiado')),
                ),
                ListTile(
                  leading: const Icon(Icons.mail_outline),
                  title: Text(tr('Enviar comentarios')),
                  subtitle: const Text(supportEmail),
                  onTap: () => _openOrCopy(
                      supportMailUri(
                          subject: tr('Soporte FlowCode - Consulta')),
                      supportEmail,
                      tr('Correo copiado: {0}', [supportEmail])),
                ),
                ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: Text(tr('Licencias de código abierto')),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => showLicensePage(
                    context: context,
                    applicationName: 'FlowCode',
                    applicationVersion: _version,
                    applicationIcon: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Image.asset(_icon, width: 48, height: 48),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            tr('Sin compras ni suscripciones. La pestaña «Ejecutar» usa OnlineGDB, un sitio ajeno que puede mostrar anuncios.'),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          Text(
            tr('Trabajo Terminal · ESCOM-IPN'),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
