/// Direcciones que comparten Ajustes, Ayuda, Acerca de y el aviso de privacidad.
library;

const supportEmail = 'soporte.flowcode.app@gmail.com';

/// Página pública de la política (carpeta `docs/` del repositorio).
final privacyPolicyUri = Uri.parse(
    'https://gustavoivangq.github.io/Trabajo-Terminal/privacidad.html');

/// Borrador de correo a soporte.
///
/// Se arma la consulta a mano porque `queryParameters` convierte los espacios
/// en "+", y las apps de correo los muestran tal cual.
Uri supportMailUri({required String subject, String body = ''}) => Uri(
      scheme: 'mailto',
      path: supportEmail,
      query: [
        'subject=${Uri.encodeComponent(subject)}',
        if (body.isNotEmpty) 'body=${Uri.encodeComponent(body)}',
      ].join('&'),
    );
