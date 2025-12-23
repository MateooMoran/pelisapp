import 'package:pocketbase/pocketbase.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/services/pocketbase_service.dart';
import '../../../../core/utils/failure.dart';
import '../mappers/movie_mapper.dart';
import '../../domain/models/movie.dart';

/// Repositorio de películas que interactúa con PocketBase
class MoviesRepository {
  final PocketBaseService _pbService;

  MoviesRepository(this._pbService);

  /// Obtiene todas las películas
  Future<List<Movie>> getMovies() async {
    try {
      final records = await _pbService.client
          .collection(ApiConstants.moviesCollection)
          .getFullList(sort: '-created');

      return records.map((record) => MovieMapper.fromRecord(record)).toList();
    } on ClientException catch (e) {
      throw ServerFailure(
        e.response['message'] ?? 'Error al obtener películas',
      );
    } catch (e) {
      throw ServerFailure('Error inesperado: $e');
    }
  }

  /// Obtiene una película por ID
  Future<Movie> getMovieById(String id) async {
    try {
      final record = await _pbService.client
          .collection(ApiConstants.moviesCollection)
          .getOne(id);

      return MovieMapper.fromRecord(record);
    } on ClientException catch (e) {
      throw ServerFailure(e.response['message'] ?? 'Error al obtener película');
    } catch (e) {
      throw ServerFailure('Error inesperado: $e');
    }
  }

  /// Crea una nueva película (solo administradores)
  Future<Movie> createMovie({
    required String title,
    required String synopsis,
    required String genre,
    required int duration,
    required String clasification,
    required DateTime releaseDate,
  }) async {
    try {
      final body = {
        'title': title,
        'synopsis': synopsis,
        'genre': genre,
        'duration': duration,
        'clasification': clasification,
        'release_date': releaseDate.toIso8601String().split('T')[0],
      };

      final record = await _pbService.client
          .collection(ApiConstants.moviesCollection)
          .create(body: body);

      return MovieMapper.fromRecord(record);
    } on ClientException catch (e) {
      throw ServerFailure(e.response['message'] ?? 'Error al crear película');
    } catch (e) {
      throw ServerFailure('Error inesperado: $e');
    }
  }

  /// Actualiza una película (solo administradores)
  Future<Movie> updateMovie({
    required String id,
    String? title,
    String? synopsis,
    String? genre,
    int? duration,
    String? clasification,
    DateTime? releaseDate,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (title != null) body['title'] = title;
      if (synopsis != null) body['synopsis'] = synopsis;
      if (genre != null) body['genre'] = genre;
      if (duration != null) body['duration'] = duration;
      if (clasification != null) body['clasification'] = clasification;
      if (releaseDate != null) {
        body['release_date'] = releaseDate.toIso8601String().split('T')[0];
      }

      final record = await _pbService.client
          .collection(ApiConstants.moviesCollection)
          .update(id, body: body);

      return MovieMapper.fromRecord(record);
    } on ClientException catch (e) {
      throw ServerFailure(
        e.response['message'] ?? 'Error al actualizar película',
      );
    } catch (e) {
      throw ServerFailure('Error inesperado: $e');
    }
  }

  /// Elimina una película (solo administradores)
  Future<void> deleteMovie(String id) async {
    try {
      await _pbService.client
          .collection(ApiConstants.moviesCollection)
          .delete(id);
    } on ClientException catch (e) {
      throw ServerFailure(
        e.response['message'] ?? 'Error al eliminar película',
      );
    } catch (e) {
      throw ServerFailure('Error inesperado: $e');
    }
  }

  /// Suscribirse a cambios en tiempo real de películas
  Stream<List<Movie>> watchMovies() async* {
    // Obtener lista inicial
    yield await getMovies();

    // Escuchar cambios en tiempo real
    _pbService.client.collection(ApiConstants.moviesCollection).subscribe('*', (
      e,
    ) {
      // Cuando hay un cambio, obtener la lista actualizada
      // Este es un ejemplo básico, en producción necesitarías un StateNotifier
    });
  }

  /// Obtiene la URL de una imagen del storage de PocketBase
  String getImageUrl(String collectionId, String recordId, String filename) {
    // Construir la URL manualmente ya que RecordModel es read-only
    final baseUrl = _pbService.client.baseUrl;
    return '$baseUrl/api/files/$collectionId/$recordId/$filename';
  }
}
