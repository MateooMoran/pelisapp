import 'package:pocketbase/pocketbase.dart';
import '../constants/api_constants.dart';

/// Servicio singleton para manejar la conexión con PocketBase
class PocketBaseService {
  static final PocketBaseService _instance = PocketBaseService._internal();

  factory PocketBaseService() => _instance;

  PocketBaseService._internal();

  late final PocketBase _pb;

  PocketBase get client => _pb;

  /// Inicializa la conexión con PocketBase
  void initialize() {
    _pb = PocketBase(ApiConstants.baseUrl);
  }

  /// Verifica si hay un usuario autenticado
  bool get isAuthenticated => _pb.authStore.isValid;

  /// Obtiene el usuario actual
  RecordModel? get currentUser => _pb.authStore.record;

  /// Obtiene el token de autenticación
  String get token => _pb.authStore.token;

  /// Cierra sesión
  void logout() {
    _pb.authStore.clear();
  }
}
