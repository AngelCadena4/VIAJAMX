import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../state/app_state.dart';

const ink = Color(0xFF123B3A);
const teal = Color(0xFF087E80);
const darkTeal = Color(0xFF075B5C);
const sand = Color(0xFFF5F1E7);
const paper = Color(0xFFFAF9F5);
const muted = Color(0xFF526B69);
const orange = Color(0xFFE59A60);

ThemeData appTheme() {
  final colors = ColorScheme.fromSeed(
    seedColor: teal,
    brightness: Brightness.light,
    primary: teal,
    surface: paper,
    onSurface: ink,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: colors,
    scaffoldBackgroundColor: paper,
    fontFamily: 'Roboto',
    appBarTheme: const AppBarTheme(
      backgroundColor: paper,
      foregroundColor: ink,
      elevation: 0,
      centerTitle: false,
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 34,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.5,
        color: ink,
        height: 1.05,
      ),
      headlineMedium: TextStyle(
        fontSize: 27,
        fontWeight: FontWeight.w800,
        letterSpacing: -.8,
        color: ink,
      ),
      titleLarge: TextStyle(
        fontSize: 21,
        fontWeight: FontWeight.w800,
        letterSpacing: -.5,
        color: ink,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: ink,
      ),
      bodyMedium: TextStyle(fontSize: 14, color: muted, height: 1.5),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      prefixIconColor: teal,
      hintStyle: const TextStyle(color: muted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFE0E8E2)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFE0E8E2)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: teal, width: 1.6),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: teal,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: teal,
        minimumSize: const Size(0, 52),
        side: const BorderSide(color: teal),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: Color(0xFFDDEDEA),
      height: 70,
    ),
  );
}

class Content extends StatelessWidget {
  const Content({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(20, 16, 20, 28),
    this.maxWidth = 950,
  });
  final Widget child;
  final EdgeInsets padding;
  final double maxWidth;
  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: SingleChildScrollView(padding: padding, child: child),
        ),
      );
}

class Brand extends StatelessWidget {
  const Brand({super.key, this.light = false, this.iconSize = 40});
  final bool light;
  final double iconSize;
  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              'assets/branding/icon.png',
              width: iconSize,
              height: iconSize,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            'VIAJAMX',
            style: TextStyle(
              color: light ? Colors.white : ink,
              fontSize: 23,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.1,
            ),
          ),
        ],
      );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(
    this.title, {
    super.key,
    this.subtitle,
    this.action,
    this.onTap,
  });
  final String title;
  final String? subtitle, action;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleLarge),
                if (subtitle != null)
                  Text(subtitle!,
                      style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
          if (action != null)
            TextButton(
              onPressed: onTap,
              child: Text(
                action!,
                style:
                    const TextStyle(fontWeight: FontWeight.w700, color: teal),
              ),
            ),
        ],
      );
}

class DestinationPhoto extends StatelessWidget {
  const DestinationPhoto(
    this.destination, {
    super.key,
    this.fit = BoxFit.cover,
  });
  final Destination destination;
  final BoxFit fit;
  @override
  Widget build(BuildContext context) => Image.asset(
        destination.asset,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => Container(
          color: darkTeal,
          child: const Center(
            child: Icon(
              Icons.landscape_outlined,
              color: Colors.white,
              size: 55,
            ),
          ),
        ),
      );
}

void feedback(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
}

Future<void> favorite(BuildContext context, String id) async {
  try {
    await context.read<AppState>().toggleFavorite(id);
  } catch (_) {
    if (context.mounted) feedback(context, 'No se pudo guardar el favorito.');
  }
}

class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.id, this.floating = true});
  final String id;
  final bool floating;
  @override
  Widget build(BuildContext context) {
    final selected = context.watch<AppState>().favorites.contains(id);
    return Material(
      color: floating ? Colors.white.withAlpha(240) : const Color(0xFFE7F0ED),
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: selected ? 'Quitar de favoritos' : 'Guardar en favoritos',
        onPressed: () => favorite(context, id),
        icon: Icon(
          selected ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          color: selected ? const Color(0xFFE15C63) : ink,
          size: 22,
        ),
      ),
    );
  }
}

class DestinationCard extends StatelessWidget {
  const DestinationCard({
    super.key,
    required this.destination,
    required this.onTap,
    this.heroTag,
  });
  final Destination destination;
  final VoidCallback onTap;
  final String? heroTag;
  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (heroTag != null)
                      Hero(tag: heroTag!, child: DestinationPhoto(destination))
                    else
                      DestinationPhoto(destination),
                    Positioned(
                      top: 9,
                      right: 9,
                      child: FavoriteButton(id: destination.id),
                    ),
                    Positioned(
                      left: 10,
                      bottom: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(240),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          destination.category,
                          style: const TextStyle(
                            color: ink,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 11, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      destination.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.place_outlined, size: 14, color: teal),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            destination.state,
                            style: const TextStyle(fontSize: 12, color: muted),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
    this.onTap,
  });
  final IconData icon;
  final String title, message;
  final String? action;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 42, horizontal: 14),
        child: Column(
          children: [
            Container(
              width: 85,
              height: 85,
              decoration: const BoxDecoration(
                color: Color(0xFFE2EFEB),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: teal, size: 37),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            if (action != null) ...[
              const SizedBox(height: 20),
              FilledButton(onPressed: onTap, child: Text(action!)),
            ],
          ],
        ),
      );
}

IconData categoryIcon(String category) => switch (category) {
      'Playas' => Icons.beach_access_rounded,
      'Ciudades' => Icons.location_city_rounded,
      'Pueblos mágicos' => Icons.auto_awesome_rounded,
      'Naturaleza' => Icons.forest_rounded,
      'Cultura' => Icons.account_balance_rounded,
      _ => Icons.explore_rounded,
    };
String dateText(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
String money(double value) {
  final raw = value.toStringAsFixed(2).split('.');
  final whole = raw.first.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (m) => ',',
  );
  return '\$$whole.${raw.last} MXN';
}
