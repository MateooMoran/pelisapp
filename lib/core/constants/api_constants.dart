/// Constantes de configuración de la API de PocketBase
class ApiConstants {
  // URL base de PocketBase - CAMBIAR según tu configuración
  static const String baseUrl = 'http://127.0.0.1:8090';

  // Colecciones
  static const String usersCollection = 'users';
  static const String moviesCollection = 'movies';
  static const String showtimesCollection = 'showtimes';
  static const String movieImagesCollection = 'movie_images';

  // Roles
  static const String roleAdmin = 'admin';
  static const String roleGuest = 'guest';

  // Endpoints
  static String get apiUrl => '$baseUrl/api';
  static String get filesUrl => '$baseUrl/api/files';
}
