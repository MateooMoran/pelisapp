import 'package:pocketbase/pocketbase.dart';
import '../../domain/models/movie.dart';

/// Convierte RecordModel de PocketBase a modelo Movie
class MovieMapper {
  static Movie fromRecord(RecordModel record) {
    // Parsear la fecha de release_date que viene en formato YYYY-MM-DD
    final releaseDateString = record.getStringValue('release_date');
    DateTime releaseDate;

    // Manejar diferentes formatos de fecha con try-catch
    try {
      if (releaseDateString.isEmpty) {
        // Si está vacío, usar fecha actual
        releaseDate = DateTime.now();
      } else if (releaseDateString.contains(' ')) {
        // Formato con espacio: 2025-12-23 00:00:00 o 2025-12-23 00:00:00.000Z
        // Reemplazar espacio por T y agregar Z si no lo tiene
        var isoFormat = releaseDateString.replaceFirst(' ', 'T');
        if (!isoFormat.endsWith('Z')) {
          isoFormat = '${isoFormat}Z';
        }
        releaseDate = DateTime.parse(isoFormat);
      } else if (releaseDateString.contains('T')) {
        // Formato ISO completo: 2024-12-23T00:00:00Z
        releaseDate = DateTime.parse(releaseDateString);
      } else if (releaseDateString.contains('-') &&
          releaseDateString.length == 10) {
        // Formato de solo fecha: 2024-12-23 (exactamente 10 caracteres)
        // Agregar hora para hacerlo válido
        releaseDate = DateTime.parse('${releaseDateString}T00:00:00.000Z');
      } else {
        // Formato desconocido, usar fecha actual como fallback
        releaseDate = DateTime.now();
      }
    } catch (e) {
      // Si cualquier parseo falla, usar fecha actual
      print('Error parseando fecha: $releaseDateString - $e');
      releaseDate = DateTime.now();
    }

    return Movie(
      id: record.id,
      title: record.getStringValue('title'),
      synopsis: record.getStringValue('synopsis'),
      genre: record.getStringValue('genre'),
      duration: record.getIntValue('duration'),
      clasification: record.getStringValue('clasification'),
      releaseDate: releaseDate,
      created: DateTime.parse(record.created),
      updated: DateTime.parse(record.updated),
    );
  }

  static Map<String, dynamic> toJson(Movie movie) {
    return {
      'title': movie.title,
      'synopsis': movie.synopsis,
      'genre': movie.genre,
      'duration': movie.duration,
      'clasification': movie.clasification,
      'release_date': movie.releaseDate.toIso8601String().split('T')[0],
    };
  }
}
