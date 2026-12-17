# VIAJAMX · Explora México 🇲🇽

**México está por descubrir.** Una aplicación académica de turismo para Android desarrollada en Flutter/Dart. Descubre destinos, consulta sus detalles, organiza viajes y guarda lugares favoritos sin depender de un servidor.

## Ejecutar en Visual Studio Code

1. Descomprime el ZIP y abre la carpeta **VIAJAMX** (la que contiene `pubspec.yaml`) con Archivo → Abrir carpeta.
2. Abre un emulador Android o conecta el teléfono con depuración USB habilitada. Selecciona el dispositivo Android desde la barra inferior de VS Code.
3. En la terminal integrada ejecuta:

   ```bash
   flutter pub get
   flutter run
   ```

   También puedes pulsar **F5** usando la configuración VIAJAMX · Android incluida, o abrir `iniciar.bat` en Windows. La primera ejecución puede tardar debido a la descarga normal de dependencias de Flutter/Gradle. No se necesita crear un proyecto nuevo, clave de Maps ni cuenta externa.

Requisitos: Flutter 3.24+ / Dart 3.5+ (recomendado Flutter estable reciente), Android SDK, JDK 17 y extensiones Dart/Flutter. El proyecto incluye Android con Gradle 8.10.2, AGP 8.7.0 y Kotlin 1.8.22. En caso de requerir otra versión por tu SDK, revisa `flutter doctor -v` y las sugerencias de Gradle. Usa Android, no Chrome, porque SQLite es nativo.

## Las 8 pantallas

| Pantalla | Qué demuestra |
|---|---|
| Splash | Logotipo, pantalla nativa Android y arranque Flutter |
| Acceso/registro | Formularios, validaciones de correo y contraseña; modo demo rápido |
| Inicio | Dashboard, carrusel táctil, categorías y recomendaciones |
| Explorar | Búsqueda sin acentos, filtros y cuadrícula responsiva |
| Detalles | Fotografías ilustrativas, descripción, ubicación externa en Maps y doble toque para favoritos |
| Mis viajes | Selección de destino, fechas, presupuesto, viajeros, notas; crear, editar y eliminar |
| Favoritos | Guardado y recuperación persistente por cuenta |
| Perfil | Cambiar nombre y seleccionar fotografía de la galería; cerrar sesión |

## Modelo y tecnologías

- `provider`: administra estado de sesión, favoritos y viajes.
- `sqflite`, `path`: almacenamiento SQLite, tablas accounts, favorites y trips; operaciones CRUD y consultas parametrizadas.
- `shared_preferences`: recuerda el identificador de la sesión.
- `image_picker`, `path_provider`: selecciona una imagen y conserva una copia en el directorio privado de la app.
- `url_launcher`: abre coordenadas en Google Maps o en el navegador externo (sin clave API).
- `crypto`: digest SHA-256 con sal aleatoria para la contraseña local. **No es autenticación de producción** ni una contraseña almacenada en un servidor; para un producto real usar un servicio de autenticación robusto y un algoritmo derivador de claves apropiado.
- `flutter_localizations`: calendario y elementos Material en español.
- `flutter_launcher_icons` y `flutter_native_splash`: herramientas de regeneración de recursos gráficos (el icono y splash nativos ya vienen incluidos).
- Catálogo de seis destinos y sus imágenes fotorrealistas **generadas por IA**, almacenadas en assets. Las recomendaciones son orientativas.

La aplicación funciona sin internet, salvo al abrir un mapa externo. Todo lo demás se guarda localmente. Las cuentas son independientes por dispositivo; no existe sincronización con otros teléfonos.

## Estructura

```
lib/
  main.dart
  models/         Modelos Destination, Account y Trip
  data/           Catálogo local y búsqueda
  services/       Base de datos SQLite
  state/          Estado global Provider
  screens/        Pantallas y navegación
  widgets/        Tema y componentes reutilizables
assets/
  images/         Imágenes ilustrativas de seis destinos
  branding/       Icono 512, splash y banner 1024×500
android/          Plataforma Android y plantilla de firma
test/             Pruebas de modelos, búsqueda y validación
docs/             Ficha, guion de demostración y fuentes de imágenes
```

## Comprobaciones

```bash
flutter analyze
flutter test
```

En Android: inicia en modo demo; desliza el carrusel; filtra Cancún; abre el detalle y guarda un favorito; registra un viaje; edítalo; elimina con un gesto; cierra y vuelve a abrir la app; comprueba que permanecen los datos de la cuenta. Abre Perfil y selecciona una imagen de la galería. Prueba también el registro con correo inválido y una contraseña corta.

## Git y GitHub

El código está organizado para conservar historial. Se incluye el repositorio local con commits lógicos; no se ha creado un repositorio remoto en tu cuenta. Crea un repositorio vacío llamado `viajamx` en GitHub, abre la terminal en la carpeta y ejecuta (sustituye TU_USUARIO):

```bash
git log --oneline
git remote add origin https://github.com/TU_USUARIO/viajamx.git
git branch -M main
git push -u origin main
```

Continúa haciendo commits descriptivos cuando realices cambios. Nunca publiques contraseñas, `android/key.properties` ni el archivo JKS.

## Compilación firmada para distribución

Versión definida en `pubspec.yaml`: **1.0.0+1** (versionName = 1.0.0, versionCode = 1). ID Android: `mx.viajamx.viajamx`. Cambia ese ID si necesitas uno único para publicación real.

La configuración de firma de Android está incluida, pero debes crear tu propia clave privada. En la terminal, desde la raíz:

```bash
keytool -genkeypair -v -keystore android/app/viajamx-upload.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias viajamx
```

Responde a las preguntas de keytool y conserva las contraseñas y una copia segura del keystore. Duplica `android/key.properties.example` como `android/key.properties`, usando tus propias contraseñas. La ruta `viajamx-upload.jks` es relativa a `android/app`. Usa una contraseña segura y no publiques estos archivos.

```bash
flutter clean
flutter pub get
flutter build apk --release
flutter build appbundle --release
```

Salidas esperadas (si la compilación y la firma concluyen correctamente):

- `build/app/outputs/flutter-apk/app-release.apk`
- `build/app/outputs/bundle/release/app-release.aab`

Comprueba la firma del APK con `apksigner verify --verbose` (herramienta de Android build-tools) y la del AAB con `jarsigner -verify`. En ningún caso distribuyas artefactos sin firma válida. Consulta la documentación oficial de Flutter: https://docs.flutter.dev/deployment/android

## Publicación y evidencias

`assets/branding/icon.png` es el icono 512×512 y `assets/branding/banner.png` el banner 1024×500. En `docs/FICHA_PUBLICACION.md` encontrarás el contenido para la ficha, y en `docs/GUION_VIDEO.md` el guion de demostración. Debes obtener capturas reales y el video desde un dispositivo después de ejecutar el proyecto, así como generar el PDF final y los binarios firmados. No se incluyen capturas ni grabaciones simuladas.

## Privacidad y permisos

- El manifiesto principal no solicita permisos sensibles en tiempo de ejecución. La galería se abre mediante el selector del sistema; no se pide cámara, ubicación ni acceso general al almacenamiento.
- Las variantes debug/profile declaran INTERNET para la comunicación con herramientas de desarrollo de Flutter. En release no se requiere red para los datos locales; Google Maps se abre fuera de la aplicación.
- Revisa el manifiesto combinado de tu APK final, pues los plugins pueden añadir declaraciones.
