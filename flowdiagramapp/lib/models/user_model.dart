import 'package:cloud_firestore/cloud_firestore.dart';
import '../l10n/app_text.dart';

enum UserRole { user, admin, guest }

class UserModel {
  final String uid;
  final String email;
  final String _displayName;
  final UserRole role;
  final DateTime createdAt;
  final DateTime lastLogin;
  final Map<String, dynamic> metrics;
  final bool isGuest; // Nuevo campo para identificar usuarios invitados

  UserModel({
    required this.uid,
    required this.email,
    required String displayName,
    this.role = UserRole.user,
    required this.createdAt,
    required this.lastLogin,
    this.metrics = const {},
    this.isGuest = false, // Por defecto no es invitado
  }) : _displayName = displayName;

  /// Nombre visible. El del invitado sigue el idioma de la app.
  String get displayName => isGuest ? tr('Invitado') : _displayName;

  /// Identificador del invitado. Siempre es el mismo en este dispositivo, para
  /// que reencuentre sus diagramas y ajustes al volver a entrar.
  static const String guestUid = 'guest';

  // Constructor de fábrica para crear usuario invitado
  factory UserModel.guest() {
    final now = DateTime.now();
    return UserModel(
      uid: guestUid,
      email: 'invitado@local.app',
      displayName: tr('Invitado'),
      role: UserRole.guest,
      createdAt: now,
      lastLogin: now,
      metrics: {},
      isGuest: true,
    );
  }

  // Convertir a Map para Firestore
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'role': role.name,
      'createdAt': createdAt.toIso8601String(),
      'lastLogin': lastLogin.toIso8601String(),
      'metrics': metrics,
      'isGuest': isGuest,
    };
  }

  // Crear desde Map de Firestore
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      displayName: map['displayName'] ?? '',
      role: UserRole.values.firstWhere(
        (e) => e.name == map['role'],
        orElse: () => UserRole.user,
      ),
      createdAt: DateTime.parse(map['createdAt']),
      lastLogin: DateTime.parse(map['lastLogin']),
      metrics: Map<String, dynamic>.from(map['metrics'] ?? {}),
      isGuest: map['isGuest'] ?? false,
    );
  }

  // Crear desde DocumentSnapshot de Firestore
  factory UserModel.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;
    return UserModel.fromMap(data);
  }

  // Crear una copia con campos modificados
  UserModel copyWith({
    String? uid,
    String? email,
    String? displayName,
    UserRole? role,
    DateTime? createdAt,
    DateTime? lastLogin,
    Map<String, dynamic>? metrics,
    bool? isGuest,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      lastLogin: lastLogin ?? this.lastLogin,
      metrics: metrics ?? this.metrics,
      isGuest: isGuest ?? this.isGuest,
    );
  }

  bool get isAdmin => role == UserRole.admin;
  bool get isUser => role == UserRole.user;
}
