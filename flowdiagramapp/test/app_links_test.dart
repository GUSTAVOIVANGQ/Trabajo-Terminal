import 'package:flowdiagramapp/app_links.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('el borrador de correo conserva espacios y saltos de línea', () {
    final uri =
        supportMailUri(subject: 'Soporte FlowCode', body: 'Hola & adiós\nFin');

    expect(uri.scheme, 'mailto');
    expect(uri.path, supportEmail);
    expect(uri.toString(), isNot(contains('+')));
    expect(uri.queryParameters['subject'], 'Soporte FlowCode');
    expect(uri.queryParameters['body'], 'Hola & adiós\nFin');
  });
}
