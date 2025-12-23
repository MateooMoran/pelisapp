import 'package:equatable/equatable.dart';

/// Modelo de dominio para las películas
class Movie extends Equatable {
  final String id;
  final String title;
  final String synopsis;
  final String genre;
  final int duration; // duración en minutos
  final String clasification; // A, B, C (sin doble 's' como en PocketBase)
  final DateTime releaseDate;
  final DateTime created;
  final DateTime updated;

  const Movie({
    required this.id,
    required this.title,
    required this.synopsis,
    required this.genre,
    required this.duration,
    required this.clasification,
    required this.releaseDate,
    required this.created,
    required this.updated,
  });

  /// Duración formateada (ej: "2h 30min")
  String get formattedDuration {
    final hours = duration ~/ 60;
    final minutes = duration % 60;
    if (hours > 0 && minutes > 0) {
      return '${hours}h ${minutes}min';
    } else if (hours > 0) {
      return '${hours}h';
    } else {
      return '${minutes}min';
    }
  }

  @override
  List<Object?> get props => [
    id,
    title,
    synopsis,
    genre,
    duration,
    clasification,
    releaseDate,
    created,
    updated,
  ];
}
