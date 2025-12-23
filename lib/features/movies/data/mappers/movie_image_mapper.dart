import 'package:pocketbase/pocketbase.dart';
import '../../domain/models/movie_image.dart';

/// Convierte RecordModel de PocketBase a modelo MovieImage
class MovieImageMapper {
  static MovieImage fromRecord(RecordModel record) {
    return MovieImage(
      id: record.id,
      movieId: record.getStringValue('movie'),
      image: record.getStringValue('image'),
      order: record.data['order'] != null ? record.getIntValue('order') : null,
      created: DateTime.parse(record.created),
      updated: DateTime.parse(record.updated),
    );
  }

  static Map<String, dynamic> toJson(MovieImage movieImage) {
    return {
      'movie': movieImage.movieId,
      'image': movieImage.image,
      'order': movieImage.order,
    };
  }
}
