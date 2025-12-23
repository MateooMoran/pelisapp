import 'package:pocketbase/pocketbase.dart';
import '../../domain/models/showtime.dart';

/// Convierte RecordModel de PocketBase a modelo Showtime
class ShowtimeMapper {
  static Showtime fromRecord(RecordModel record) {
    return Showtime(
      id: record.id,
      movieId: record.getStringValue('movie'),
      time: record.getStringValue('time'),
      date: DateTime.parse(record.getStringValue('date')),
      room: record.getStringValue('room').isEmpty
          ? null
          : record.getStringValue('room'),
      created: DateTime.parse(record.created),
      updated: DateTime.parse(record.updated),
    );
  }

  static Map<String, dynamic> toJson(Showtime showtime) {
    return {
      'movie': showtime.movieId,
      'time': showtime.time,
      'date': showtime.date.toIso8601String().split('T')[0], // Solo la fecha
      'room': showtime.room,
    };
  }
}
