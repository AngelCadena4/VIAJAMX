import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../widgets/ui.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  Future<void> changeName(BuildContext context) async {
    final app = context.read<AppState>();
    final form = GlobalKey<FormState>();
    final controller = TextEditingController(text: app.account!.name);
    final name = await showDialog<String>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Editar nombre'),
            content: Form(
              key: form,
              child: TextFormField(
                controller: controller,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Nombre'),
                validator:
                    (v) =>
                        (v ?? '').trim().length < 2
                            ? 'Escribe un nombre válido.'
                            : null,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () {
                  if (form.currentState!.validate())
                    Navigator.pop(ctx, controller.text.trim());
                },
                child: const Text('Guardar'),
              ),
            ],
          ),
    );
    // Dialog route keeps the text field alive for its closing animation.
    Future.delayed(const Duration(milliseconds: 400), controller.dispose);
    if (name != null) {
      try {
        await app.updateName(name);
        if (context.mounted) feedback(context, 'Nombre actualizado.');
      } catch (_) {
        if (context.mounted)
          feedback(context, 'No se pudo actualizar el perfil.');
      }
    }
  }

  Future<void> photo(BuildContext context) async {
    final app = context.read<AppState>();
    final selection = await showModalBottomSheet<String>(
      context: context,
      builder:
          (ctx) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: const Icon(
                      Icons.photo_library_outlined,
                      color: teal,
                    ),
                    title: const Text('Seleccionar de la galería'),
                    onTap: () => Navigator.pop(ctx, 'gallery'),
                  ),
                  if (app.account?.photo != null)
                    ListTile(
                      leading: const Icon(
                        Icons.delete_outline,
                        color: Colors.red,
                      ),
                      title: const Text('Eliminar foto'),
                      onTap: () => Navigator.pop(ctx, 'remove'),
                    ),
                ],
              ),
            ),
          ),
    );
    try {
      if (selection == 'gallery') await app.choosePhoto();
      if (selection == 'remove') await app.removePhoto();
    } catch (_) {
      if (context.mounted)
        feedback(context, 'No se pudo actualizar la fotografía.');
    }
  }

  Future<void> logout(BuildContext context) async {
    final app = context.read<AppState>();
    final result = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Cerrar sesión'),
            content: const Text(
              'Tus favoritos y viajes se conservarán en este dispositivo.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Salir'),
              ),
            ],
          ),
    );
    if (result == true) {
      try {
        await app.logout();
      } catch (_) {
        if (context.mounted) feedback(context, 'No se pudo cerrar sesión.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final user = app.account!;
    final image =
        user.photo != null && File(user.photo!).existsSync()
            ? FileImage(File(user.photo!))
            : null;
    return Content(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Brand(),
          const SizedBox(height: 24),
          Text('Mi perfil', style: Theme.of(context).textTheme.headlineLarge),
          const SizedBox(height: 7),
          const Text('Tu espacio personal de viaje.'),
          const SizedBox(height: 21),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: darkTeal,
              borderRadius: BorderRadius.circular(26),
            ),
            child: Column(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    CircleAvatar(
                      radius: 45,
                      backgroundColor: const Color(0xFFBFE1D9),
                      backgroundImage: image,
                      child:
                          image == null
                              ? const Icon(
                                Icons.person_rounded,
                                color: darkTeal,
                                size: 45,
                              )
                              : null,
                    ),
                    Positioned(
                      right: -5,
                      bottom: -5,
                      child: Material(
                        shape: const CircleBorder(),
                        color: Colors.white,
                        child: IconButton(
                          tooltip: 'Cambiar fotografía',
                          onPressed: () => photo(context),
                          icon: const Icon(
                            Icons.camera_alt_outlined,
                            color: teal,
                            size: 21,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 17),
                Text(
                  user.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  user.email,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Color(0xFFD1EBE6)),
                ),
                const SizedBox(height: 17),
                const Text(
                  'Explorador de México',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFFF5DFBB),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _stat(
                  Icons.favorite_border,
                  '${app.favorites.length}',
                  'Favoritos',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _stat(
                  Icons.luggage_outlined,
                  '${app.trips.length}',
                  'Viajes',
                ),
              ),
            ],
          ),
          const SizedBox(height: 25),
          const SectionTitle('Mi cuenta'),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.edit_outlined, color: teal),
                  title: const Text('Editar nombre'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => changeName(context),
                ),
                const Divider(height: 1, indent: 55),
                ListTile(
                  leading: const Icon(Icons.photo_camera_outlined, color: teal),
                  title: const Text('Fotografía de perfil'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => photo(context),
                ),
                const Divider(height: 1, indent: 55),
                ListTile(
                  leading: const Icon(Icons.lock_outline, color: teal),
                  title: const Text('Datos locales'),
                  subtitle: const Text(
                    'Los datos se guardan en el dispositivo.',
                  ),
                  onTap:
                      () => showDialog<void>(
                        context: context,
                        builder:
                            (ctx) => AlertDialog(
                              title: const Text('Privacidad'),
                              content: const Text(
                                'VIAJAMX es un proyecto académico. Las cuentas, fotos, viajes y favoritos se almacenan de forma local. No hay servidor ni sincronización. La aplicación abre Google Maps externamente si lo solicitas.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: const Text('Entendido'),
                                ),
                              ],
                            ),
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 21),
          OutlinedButton.icon(
            onPressed: () => logout(context),
            icon: const Icon(Icons.logout),
            label: const Text('Cerrar sesión'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFB8484B),
              side: const BorderSide(color: Color(0xFFDBA8A6)),
              minimumSize: const Size(double.infinity, 52),
            ),
          ),
          const SizedBox(height: 18),
          const Center(
            child: Text(
              'VIAJAMX · Versión 1.0.0',
              style: TextStyle(fontSize: 12, color: muted),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stat(IconData icon, String value, String label) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      children: [
        CircleAvatar(
          backgroundColor: const Color(0xFFE2EFEB),
          child: Icon(icon, color: teal),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 22,
                  color: ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(label, style: const TextStyle(fontSize: 12, color: muted)),
            ],
          ),
        ),
      ],
    ),
  );
}
