import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/pocketbase_service.dart';
import '../../data/repositories/movies_repository.dart';
import '../../data/repositories/showtimes_repository.dart';
import '../../data/repositories/movie_images_repository.dart';
import '../../domain/models/movie.dart';
import '../../domain/models/showtime.dart';
import '../../domain/models/movie_image.dart';

/// Provider del repositorio de películas
final moviesRepositoryProvider = Provider<MoviesRepository>((ref) {
  final pbService = PocketBaseService();
  return MoviesRepository(pbService);
});

/// Provider del repositorio de horarios
final showtimesRepositoryProvider = Provider<ShowtimesRepository>((ref) {
  final pbService = PocketBaseService();
  return ShowtimesRepository(pbService);
});

/// Provider del repositorio de imágenes
final movieImagesRepositoryProvider = Provider<MovieImagesRepository>((ref) {
  final pbService = PocketBaseService();
  return MovieImagesRepository(pbService);
});

/// Estado de películas
class MoviesState {
  final List<Movie> movies;
  final bool isLoading;
  final String? error;

  const MoviesState({
    this.movies = const [],
    this.isLoading = false,
    this.error,
  });

  MoviesState copyWith({List<Movie>? movies, bool? isLoading, String? error}) {
    return MoviesState(
      movies: movies ?? this.movies,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Notifier de películas
class MoviesNotifier extends StateNotifier<MoviesState> {
  final MoviesRepository _repository;

  MoviesNotifier(this._repository) : super(const MoviesState()) {
    loadMovies();
  }

  /// Carga todas las películas
  Future<void> loadMovies() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final movies = await _repository.getMovies();
      state = state.copyWith(movies: movies, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Crea una nueva película
  Future<void> createMovie({
    required String title,
    required String synopsis,
    required String genre,
    required int duration,
    required String clasification,
    required DateTime releaseDate,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _repository.createMovie(
        title: title,
        synopsis: synopsis,
        genre: genre,
        duration: duration,
        clasification: clasification,
        releaseDate: releaseDate,
      );

      // Recargar películas
      await loadMovies();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  /// Actualiza una película
  Future<void> updateMovie({
    required String id,
    String? title,
    String? synopsis,
    String? genre,
    int? duration,
    String? clasification,
    DateTime? releaseDate,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _repository.updateMovie(
        id: id,
        title: title,
        synopsis: synopsis,
        genre: genre,
        duration: duration,
        clasification: clasification,
        releaseDate: releaseDate,
      );

      // Recargar películas
      await loadMovies();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  /// Elimina una película
  Future<void> deleteMovie(String id) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _repository.deleteMovie(id);

      // Recargar películas
      await loadMovies();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }
}

/// Provider del notifier de películas
final moviesNotifierProvider =
    StateNotifierProvider<MoviesNotifier, MoviesState>((ref) {
      final repository = ref.watch(moviesRepositoryProvider);
      return MoviesNotifier(repository);
    });

/// Provider para obtener una película específica por ID
final movieByIdProvider = FutureProvider.family<Movie, String>((ref, id) async {
  final repository = ref.watch(moviesRepositoryProvider);
  return repository.getMovieById(id);
});

/// Provider para obtener horarios de una película
final showtimesByMovieProvider = FutureProvider.family<List<Showtime>, String>((
  ref,
  movieId,
) async {
  final repository = ref.watch(showtimesRepositoryProvider);
  return repository.getShowtimesByMovie(movieId);
});

/// Provider para obtener imágenes de una película
final imagesByMovieProvider = FutureProvider.family<List<MovieImage>, String>((
  ref,
  movieId,
) async {
  final repository = ref.watch(movieImagesRepositoryProvider);
  return repository.getImagesByMovie(movieId);
});

/// Provider para obtener el póster de una película
final posterByMovieProvider = FutureProvider.family<MovieImage?, String>((
  ref,
  movieId,
) async {
  final repository = ref.watch(movieImagesRepositoryProvider);
  return repository.getPosterByMovie(movieId);
});
