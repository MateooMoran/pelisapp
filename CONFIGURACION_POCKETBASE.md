# Configuración de PocketBase para MultiCinesApp

## Estructura de Colecciones

### 1. Colección: users (Auth Collection)

**Tipo:** Auth Collection

**Campos adicionales:**
```json
{
  "name": "name",
  "type": "text",
  "required": true,
  "options": {}
},
{
  "name": "role",
  "type": "select",
  "required": true,
  "options": {
    "maxSelect": 1,
    "values": ["admin", "guest"]
  }
},
{
  "name": "avatar",
  "type": "file",
  "required": false,
  "options": {
    "maxSelect": 1,
    "maxSize": 5242880,
    "mimeTypes": ["image/jpeg", "image/png", "image/jpg"]
  }
}
```

**API Rules:**
- **List/Search:** `@request.auth.id != ""`
- **View:** `@request.auth.id != ""`
- **Create:** Public (para permitir registro)
- **Update:** `@request.auth.id = id`
- **Delete:** `@request.auth.role = "admin"`

---

### 2. Colección: movies

**Tipo:** Base Collection

**Campos:**
```json
{
  "name": "title",
  "type": "text",
  "required": true,
  "options": {}
},
{
  "name": "synopsis",
  "type": "text",
  "required": true,
  "options": {}
},
{
  "name": "genre",
  "type": "text",
  "required": true,
  "options": {}
},
{
  "name": "duration",
  "type": "number",
  "required": true,
  "options": {
    "min": 1,
    "max": null
  }
},
{
  "name": "classification",
  "type": "select",
  "required": true,
  "options": {
    "maxSelect": 1,
    "values": ["A", "B", "C"]
  }
},
{
  "name": "release_date",
  "type": "date",
  "required": true,
  "options": {}
}
```

**API Rules:**
- **List/Search:** `@request.auth.id != ""`
- **View:** `@request.auth.id != ""`
- **Create:** `@request.auth.role = "admin"`
- **Update:** `@request.auth.role = "admin"`
- **Delete:** `@request.auth.role = "admin"`

---

### 3. Colección: showtimes

**Tipo:** Base Collection

**Campos:**
```json
{
  "name": "movie",
  "type": "relation",
  "required": true,
  "options": {
    "collectionId": "<ID_DE_COLLECTION_MOVIES>",
    "cascadeDelete": true,
    "minSelect": 1,
    "maxSelect": 1,
    "displayFields": ["title"]
  }
},
{
  "name": "time",
  "type": "text",
  "required": true,
  "options": {
    "pattern": "^([0-1]?[0-9]|2[0-3]):[0-5][0-9]$"
  }
},
{
  "name": "date",
  "type": "date",
  "required": true,
  "options": {}
}
```

**API Rules:**
- **List/Search:** `@request.auth.id != ""`
- **View:** `@request.auth.id != ""`
- **Create:** `@request.auth.role = "admin"`
- **Update:** `@request.auth.role = "admin"`
- **Delete:** `@request.auth.role = "admin"`

**Indexes (opcional, para mejor rendimiento):**
- Crear un índice en `movie` + `date` + `time` para búsquedas rápidas

---

### 4. Colección: movie_images

**Tipo:** Base Collection

**Campos:**
```json
{
  "name": "movie",
  "type": "relation",
  "required": true,
  "options": {
    "collectionId": "<ID_DE_COLLECTION_MOVIES>",
    "cascadeDelete": true,
    "minSelect": 1,
    "maxSelect": 1,
    "displayFields": ["title"]
  }
},
{
  "name": "image",
  "type": "file",
  "required": true,
  "options": {
    "maxSelect": 1,
    "maxSize": 5242880,
    "mimeTypes": ["image/jpeg", "image/png", "image/jpg", "image/webp"]
  }
},
{
  "name": "is_poster",
  "type": "bool",
  "required": false,
  "options": {}
},
{
  "name": "order",
  "type": "number",
  "required": false,
  "options": {
    "min": 0,
    "max": null
  }
}
```

**API Rules:**
- **List/Search:** `@request.auth.id != ""`
- **View:** `@request.auth.id != ""`
- **Create:** `@request.auth.role = "admin"`
- **Update:** `@request.auth.role = "admin"`
- **Delete:** `@request.auth.role = "admin"`

**Indexes (opcional):**
- Crear un índice en `movie` + `order` para ordenar imágenes
- Crear un índice en `movie` + `is_poster` para encontrar el póster rápidamente

---

## Pasos para Configurar

### 1. Descarga e Instala PocketBase

```bash
# Descarga desde https://pocketbase.io/docs/
# Extrae el archivo y ejecuta:
./pocketbase serve
```

PocketBase se ejecutará en `http://127.0.0.1:8090`

### 2. Accede al Panel de Administración

Abre tu navegador y ve a: `http://127.0.0.1:8090/_/`

Crea tu cuenta de administrador.

### 3. Crea las Colecciones

1. Ve a "Collections" en el menú lateral
2. Haz clic en "New collection"
3. Para **users**: Selecciona "Auth collection" y agrega los campos adicionales
4. Para las demás colecciones: Selecciona "Base collection" y agrega los campos según se especifica arriba

### 4. Configura las API Rules

Para cada colección, ve a la pestaña "API Rules" y configura las reglas según se especifica arriba.

### 5. Datos de Prueba

Puedes crear usuarios de prueba:

**Admin:**
- Email: admin@multicines.com
- Password: admin123456
- Name: Administrador
- Role: admin

**Guest:**
- Email: guest@multicines.com
- Password: guest123456
- Name: Invitado
- Role: guest

### 6. Configurar la App

En el archivo `lib/core/constants/api_constants.dart`, actualiza la URL si es necesario:

```dart
static const String baseUrl = 'http://127.0.0.1:8090';
```

**IMPORTANTE:** 
- Para Android Emulator usa: `http://10.0.2.2:8090`
- Para dispositivos físicos, usa la IP de tu computadora en la red local

---

## Funcionalidades Implementadas

### Autenticación ✅
- Registro con email, contraseña, nombre y rol
- Login con email y contraseña
- Perfil de usuario
- Logout
- Protección de rutas según autenticación

### Películas ✅
- CRUD completo (solo admins)
- Listado de películas
- Detalle de película
- Actualización en tiempo real

### Horarios (Showtimes) ✅
- Crear horarios por película
- Listado de horarios
- Actualizar y eliminar horarios
- Relación con películas

### Imágenes ✅
- Subir póster de película
- Subir galería de imágenes
- Carril de imágenes ordenado
- Almacenamiento en PocketBase Storage
- Caché de imágenes local

---

## Próximos Pasos

1. **Ejecutar el proyecto:**
```bash
flutter pub get
flutter run
```

2. **Crear usuario administrador** desde la app

3. **Agregar películas** con sus imágenes y horarios

4. **Probar funcionalidades** de tiempo real

---

## Troubleshooting

### Error de conexión
- Verifica que PocketBase esté corriendo
- Revisa la URL en `api_constants.dart`
- Si usas emulador, usa `http://10.0.2.2:8090`

### Errores de permisos
- Verifica las API Rules en cada colección
- Asegúrate de estar autenticado
- Verifica que el rol del usuario sea correcto

### Imágenes no se cargan
- Verifica que las imágenes se hayan subido correctamente
- Revisa los permisos de la colección movie_images
- Verifica la URL de la imagen en el storage de PocketBase

---

## Recursos

- [Documentación de PocketBase](https://pocketbase.io/docs/)
- [API Reference](https://pocketbase.io/docs/api-records/)
- [Realtime API](https://pocketbase.io/docs/api-realtime/)
