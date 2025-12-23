import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/pocketbase_service.dart';
import '../../data/repositories/auth_repository.dart';
import '../../domain/models/user.dart';

/// Provider del servicio PocketBase
final pocketBaseServiceProvider = Provider<PocketBaseService>((ref) {
  return PocketBaseService();
});

/// Provider del repositorio de autenticación
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final pbService = ref.watch(pocketBaseServiceProvider);
  return AuthRepository(pbService);
});

/// Estado de autenticación
class AuthState {
  final User? user;
  final bool isLoading;
  final String? error;

  const AuthState({this.user, this.isLoading = false, this.error});

  AuthState copyWith({User? user, bool? isLoading, String? error}) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Notifier de autenticación
class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _authRepository;

  AuthNotifier(this._authRepository) : super(const AuthState()) {
    _checkAuth();
  }

  /// Verifica si hay un usuario autenticado
  void _checkAuth() {
    if (_authRepository.isAuthenticated()) {
      final user = _authRepository.getCurrentUser();
      state = state.copyWith(user: user);
    }
  }

  /// Registra un nuevo usuario
  Future<void> register({
    required String email,
    required String password,
    required String name,
    required String role,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _authRepository.register(
        email: email,
        password: password,
        name: name,
        role: role,
      );

      // Pequeño delay para asegurar que PocketBase procese el registro
      await Future.delayed(const Duration(milliseconds: 500));

      // Después de registrar, hacer login automáticamente
      await login(email: email, password: password);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  /// Inicia sesión
  Future<void> login({required String email, required String password}) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final user = await _authRepository.login(
        email: email,
        password: password,
      );

      state = state.copyWith(user: user, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  /// Cierra sesión
  void logout() {
    _authRepository.logout();
    state = const AuthState();
  }

  /// Actualiza el perfil
  Future<void> updateProfile({String? name, String? avatar}) async {
    if (state.user == null) return;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final updatedUser = await _authRepository.updateProfile(
        userId: state.user!.id,
        name: name,
        avatar: avatar,
      );

      state = state.copyWith(user: updatedUser, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }
}

/// Provider del notifier de autenticación
final authNotifierProvider = StateNotifierProvider<AuthNotifier, AuthState>((
  ref,
) {
  final authRepository = ref.watch(authRepositoryProvider);
  return AuthNotifier(authRepository);
});
