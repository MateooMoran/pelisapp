import 'package:equatable/equatable.dart';

/// Modelo de dominio para los horarios de películas
class Showtime extends Equatable {
  final String id;
  final String movieId; // Relación con movies
  final String time; // Hora del showtime (ej: "14:00", "18:30")
  final DateTime date; // Fecha del showtime
  final String? room; // Sala (opcional)
  final DateTime created;
  final DateTime updated;

  const Showtime({
    required this.id,
    required this.movieId,
    required this.time,
    required this.date,
    this.room,
    required this.created,
    required this.updated,
  });

  /// Retorna el showtime formateado
  String get formattedShowtime =>
      '$time - ${date.day}/${date.month}/${date.year}';

  @override
  List<Object?> get props => [id, movieId, time, date, created, updated];
}
