import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/models/movie.dart';
import '../providers/movies_provider.dart';

class MovieFormScreen extends ConsumerStatefulWidget {
  final Movie? movie; // null para crear, con datos para editar

  const MovieFormScreen({super.key, this.movie});

  @override
  ConsumerState<MovieFormScreen> createState() => _MovieFormScreenState();
}

class _MovieFormScreenState extends ConsumerState<MovieFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _synopsisController;
  late final TextEditingController _durationController;
  late String _selectedGenre;
  late String _selectedClasification;
  late DateTime _releaseDate;

  bool get isEditing => widget.movie != null;

  @override
  void initState() {
    super.initState();
    final movie = widget.movie;

    _titleController = TextEditingController(text: movie?.title ?? '');
    _synopsisController = TextEditingController(text: movie?.synopsis ?? '');
    _durationController = TextEditingController(
      text: movie?.duration.toString() ?? '',
    );
    _selectedGenre = movie?.genre ?? AppConstants.genres.first;
    _selectedClasification =
        movie?.clasification ?? AppConstants.classifications.first;
    _releaseDate = movie?.releaseDate ?? DateTime.now();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _synopsisController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final moviesNotifier = ref.read(moviesNotifierProvider.notifier);

      if (isEditing) {
        await moviesNotifier.updateMovie(
          id: widget.movie!.id,
          title: _titleController.text.trim(),
          synopsis: _synopsisController.text.trim(),
          genre: _selectedGenre,
          duration: int.parse(_durationController.text),
          clasification: _selectedClasification,
          releaseDate: _releaseDate,
        );
      } else {
        await moviesNotifier.createMovie(
          title: _titleController.text.trim(),
          synopsis: _synopsisController.text.trim(),
          genre: _selectedGenre,
          duration: int.parse(_durationController.text),
          clasification: _selectedClasification,
          releaseDate: _releaseDate,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEditing
                  ? 'Película actualizada'
                  : 'Película creada exitosamente',
            ),
            backgroundColor: Colors.green,
          ),
        );

        // Si es creación nueva, ir a agregar imágenes
        if (!isEditing) {
          // Recargar para obtener la película recién creada
          await moviesNotifier.loadMovies();
          final movies = ref.read(moviesNotifierProvider).movies;
          if (movies.isNotEmpty) {
            // Buscar la película recién creada (última creada)
            final newMovie = movies.first;
            if (context.mounted) {
              context.pop();
              // Preguntar si quiere agregar imágenes
              final addImages = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Película creada'),
                  content: const Text('¿Deseas agregar imágenes ahora?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Después'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Agregar Imágenes'),
                    ),
                  ],
                ),
              );

              if (addImages == true && context.mounted) {
                context.push('/movies/${newMovie.id}/images', extra: newMovie);
              }
            }
          }
        } else {
          context.pop();
        }
      }
    } catch (e) {
      if (mounted) {
        // Extraer el mensaje de error si es un ServerFailure
        String errorMessage = 'Error al guardar la película';
        if (e.toString().contains('ServerFailure')) {
          errorMessage = e.toString().replaceAll('ServerFailure: ', '');
        } else {
          errorMessage = e.toString();
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final moviesState = ref.watch(moviesNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: Text(isEditing ? 'Editar Película' : 'Nueva Película'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Título
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Título',
                prefixIcon: Icon(Icons.movie),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Por favor ingresa el título';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Sinopsis
            TextFormField(
              controller: _synopsisController,
              decoration: const InputDecoration(
                labelText: 'Sinopsis',
                prefixIcon: Icon(Icons.description),
                alignLabelWithHint: true,
              ),
              maxLines: 4,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Por favor ingresa la sinopsis';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Género
            DropdownButtonFormField<String>(
              value: _selectedGenre,
              decoration: const InputDecoration(
                labelText: 'Género',
                prefixIcon: Icon(Icons.category),
              ),
              items: AppConstants.genres
                  .map(
                    (genre) =>
                        DropdownMenuItem(value: genre, child: Text(genre)),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedGenre = value;
                  });
                }
              },
            ),
            const SizedBox(height: 16),

            // Duración
            TextFormField(
              controller: _durationController,
              decoration: const InputDecoration(
                labelText: 'Duración (minutos)',
                prefixIcon: Icon(Icons.timer),
                suffixText: 'min',
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Por favor ingresa la duración';
                }
                final duration = int.tryParse(value);
                if (duration == null || duration <= 0) {
                  return 'Por favor ingresa una duración válida';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Clasificación
            DropdownButtonFormField<String>(
              value: _selectedClasification,
              decoration: const InputDecoration(
                labelText: 'Clasificación',
                prefixIcon: Icon(Icons.stars),
              ),
              items: AppConstants.classifications
                  .map(
                    (clasification) => DropdownMenuItem(
                      value: clasification,
                      child: Text(clasification),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedClasification = value;
                  });
                }
              },
            ),
            const SizedBox(height: 16),

            // Fecha de estreno
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today),
              title: const Text('Fecha de Estreno'),
              subtitle: Text(
                '${_releaseDate.day}/${_releaseDate.month}/${_releaseDate.year}',
              ),
              trailing: IconButton(
                icon: const Icon(Icons.edit_calendar),
                onPressed: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _releaseDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                  );
                  if (date != null) {
                    setState(() {
                      _releaseDate = date;
                    });
                  }
                },
              ),
            ),
            const SizedBox(height: 32),

            // Botón de guardar
            FilledButton.icon(
              onPressed: moviesState.isLoading ? null : _handleSave,
              icon: moviesState.isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(isEditing ? 'Actualizar' : 'Crear Película'),
            ),
          ],
        ),
      ),
    );
  }
}
