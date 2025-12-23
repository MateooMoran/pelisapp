import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import '../../auth/presentation/screens/login_screen.dart';
import '../../auth/presentation/screens/profile_screen.dart';
import '../../auth/presentation/screens/register_screen.dart';
import '../../features/movies/presentation/screens/movie_detail_screen.dart';
import '../../features/movies/presentation/screens/movie_form_screen.dart';
import '../../features/movies/presentation/screens/movie_images_screen.dart';
import '../../features/movies/presentation/screens/movies_list_screen.dart';
import '../../features/movies/domain/models/movie.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Configuración de rutas de la aplicación
final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authNotifierProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final isAuthenticated = authState.user != null;
      final isAuthRoute =
          state.matchedLocation == '/login' ||
          state.matchedLocation == '/register';

      // Si no está autenticado y no está en una ruta de auth, redirigir a login
      if (!isAuthenticated && !isAuthRoute) {
        return '/login';
      }

      // Si está autenticado y está en una ruta de auth, redirigir a home
      if (isAuthenticated && isAuthRoute) {
        return '/';
      }

      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(path: '/', builder: (context, state) => const MoviesListScreen()),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/movies/detail/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return MovieDetailScreen(movieId: id);
        },
      ),
      GoRoute(
        path: '/movies/create',
        builder: (context, state) => const MovieFormScreen(),
      ),
      GoRoute(
        path: '/movies/edit',
        builder: (context, state) {
          final movie = state.extra as Movie;
          return MovieFormScreen(movie: movie);
        },
      ),
      GoRoute(
        path: '/movies/:id/images',
        builder: (context, state) {
          final movie = state.extra as Movie;
          return MovieImagesScreen(movie: movie);
        },
      ),
    ],
  );
});
