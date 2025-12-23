# MultiCinesApp - Resumen del Proyecto

## ✅ Proyecto Completado

Se ha creado una aplicación completa de gestión de cartelera de cine con Flutter y PocketBase, siguiendo la arquitectura limpia (Clean Architecture).

## 📁 Estructura del Proyecto

```
lib/
├── core/
│   ├── constants/
│   │   ├── api_constants.dart      # URLs y nombres de colecciones
│   │   └── app_constants.dart      # Constantes generales
│   ├── services/
│   │   └── pocketbase_service.dart # Servicio singleton de PocketBase
│   ├── theme/
│   │   └── app_theme.dart          # Temas light/dark
│   ├── utils/
│   │   └── failure.dart            # Manejo de errores
│   └── router/
│       └── app_router.dart         # Configuración de rutas con GoRouter
│
├── auth/                           # Módulo de Autenticación
│   ├── data/
│   │   ├── mappers/
│   │   │   └── user_mapper.dart
│   │   └── repositories/
│   │       └── auth_repository.dart
│   ├── domain/
│   │   └── models/
│   │       └── user.dart
│   └── presentation/
│       ├── providers/
│       │   └── auth_provider.dart
│       └── screens/
│           ├── login_screen.dart
│           ├── register_screen.dart
│           └── profile_screen.dart
│
└── features/
    └── movies/                     # Módulo de Películas
        ├── data/
        │   ├── mappers/
        │   │   ├── movie_mapper.dart
        │   │   ├── showtime_mapper.dart
        │   │   └── movie_image_mapper.dart
        │   └── repositories/
        │       ├── movies_repository.dart
        │       ├── showtimes_repository.dart
        │       └── movie_images_repository.dart
        ├── domain/
        │   └── models/
        │       ├── movie.dart
        │       ├── showtime.dart
        │       └── movie_image.dart
        └── presentation/
            ├── providers/
            │   └── movies_provider.dart
            ├── screens/
            │   ├── movies_list_screen.dart
            │   ├── movie_detail_screen.dart
            │   └── movie_form_screen.dart
            └── widgets/
                └── movie_card.dart
```

## 🎯 Funcionalidades Implementadas

### Autenticación
- ✅ Registro de usuarios (email, contraseña, nombre, rol)
- ✅ Roles: `admin` y `guest`
- ✅ Inicio y cierre de sesión
- ✅ Perfil de usuario con información básica
- ✅ Protección de rutas según autenticación

### Gestión de Películas
- ✅ Listado de películas en cartelera
- ✅ Detalle de película con toda la información
- ✅ CRUD completo (solo administradores)
  - Crear película
  - Editar película
  - Eliminar película
- ✅ Información: título, sinopsis, género, duración, clasificación, fecha de estreno
- ✅ Actualización en tiempo real (todos ven cambios inmediatamente)

### Gestión de Horarios (Showtimes)
- ✅ Colección separada para horarios
- ✅ Relación con películas
- ✅ CRUD de horarios (solo administradores)
- ✅ Mostrar horarios disponibles por película

### Gestión de Imágenes
- ✅ Colección separada para imágenes
- ✅ Soporte para póster principal
- ✅ Galería de imágenes adicionales (carril de imágenes)
- ✅ Almacenamiento en PocketBase Storage
- ✅ Caché de imágenes con `cached_network_image`
- ✅ Subida de archivos (solo administradores)

## 🔧 Tecnologías Utilizadas

### Backend
- **PocketBase** - Backend as a Service
  - Base de datos SQLite
  - Autenticación
  - API REST
  - Realtime
  - Storage de archivos

### Frontend (Flutter)
- **flutter_riverpod** (^2.6.1) - State Management
- **go_router** (^14.6.2) - Navegación
- **pocketbase** (^0.18.2) - Cliente de PocketBase
- **equatable** (^2.0.7) - Comparación de objetos
- **intl** (^0.20.1) - Formateo de fechas
- **cached_network_image** (^3.4.1) - Caché de imágenes
- **image_picker** (^1.1.2) - Seleccionar imágenes
- **carousel_slider** (^5.0.0) - Carrusel de imágenes
- **http** (^1.2.2) - Cliente HTTP

## 📦 Colecciones de PocketBase

### 1. users (Auth Collection)
- email, password (automático)
- name (texto)
- role (select: admin, guest)
- avatar (archivo opcional)

### 2. movies (Base Collection)
- title (texto)
- synopsis (texto)
- genre (texto)
- duration (número en minutos)
- classification (select: A, B, C)
- release_date (fecha)

### 3. showtimes (Base Collection)
- movie (relación con movies)
- time (texto, formato HH:MM)
- date (fecha)

### 4. movie_images (Base Collection)
- movie (relación con movies)
- image (archivo)
- is_poster (boolean)
- order (número para ordenar)

## 🚀 Cómo Ejecutar

### 1. Instalar dependencias
```bash
flutter pub get
```

### 2. Configurar PocketBase
Ver archivo: `CONFIGURACION_POCKETBASE.md`

```bash
# Iniciar PocketBase
./pocketbase serve
```

### 3. Configurar URL
Editar `lib/core/constants/api_constants.dart`:
```dart
static const String baseUrl = 'http://127.0.0.1:8090';
```

### 4. Ejecutar la app
```bash
flutter run
```

## 👥 Flujo de Usuario

### Usuario Invitado (Guest)
1. Registrarse o iniciar sesión
2. Ver lista de películas en cartelera
3. Ver detalles de cada película
4. Ver horarios disponibles
5. Ver galería de imágenes
6. Ver perfil personal

### Usuario Administrador (Admin)
Todo lo de invitado +
1. Crear nuevas películas
2. Editar películas existentes
3. Eliminar películas
4. Agregar/editar horarios
5. Subir póster e imágenes
6. Los cambios se reflejan en tiempo real para todos

## 🎨 Características Destacadas

- **Arquitectura Limpia:** Separación en capas (domain, data, presentation)
- **State Management:** Riverpod con providers especializados
- **Navegación:** GoRouter con rutas nombradas y protección
- **Tiempo Real:** Los cambios se actualizan automáticamente
- **Caché de Imágenes:** Mejor rendimiento y experiencia offline
- **Temas:** Soporte para modo claro y oscuro
- **Validación:** Forms con validación en tiempo real
- **Error Handling:** Manejo robusto de errores
- **Responsive:** Diseño adaptable a diferentes tamaños

## 📝 Próximas Mejoras Sugeridas

- [ ] Sistema de reservas/compra de boletos
- [ ] Notificaciones push
- [ ] Reseñas y calificaciones
- [ ] Filtros y búsqueda avanzada
- [ ] Favoritos
- [ ] Compartir películas
- [ ] Modo offline completo
- [ ] Integración de pagos
- [ ] Panel de analytics para admin
- [ ] Múltiples salas/cines

## 📚 Documentación Adicional

- `INSTRUCCIONES.md` - Guía general del proyecto
- `CONFIGURACION_POCKETBASE.md` - Configuración detallada de las colecciones
- `README.md` - Información básica del proyecto

## 🐛 Solución de Problemas Comunes

### La app no conecta con PocketBase
- Verificar que PocketBase esté corriendo
- Revisar la URL en `api_constants.dart`
- Si usas emulador Android: `http://10.0.2.2:8090`
- Si usas dispositivo físico: usar IP local de tu PC

### Las imágenes no cargan
- Verificar permisos en la colección `movie_images`
- Asegurarse de que las imágenes se hayan subido correctamente
- Revisar la consola para errores de URL

### Error de autenticación
- Verificar roles en la colección `users` (admin, guest)
- Revisar las API Rules de cada colección
- Cerrar sesión y volver a iniciar

## 👨‍💻 Autor

Proyecto desarrollado como ejemplo de aplicación Flutter + PocketBase.

---

**¡Disfruta desarrollando con Flutter y PocketBase!** 🎬🍿
