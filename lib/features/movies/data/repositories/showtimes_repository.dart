import 'package:pocketbase/pocketbase.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/services/pocketbase_service.dart';
import '../../../../core/utils/failure.dart';
import '../mappers/showtime_mapper.dart';
import '../../domain/models/showtime.dart';

/// Repositorio de horarios que interactúa con PocketBase
class ShowtimesRepository {
  final PocketBaseService _pbService;

  ShowtimesRepository(this._pbService);

  /// Obtiene todos los horarios de una película
  Future<List<Showtime>> getShowtimesByMovie(String movieId) async {
    try {
      final records = await _pbService.client
          .collection(ApiConstants.showtimesCollection)
          .getFullList(filter: 'movie = "$movieId"', sort: 'date,time');

      return records
          .map((record) => ShowtimeMapper.fromRecord(record))
          .toList();
    } on ClientException catch (e) {
      throw ServerFailure(e.response['message'] ?? 'Error al obtener horarios');
    } catch (e) {
      throw ServerFailure('Error inesperado: $e');
    }
  }

  /// Crea un nuevo horario (solo administradores)
  Future<Showtime> createShowtime({
    required String movieId,
    required String time,
    required DateTime date,
    String? room,
  }) async {
    try {
      final body = {
        'movie': movieId,
        'time': time,
        'date': date.toIso8601String().split('T')[0],
        'room': room,
      };

      final record = await _pbService.client
          .collection(ApiConstants.showtimesCollection)
          .create(body: body);

      return ShowtimeMapper.fromRecord(record);
    } on ClientException catch (e) {
      throw ServerFailure(e.response['message'] ?? 'Error al crear horario');
    } catch (e) {
      throw ServerFailure('Error inesperado: $e');
    }
  }

  /// Actualiza un horario (solo administradores)
  Future<Showtime> updateShowtime({
    required String id,
    String? time,
    DateTime? date,
    String? room,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (time != null) body['time'] = time;
      if (date != null) body['date'] = date.toIso8601String().split('T')[0];
      if (room != null) body['room'] = room;

      final record = await _pbService.client
          .collection(ApiConstants.showtimesCollection)
          .update(id, body: body);

      return ShowtimeMapper.fromRecord(record);
    } on ClientException catch (e) {
      throw ServerFailure(
        e.response['message'] ?? 'Error al actualizar horario',
      );
    } catch (e) {
      throw ServerFailure('Error inesperado: $e');
    }
  }

  /// Elimina un horario (solo administradores)
  Future<void> deleteShowtime(String id) async {
    try {
      await _pbService.client
          .collection(ApiConstants.showtimesCollection)
          .delete(id);
    } on ClientException catch (e) {
      throw ServerFailure(e.response['message'] ?? 'Error al eliminar horario');
    } catch (e) {
      throw ServerFailure('Error inesperado: $e');
    }
  }
}
