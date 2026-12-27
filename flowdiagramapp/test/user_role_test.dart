import 'dart:io';

import 'package:flowdiagramapp/models/user_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Map<String, dynamic> stored(String role, {bool isGuest = false}) => {
        'uid': 'u1',
        'email': 'persona@example.com',
        'displayName': 'Persona',
        'role': role,
        'createdAt': '2026-01-01T00:00:00.000',
        'lastLogin': '2026-01-02T00:00:00.000',
        'metrics': {'diagramas_creados': 3},
        'isGuest': isGuest,
      };

  test('una cuenta guardada como admin entra como usuario normal', () {
    final user = UserModel.fromMap(stored('admin'));
    expect(user.role, UserRole.user);
    expect(user.isUser, isTrue);
    expect(user.metrics['diagramas_creados'], 3);
    expect(user.toMap()['role'], 'user');
  });

  test('usuarios e invitados conservan su rol', () {
    expect(UserModel.fromMap(stored('user')).role, UserRole.user);
    expect(
        UserModel.fromMap(stored('guest', isGuest: true)).role, UserRole.guest);
  });

  test('el código no tiene credenciales ni panel de administrador', () {
    final credentials =
        RegExp(r'Admin\d{3,}|admin@|_adminPassword|AdminMetricsScreen');
    expect([
      for (final file in Directory('lib').listSync(recursive: true))
        if (file is File &&
            file.path.endsWith('.dart') &&
            credentials.hasMatch(file.readAsStringSync()))
          file.path,
    ], isEmpty);
  });
}
