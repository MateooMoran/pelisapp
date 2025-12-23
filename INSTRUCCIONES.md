# MultiCinesApp 🎬

Aplicación de gestión de cartelera de cine desarrollada con Flutter y PocketBase como backend.

## Características

### Autenticación
- ✅ Registro de usuarios con email y contraseña
- ✅ Dos roles: Administrador e Invitado
- ✅ Inicio y cierre de sesión
- ✅ Perfil de usuario con información básica

### Catálogo de Películas
- ✅ Listado de películas en cartelera
- ✅ Información detallada: título, sinopsis, género, duración, clasificación, fecha de estreno y horarios
- ✅ Actualización en tiempo real
- ✅ CRUD completo (solo administradores)

### Gestión de Imágenes
- ✅ Póster de cada película
- ✅ Galería de imágenes adicionales
- ✅ Almacenamiento en PocketBase Storage

## Arquitectura del Proyecto

El proyecto sigue una **arquitectura limpia (Clean Architecture)** con la siguiente estructura:

```
lib/
├── core/                      # Funcionalidades compartidas
│   ├── constants/            # Constantes de la aplicación
│   ├── services/             # Servicios (PocketBase)
│   ├── theme/                # Temas de la aplicación
│   ├── utils/                # Utilidades (Failures)
│   └── router/               # Configuración de rutas
│
├── auth/                     # Módulo de autenticación
│   ├── data/
│   │   ├── mappers/         # Conversión de datos
│   │   └── repositories/    # Repositorio de auth
│   ├── domain/
│   │   └── models/          # Modelo User
│   └── presentation/
│       ├── providers/       # Estado con Riverpod
│       └── screens/         # Pantallas (Login, Register, Profile)
│
└── features/
    └── movies/              # Módulo de películas
        ├── data/
        │   ├── mappers/     # Conversión de datos
        │   └── repositories/
        ├── domain/
        │   └── models/      # Modelo Movie
        └── presentation/
            ├── providers/   # Estado con Riverpod
            ├── screens/     # Pantallas (List, Detail, Form)
            └── widgets/     # Widgets reutilizables
```

## Configuración de PocketBase

### 1. Instalar PocketBase

Descarga PocketBase desde [https://pocketbase.io/](https://pocketbase.io/)

### 2. Configurar Colecciones

#### Colección: users
```javascript
{
  "name": "users",
  "type": "auth",
  "schema": [
    {
      "name": "name",
      "type": "text",
      "required": true
    },
    {
      "name": "role",
      "type": "select",
      "required": true,
      "options": {
        "values": ["administrador", "invitado"]
      }
    },
    {
      "name": "avatar",
      "type": "file",
      "options": {
        "maxSelect": 1,
        "maxSize": 5242880
      }
    }
  ]
}
```

#### Colección: movies
```javascript
{
  "name": "movies",
  "type": "base",
  "schema": [
    {
      "name": "title",
      "type": "text",
      "required": true
    },
    {
      "name": "synopsis",
      "type": "text",
      "required": true
    },
    {
      "name": "genre",
      "type": "text",
      "required": true
    },
    {
      "name": "duration",
      "type": "number",
      "required": true
    },
    {
      "name": "classification",
      "type": "select",
      "required": true,
      "options": {
        "values": ["A", "B", "C"]
      }
    },
    {
      "name": "release_date",
      "type": "date",
      "required": true
    },
    {
      "name": "schedules",
      "type": "json",
      "required": true
    },
    {
      "name": "poster",
      "type": "text",
      "required": false
    },
    {
      "name": "images",
      "type": "json",
      "required": false
    }
  ]
}
```

### 3. Configurar API Rules

Para ambas colecciones, configura las reglas de acceso:

**users:**
- List/View: `@request.auth.id != ""`
- Create: Público (para registro)
- Update: `@request.auth.id = id`
- Delete: `@request.auth.role = "administrador"`

**movies:**
- List/View: `@request.auth.id != ""`
- Create: `@request.auth.role = "administrador"`
- Update: `@request.auth.role = "administrador"`
- Delete: `@request.auth.role = "administrador"`

### 4. Iniciar PocketBase

```bash
./pocketbase serve
```

Por defecto, PocketBase se ejecutará en `http://127.0.0.1:8090`

### 5. Configurar la URL en la App

Edita el archivo `lib/core/constants/api_constants.dart`:

```dart
static const String baseUrl = 'http://127.0.0.1:8090'; // Cambia según tu configuración
```

## Instalación y Ejecución

### 1. Instalar dependencias

```bash
flutter pub get
```

### 2. Ejecutar la aplicación

```bash
flutter run
```

## Dependencias Principales

- **flutter_riverpod**: Gestión de estado
- **go_router**: Navegación y rutas
- **pocketbase**: Cliente de PocketBase
- **carousel_slider**: Carrusel de imágenes
- **cached_network_image**: Caché de imágenes
- **intl**: Formateo de fechas
- **equatable**: Comparación de objetos

## Flujo de la Aplicación

### Usuario Invitado
1. Registrarse o iniciar sesión
2. Ver cartelera de películas
3. Ver detalles de películas
4. Ver perfil personal

### Usuario Administrador
1. Todas las funcionalidades de invitado
2. Agregar nuevas películas
3. Editar películas existentes
4. Eliminar películas
5. Los cambios se reflejan en tiempo real para todos los usuarios

## Clasificaciones de Películas

- **A**: Apto para todo público
- **B**: Mayores de 12 años
- **C**: Mayores de 18 años

## Próximas Mejoras

- [ ] Sistema de reservas
- [ ] Integración de pagos
- [ ] Notificaciones push
- [ ] Reseñas y calificaciones
- [ ] Filtros y búsqueda avanzada
- [ ] Modo offline

## Licencia

MIT

## Autor

Tu nombre - MultiCinesApp
