import 'package:equatable/equatable.dart';

/// Modelo de dominio para el usuario
class User extends Equatable {
  final String id;
  final String email;
  final String name;
  final String role; // 'admin' o 'guest'
  final String? avatar;
  final DateTime created;
  final DateTime updated;

  const User({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.avatar,
    required this.created,
    required this.updated,
  });

  bool get isAdmin => role == 'admin';
  bool get isGuest => role == 'guest';

  @override
  List<Object?> get props => [id, email, name, role, avatar, created, updated];
}
