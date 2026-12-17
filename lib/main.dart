import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'state/app_state.dart';
import 'screens/auth_screen.dart';
import 'screens/shell.dart';
import 'widgets/ui.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState()..initialize(),
      child: const ViajaMXApp(),
    ),
  );
}

class ViajaMXApp extends StatelessWidget {
  const ViajaMXApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'VIAJAMX',
        theme: appTheme(),
        locale: const Locale('es', 'MX'),
        supportedLocales: const [
          Locale('es', 'MX'),
          Locale('es'),
          Locale('en')
        ],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const RootScreen(),
      );
}

class RootScreen extends StatelessWidget {
  const RootScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    if (!app.ready || app.startupError != null) {
      return SplashScreen(error: app.startupError, onRetry: app.retry);
    }
    if (app.account == null) return const AuthScreen();
    return const MainShell();
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key, this.error, this.onRetry});
  final String? error;
  final VoidCallback? onRetry;
  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: darkTeal,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset('assets/branding/icon.png',
                      width: 112, height: 112),
                  const SizedBox(height: 20),
                  const Text(
                    'VIAJAMX',
                    style: TextStyle(
                      fontSize: 37,
                      letterSpacing: 3,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'México está por descubrir',
                    style: TextStyle(color: Color(0xFFD1EBE6), fontSize: 16),
                  ),
                  const SizedBox(height: 38),
                  if (error == null)
                    const SizedBox(
                      width: 30,
                      height: 30,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                  else ...[
                    Text(
                      error!,
                      style: const TextStyle(color: Colors.white),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: onRetry,
                      child: const Text('Reintentar'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
}
