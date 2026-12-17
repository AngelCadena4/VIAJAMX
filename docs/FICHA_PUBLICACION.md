# VIAJAMX – Explora México

## Información general
- **Objetivo:** facilitar el descubrimiento de destinos de México y la planificación de viajes personales de forma sencilla.
- **Público objetivo:** estudiantes, familias, viajeros nacionales y personas interesadas en conocer México.
- **Descripción corta:** Descubre México, guarda tus destinos favoritos y organiza tu próxima aventura.
- **Descripción larga:** VIAJAMX es una aplicación turística que permite explorar seis destinos de México a través de imágenes ilustrativas y descripciones, encontrar lugares por categoría y consultar su ubicación en Google Maps. Guarda favoritos, planea viajes con fechas, presupuesto y acompañantes, edita tus planes y personaliza tu perfil. Tus datos se conservan de manera local en tu dispositivo sin necesidad de una cuenta externa. Las imágenes se incluyen como recursos locales generados por IA y las recomendaciones son orientativas.
- **Versión:** 1.0.0, version code 1.
- **Identificador:** mx.viajamx.viajamx.

## Recursos
- Icono 512×512 px: `assets/branding/icon.png`
- Banner promocional 1024×500 px: `assets/branding/banner.png`
- Capturas reales por obtener al ejecutar: Inicio, Explorar, Detalle, Mis viajes, Favoritos y Perfil. No utilices maquetas como evidencia de funcionamiento.

## Plugins
Provider (estado), sqflite (SQLite), path (rutas), path_provider (archivos privados), shared_preferences (sesión), image_picker (foto), url_launcher (apertura externa de mapa), crypto (digest local de contraseña), flutter_localizations (español). flutter_launcher_icons y flutter_native_splash (regeneración de recursos nativos).

## Permisos
- No se solicita cámara ni ubicación; se muestran coordenadas del catálogo.
- No se solicita acceso general a galería/almacenamiento: se utiliza el selector del sistema.
- INTERNET en debug/profile: conexión con herramientas Flutter para depurar. La app release no necesita conexión para sus funciones locales. Mapas abre un servicio externo que necesita conexión según el dispositivo.
- Verificar el manifiesto final después de compilar por posibles declaraciones añadidas por los plugins.
