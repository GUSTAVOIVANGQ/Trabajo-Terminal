import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_links.dart';
import '../widgets/gradient_scaffold.dart';
import '../l10n/app_text.dart';

class PrivacyNoticeScreen extends StatelessWidget {
  const PrivacyNoticeScreen({super.key});

  Widget _buildSection({
    required BuildContext context,
    required String title,
    required String body,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GradientScaffold(
      title: tr('Aviso de Privacidad'),
      body: Container(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('FlowCode - Aviso de Privacidad'),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  tr('Última actualización: diciembre 2026'),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                ),
                const SizedBox(height: 20),
                _buildSection(
                  context: context,
                  title: tr('1. Responsable'),
                  body: tr(
                      'Gustavo Iván García Quiroz, como Trabajo Terminal de ESCOM-IPN. Contacto: {0}.', [supportEmail]),
                ),
                _buildSection(
                  context: context,
                  title: tr('2. Datos que se procesan'),
                  body: tr(
                      'Con cuenta se procesan correo, nombre visible, fechas de registro y último acceso, preferencias, contadores de uso y, si sincronizas, tus diagramas. La foto de perfil se queda en tu dispositivo.'),
                ),
                _buildSection(
                  context: context,
                  title: tr('3. Servicios de terceros'),
                  body: tr(
                      'Firebase (Google) guarda las cuentas y los diagramas sincronizados. La pestaña «Ejecutar» envía el código C generado a OnlineGDB, un sitio ajeno que puede mostrar publicidad y usar cookies. FlowCode no recibe ingresos por ello.'),
                ),
                _buildSection(
                  context: context,
                  title: tr('4. Telemetría y reportes de fallos (opcionales)'),
                  body: tr(
                      'Están desactivados al instalar. Si los activas, Firebase Analytics registra eventos de uso y Crashlytics los fallos, sin tu correo ni tu nombre.'),
                ),
                _buildSection(
                  context: context,
                  title: tr('5. Modo invitado'),
                  body: tr(
                      'No requiere cuenta. Tus datos se quedan en el dispositivo y no se envía telemetría. La pestaña «Ejecutar» sí envía tu código a OnlineGDB.'),
                ),
                _buildSection(
                  context: context,
                  title: tr('6. Derechos y eliminación'),
                  body: tr(
                      'Elimina tu cuenta en Ajustes → Tu perfil → Eliminar cuenta, o escribe al correo de contacto.'),
                ),
                _buildSection(
                  context: context,
                  title: tr('7. Cambios al aviso'),
                  body: tr(
                      'Las nuevas versiones se publican en la app y en la página web de la política.'),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => launchUrl(privacyPolicyUri,
                        mode: LaunchMode.externalApplication),
                    icon: const Icon(Icons.open_in_new),
                    label: Text(tr('Ver la política completa')),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(tr('Entendido')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
