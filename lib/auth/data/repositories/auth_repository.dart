import 'package:pocketbase/pocketbase.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/services/pocketbase_service.dart';
import '../../../core/utils/failure.dart';
import '../mappers/user_mapper.dart';
import '../../domain/models/user.dart';

/// Repositorio de autenticación que interactúa con PocketBase
class AuthRepository {
  final PocketBaseService _pbService;

  AuthRepository(this._pbService);

  /// Registra un nuevo usuario
  Future<User> register({
    required String email,
    required String password,
    required String name,
    required String role,
  }) async {
    try {
      // Crear el usuario en PocketBase
      await _pbService.client
          .collection(ApiConstants.usersCollection)
          .create(
            body: {
              'email': email,
              'password': password,
              'passwordConfirm': password,
              'name': name,
              'role': role,
              'emailVisibility': true, // Hacer el email visible
            },
          );

      // Retornar un usuario temporal - el login real se hará después
      // en el auth_provider con authWithPassword
      return User(
        id: '',
        email: email,
        name: name,
        role: role,
        created: DateTime.now(),
        updated: DateTime.now(),
      );
    } on ClientException catch (e) {
      throw AuthFailure(e.response['message'] ?? 'Error al registrar usuario');
    } catch (e) {
      throw AuthFailure('Error inesperado al registrar: $e');
    }
  }

  /// Inicia sesión
  Future<User> login({required String email, required String password}) async {
    try {
      final authData = await _pbService.client
          .collection(ApiConstants.usersCollection)
          .authWithPassword(email, password);

      return UserMapper.fromRecord(authData.record);
    } on ClientException catch (e) {
      throw AuthFailure(e.response['message'] ?? 'Credenciales incorrectas');
    } catch (e) {
      throw AuthFailure('Error inesperado al iniciar sesión: $e');
    }
  }

  /// Cierra sesión
  void logout() {
    _pbService.logout();
  }

  /// Obtiene el usuario actual
  User? getCurrentUser() {
    final record = _pbService.currentUser;
    if (record == null) return null;
    return UserMapper.fromRecord(record);
  }

  /// Verifica si hay un usuario autenticado
  bool isAuthenticated() {
    return _pbService.isAuthenticated;
  }

  /// Actualiza el perfil del usuario
  Future<User> updateProfile({
    required String userId,
    String? name,
    String? avatar,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (name != null) body['name'] = name;
      if (avatar != null) body['avatar'] = avatar;

      final record = await _pbService.client
          .collection(ApiConstants.usersCollection)
          .update(userId, body: body);

      return UserMapper.fromRecord(record);
    } on ClientException catch (e) {
      throw AuthFailure(e.response['message'] ?? 'Error al actualizar perfil');
    } catch (e) {
      throw AuthFailure('Error inesperado al actualizar perfil: $e');
    }
  }
}
