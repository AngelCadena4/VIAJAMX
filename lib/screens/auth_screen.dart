import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/destinations.dart';
import '../state/app_state.dart';
import '../widgets/ui.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController(),
      email = TextEditingController(),
      password = TextEditingController(),
      confirm = TextEditingController();
  bool register = false, obscure = true, busy = false;
  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    confirm.dispose();
    super.dispose();
  }

  Future<void> submit({bool demo = false}) async {
    if (busy || (!demo && !(form.currentState?.validate() ?? false))) return;
    FocusScope.of(context).unfocus();
    setState(() => busy = true);
    final app = context.read<AppState>();
    try {
      if (demo) {
        await app.demo();
      } else if (register) {
        await app.register(name.text, email.text, password.text);
      } else {
        await app.login(email.text, password.text);
      }
    } on FormatException catch (e) {
      if (mounted) feedback(context, e.message);
    } catch (_) {
      if (mounted) {
        feedback(
          context,
          'No se pudo completar la operación. Inténtalo otra vez.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          top: false,
          child: LayoutBuilder(
            builder: (context, c) {
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: register ? 220 : 280,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              DestinationPhoto(destinations.first),
                              const DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Color(0x7700232B),
                                      Color(0xCC073D3D)
                                    ],
                                  ),
                                ),
                              ),
                              Positioned(
                                top: MediaQuery.paddingOf(context).top + 19,
                                left: 24,
                                child: const Brand(light: true),
                              ),
                              Positioned(
                                bottom: 29,
                                left: 25,
                                right: 22,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'EL SIGUIENTE DESTINO ERES TÚ',
                                      style: TextStyle(
                                        color: Color(0xFFD4F0E9),
                                        fontSize: 10,
                                        letterSpacing: 1.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      register
                                          ? 'Tu aventura\nempieza aquí.'
                                          : 'México, más cerca\nde ti.',
                                      style: const TextStyle(
                                        fontSize: 35,
                                        height: 1.04,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: -1.3,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(24, 25, 24, 26),
                          child: Form(
                            key: form,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  register
                                      ? 'Crea tu cuenta'
                                      : '¡Qué gusto verte!',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium,
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  register
                                      ? 'Guarda tus planes y destinos favoritos.'
                                      : 'Inicia sesión y planea tu próxima escapada.',
                                ),
                                const SizedBox(height: 22),
                                if (register) ...[
                                  TextFormField(
                                    controller: name,
                                    textCapitalization:
                                        TextCapitalization.words,
                                    decoration: const InputDecoration(
                                      labelText: 'Nombre completo',
                                      prefixIcon: Icon(Icons.person_outline),
                                    ),
                                    validator: (v) =>
                                        (v ?? '').trim().length < 2
                                            ? 'Escribe tu nombre.'
                                            : null,
                                  ),
                                  const SizedBox(height: 13),
                                ],
                                TextFormField(
                                  controller: email,
                                  keyboardType: TextInputType.emailAddress,
                                  autocorrect: false,
                                  decoration: const InputDecoration(
                                    labelText: 'Correo electrónico',
                                    prefixIcon: Icon(Icons.mail_outline),
                                  ),
                                  validator: (v) => RegExp(
                                    r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                                  ).hasMatch((v ?? '').trim())
                                      ? null
                                      : 'Escribe un correo válido.',
                                ),
                                const SizedBox(height: 13),
                                TextFormField(
                                  controller: password,
                                  obscureText: obscure,
                                  decoration: InputDecoration(
                                    labelText: 'Contraseña',
                                    prefixIcon: const Icon(Icons.lock_outline),
                                    suffixIcon: IconButton(
                                      tooltip: obscure
                                          ? 'Mostrar contraseña'
                                          : 'Ocultar contraseña',
                                      onPressed: () =>
                                          setState(() => obscure = !obscure),
                                      icon: Icon(
                                        obscure
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                      ),
                                    ),
                                  ),
                                  validator: (v) => (v ?? '').length < 6
                                      ? 'Usa al menos 6 caracteres.'
                                      : null,
                                ),
                                if (register) ...[
                                  const SizedBox(height: 13),
                                  TextFormField(
                                    controller: confirm,
                                    obscureText: obscure,
                                    decoration: const InputDecoration(
                                      labelText: 'Confirma tu contraseña',
                                      prefixIcon: Icon(Icons.lock_outline),
                                    ),
                                    validator: (v) => v != password.text
                                        ? 'Las contraseñas no coinciden.'
                                        : null,
                                  ),
                                ],
                                const SizedBox(height: 21),
                                FilledButton(
                                  onPressed: busy ? null : () => submit(),
                                  child: busy
                                      ? const SizedBox(
                                          width: 24,
                                          height: 24,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : Text(
                                          register
                                              ? 'Crear cuenta'
                                              : 'Iniciar sesión',
                                        ),
                                ),
                                const SizedBox(height: 10),
                                OutlinedButton.icon(
                                  onPressed:
                                      busy ? null : () => submit(demo: true),
                                  icon: const Icon(Icons.explore_outlined),
                                  label: const Text('Probar modo demo'),
                                ),
                                TextButton(
                                  onPressed: busy
                                      ? null
                                      : () => setState(() {
                                            register = !register;
                                            form.currentState?.reset();
                                            confirm.clear();
                                          }),
                                  child: Text(
                                    register
                                        ? '¿Ya tienes cuenta? Inicia sesión'
                                        : '¿No tienes cuenta? Regístrate',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const Text(
                                  'Tu cuenta y tus datos se guardan en este dispositivo.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 11, color: muted),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );
}
