import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../../../../auth/presentation/providers/auth_provider.dart';
import '../../../../core/constants/api_constants.dart';
import '../../domain/models/movie.dart';
import '../providers/movies_provider.dart';

class MovieDetailScreen extends ConsumerWidget {
  final String movieId;

  const MovieDetailScreen({super.key, required this.movieId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final movieAsync = ref.watch(movieByIdProvider(movieId));
    final authState = ref.watch(authNotifierProvider);
    final user = authState.user;

    return Scaffold(
      body: movieAsync.when(
        data: (movie) =>
            _buildContent(context, ref, movie, user?.isAdmin ?? false),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    Movie movie,
    bool isAdmin,
  ) {
    return CustomScrollView(
      slivers: [
        // App Bar con imagen
        SliverAppBar(
          expandedHeight: 300,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            title: Text(
              movie.title,
              style: const TextStyle(
                shadows: [Shadow(color: Colors.black, blurRadius: 8)],
              ),
            ),
            background: Consumer(
              builder: (context, ref, child) {
                final posterAsync = ref.watch(posterByMovieProvider(movie.id));
                return posterAsync.when(
                  data: (poster) {
                    if (poster != null && poster.image.isNotEmpty) {
                      final posterUrl = ref
                          .read(moviesRepositoryProvider)
                          .getImageUrl(
                            ApiConstants.movieImagesCollection,
                            poster.id,
                            poster.image,
                          );
                      return Image.network(
                        posterUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: Colors.grey,
                          child: const Icon(Icons.movie, size: 80),
                        ),
                      );
                    }
                    return Container(
                      color: Colors.grey,
                      child: const Icon(Icons.movie, size: 80),
                    );
                  },
                  loading: () => Container(
                    color: Colors.grey,
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                  error: (_, __) => Container(
                    color: Colors.grey,
                    child: const Icon(Icons.movie, size: 80),
                  ),
                );
              },
            ),
          ),
          actions: [
            if (isAdmin)
              PopupMenuButton(
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_rounded),
                        SizedBox(width: 8),
                        Text('Editar'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'images',
                    child: Row(
                      children: [
                        Icon(Icons.photo_library_rounded),
                        SizedBox(width: 8),
                        Text('Gestionar Imágenes'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_rounded, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Eliminar', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
                onSelected: (value) {
                  if (value == 'edit') {
                    context.go('/movies/edit', extra: movie);
                  } else if (value == 'images') {
                    context.push('/movies/${movie.id}/images', extra: movie);
                  } else if (value == 'delete') {
                    _showDeleteDialog(context, ref, movie.id);
                  }
                },
              ),
          ],
        ),

        // Contenido
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // Información básica
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(
                    avatar: Icon(
                      Icons.shield_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                    label: Text(
                      movie.clasification,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    backgroundColor: _getClasificationColor(
                      movie.clasification,
                    ),
                    elevation: 2,
                  ),
                  Chip(
                    avatar: const Icon(Icons.category_rounded, size: 18),
                    label: Text(movie.genre),
                    elevation: 2,
                  ),
                  Chip(
                    avatar: const Icon(Icons.access_time_rounded, size: 18),
                    label: Text(movie.formattedDuration),
                    elevation: 2,
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Fecha de estreno
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_month_rounded,
                      size: 24,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Fecha de Estreno',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          DateFormat('dd/MM/yyyy').format(movie.releaseDate),
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Sinopsis
              Row(
                children: [
                  Icon(
                    Icons.article_rounded,
                    color: Theme.of(context).colorScheme.primary,
                    size: 28,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Sinopsis',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  movie.synopsis,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(height: 1.6),
                  textAlign: TextAlign.justify,
                ),
              ),
              const SizedBox(height: 24),

              // Horarios
              Row(
                children: [
                  Icon(
                    Icons.schedule_rounded,
                    color: Theme.of(context).colorScheme.primary,
                    size: 28,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Horarios Disponibles',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Consumer(
                builder: (context, ref, child) {
                  final showtimesAsync = ref.watch(
                    showtimesByMovieProvider(movie.id),
                  );
                  return showtimesAsync.when(
                    data: (showtimes) {
                      if (showtimes.isEmpty) {
                        return const Text('No hay horarios disponibles');
                      }
                      return Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: showtimes.map((showtime) {
                          final dateStr = DateFormat(
                            'dd/MM',
                          ).format(showtime.date);
                          final timeStr = showtime.time;
                          final roomStr = showtime.room != null
                              ? ' - Sala ${showtime.room}'
                              : '';
                          return ActionChip(
                            label: Text(
                              '$dateStr  $timeStr$roomStr',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            avatar: Icon(
                              Icons.event_seat_rounded,
                              size: 18,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            backgroundColor: Theme.of(
                              context,
                            ).colorScheme.primaryContainer,
                            elevation: 2,
                            onPressed: () {
                              // Futuro: navegar a selecci\u00f3n de asientos
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Reservar: $dateStr a las $timeStr',
                                  ),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            },
                          );
                        }).toList(),
                      );
                    },
                    loading: () => const CircularProgressIndicator(),
                    error: (_, __) => const Text('Error al cargar horarios'),
                  );
                },
              ),
              const SizedBox(height: 24),

              // Carrusel de imágenes adicionales
              Consumer(
                builder: (context, ref, child) {
                  final imagesAsync = ref.watch(
                    imagesByMovieProvider(movie.id),
                  );
                  return imagesAsync.when(
                    data: (images) {
                      if (images.isEmpty) return const SizedBox();

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.collections_rounded,
                                color: Theme.of(context).colorScheme.primary,
                                size: 28,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Galería',
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          CarouselSlider(
                            options: CarouselOptions(
                              height: 200,
                              enlargeCenterPage: true,
                              enableInfiniteScroll: false,
                            ),
                            items: images.map((movieImage) {
                              final imageUrl = ref
                                  .read(moviesRepositoryProvider)
                                  .getImageUrl(
                                    ApiConstants.movieImagesCollection,
                                    movieImage.id,
                                    movieImage.image,
                                  );
                              return Builder(
                                builder: (BuildContext context) {
                                  return Container(
                                    width: MediaQuery.of(context).size.width,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8),
                                      image: DecorationImage(
                                        image: NetworkImage(imageUrl),
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  );
                                },
                              );
                            }).toList(),
                          ),
                        ],
                      );
                    },
                    loading: () => const CircularProgressIndicator(),
                    error: (_, __) => const SizedBox(),
                  );
                },
              ),
            ]),
          ),
        ),
      ],
    );
  }

  Color _getClasificationColor(String clasification) {
    switch (clasification) {
      case 'A':
        return Colors.green;
      case 'B':
        return Colors.orange;
      case 'C':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _showDeleteDialog(BuildContext context, WidgetRef ref, String movieId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Película'),
        content: const Text(
          '¿Estás seguro de que deseas eliminar esta película? Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              try {
                await ref
                    .read(moviesNotifierProvider.notifier)
                    .deleteMovie(movieId);
                if (context.mounted) {
                  context.pop(); // Cerrar diálogo
                  context.go('/'); // Volver a la lista
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Película eliminada'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  context.pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}
