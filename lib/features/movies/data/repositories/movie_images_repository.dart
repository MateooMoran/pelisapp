import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:pocketbase/pocketbase.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/services/pocketbase_service.dart';
import '../../../../core/utils/failure.dart';
import '../mappers/movie_image_mapper.dart';
import '../../domain/models/movie_image.dart';

/// Repositorio de imágenes de películas que interactúa con PocketBase
class MovieImagesRepository {
  final PocketBaseService _pbService;

  MovieImagesRepository(this._pbService);

  /// Obtiene todas las imágenes de una película
  Future<List<MovieImage>> getImagesByMovie(String movieId) async {
    try {
      final records = await _pbService.client
          .collection(ApiConstants.movieImagesCollection)
          .getFullList(filter: 'movie = "$movieId"', sort: 'order');

      return records
          .map((record) => MovieImageMapper.fromRecord(record))
          .toList();
    } on ClientException catch (e) {
      throw ServerFailure(e.response['message'] ?? 'Error al obtener imágenes');
    } catch (e) {
      throw ServerFailure('Error inesperado: $e');
    }
  }

  /// Obtiene el póster de una película (primera imagen por orden)
  Future<MovieImage?> getPosterByMovie(String movieId) async {
    try {
      final records = await _pbService.client
          .collection(ApiConstants.movieImagesCollection)
          .getFullList(filter: 'movie = "$movieId"', sort: 'order');

      if (records.isEmpty) return null;

      return MovieImageMapper.fromRecord(records.first);
    } on ClientException catch (e) {
      throw ServerFailure(e.response['message'] ?? 'Error al obtener póster');
    } catch (e) {
      throw ServerFailure('Error inesperado: $e');
    }
  }

  /// Sube una imagen (solo administradores)
  Future<MovieImage> uploadImage({
    required String movieId,
    required File imageFile,
    int order = 0,
  }) async {
    try {
      final body = {'movie': movieId, 'order': order};

      final record = await _pbService.client
          .collection(ApiConstants.movieImagesCollection)
          .create(
            body: body,
            files: [
              http.MultipartFile.fromBytes(
                'image',
                await imageFile.readAsBytes(),
                filename: imageFile.path.split('/').last,
              ),
            ],
          );

      return MovieImageMapper.fromRecord(record);
    } on ClientException catch (e) {
      throw ServerFailure(e.response['message'] ?? 'Error al subir imagen');
    } catch (e) {
      throw ServerFailure('Error inesperado: $e');
    }
  }

  /// Actualiza una imagen (solo administradores)
  Future<MovieImage> updateImage({
    required String id,
    int? order,
    File? newImageFile,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (order != null) body['order'] = order;

      List<http.MultipartFile>? files;
      if (newImageFile != null) {
        files = [
          http.MultipartFile.fromBytes(
            'image',
            await newImageFile.readAsBytes(),
            filename: newImageFile.path.split('/').last,
          ),
        ];
      } else {
        files = [];
      }

      final record = await _pbService.client
          .collection(ApiConstants.movieImagesCollection)
          .update(id, body: body, files: files);

      return MovieImageMapper.fromRecord(record);
    } on ClientException catch (e) {
      throw ServerFailure(
        e.response['message'] ?? 'Error al actualizar imagen',
      );
    } catch (e) {
      throw ServerFailure('Error inesperado: $e');
    }
  }

  /// Elimina una imagen (solo administradores)
  Future<void> deleteImage(String id) async {
    try {
      await _pbService.client
          .collection(ApiConstants.movieImagesCollection)
          .delete(id);
    } on ClientException catch (e) {
      throw ServerFailure(e.response['message'] ?? 'Error al eliminar imagen');
    } catch (e) {
      throw ServerFailure('Error inesperado: $e');
    }
  }

  /// Obtiene la URL de una imagen
  String getImageUrl(MovieImage image) {
    return image.getImageUrl(ApiConstants.baseUrl);
  }
}
