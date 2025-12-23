import 'package:equatable/equatable.dart';

/// Modelo de dominio para las imágenes de películas
class MovieImage extends Equatable {
  final String id;
  final String movieId; // Relación con movies
  final String image; // Nombre del archivo de imagen
  final int? order; // Orden para el carril de imágenes (opcional)
  final DateTime created;
  final DateTime updated;

  const MovieImage({
    required this.id,
    required this.movieId,
    required this.image,
    this.order,
    required this.created,
    required this.updated,
  });

  /// Retorna la URL completa de la imagen
  String getImageUrl(String baseUrl) {
    return '$baseUrl/api/files/movie_images/$id/$image';
  }

  @override
  List<Object?> get props => [id, movieId, image, order, created, updated];
}
