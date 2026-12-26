import 'package:flowdiagramapp/models/user_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  UserModel account(String uid) => UserModel(
        uid: uid,
        email: 'persona@example.com',
        displayName: 'Persona',
        createdAt: DateTime(2026),
        lastLogin: DateTime(2026),
      );

  test('cada entrada como invitado encuentra los mismos diagramas', () async {
    final first = UserModel.guest();
    await Future<void>.delayed(const Duration(milliseconds: 5));
    final second = UserModel.guest();
    expect(second.uid, first.uid);
  });

  test('las cuentas no comparten diagramas con el invitado ni entre sí', () {
    final owners = {
      UserModel.guest().uid,
      account('abc').uid,
      account('xyz').uid,
    };
    expect(owners, hasLength(3));
  });
}
