import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/models.dart';
import '../widgets/ui.dart';

class DestinationScreen extends StatelessWidget {
  const DestinationScreen({
    super.key,
    required this.destination,
    required this.onPlan,
    this.heroTag,
  });
  final Destination destination;
  final VoidCallback onPlan;
  final String? heroTag;
  Future<void> openMap(BuildContext context) async {
    final url = Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': '${destination.latitude},${destination.longitude}',
    });
    try {
      final launched = await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        feedback(context, 'No se encontró una aplicación para abrir el mapa.');
      }
    } catch (_) {
      if (context.mounted) feedback(context, 'No se pudo abrir el mapa.');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          top: false,
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 320,
                pinned: true,
                backgroundColor: darkTeal,
                foregroundColor: Colors.white,
                leading: Padding(
                  padding: const EdgeInsets.all(5),
                  child: Material(
                    color: Colors.black.withAlpha(82),
                    shape: const CircleBorder(),
                    child: IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back),
                      tooltip: 'Volver',
                    ),
                  ),
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: FavoriteButton(id: destination.id),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: GestureDetector(
                    onDoubleTap: () => favorite(context, destination.id),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (heroTag != null)
                          Hero(
                              tag: heroTag!,
                              child: DestinationPhoto(destination))
                        else
                          DestinationPhoto(destination),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color(0x55000000),
                                Colors.transparent,
                                Color(0xCE073B39),
                              ],
                              stops: [0, .48, 1],
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 23,
                          left: 22,
                          right: 20,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                destination.category.toUpperCase(),
                                style: const TextStyle(
                                  color: Color(0xFFE4F4E9),
                                  fontSize: 12,
                                  letterSpacing: 1.7,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                destination.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 34,
                                  fontWeight: FontWeight.w900,
                                  height: 1.05,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.place,
                                    color: Colors.white,
                                    size: 17,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    '${destination.state}, México',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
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
                ),
              ),
              SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 820),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(21, 23, 21, 30),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            destination.tagline,
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            destination.description,
                            style: const TextStyle(
                              color: muted,
                              fontSize: 15,
                              height: 1.65,
                            ),
                          ),
                          const SizedBox(height: 22),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE7F0EA),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Row(
                              children: [
                                const CircleAvatar(
                                  backgroundColor: Colors.white,
                                  child: Icon(
                                    Icons.calendar_month_outlined,
                                    color: teal,
                                  ),
                                ),
                                const SizedBox(width: 13),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Temporada sugerida',
                                        style: TextStyle(
                                          color: muted,
                                          fontSize: 12,
                                        ),
                                      ),
                                      Text(
                                        destination.season,
                                        style: const TextStyle(
                                          color: ink,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          const SectionTitle('Qué hacer'),
                          const SizedBox(height: 10),
                          ...destination.tips.asMap().entries.map(
                                (e) => Padding(
                                  padding: const EdgeInsets.only(bottom: 11),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 32,
                                        height: 32,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: sand,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          '${e.key + 1}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            color: teal,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 11),
                                      Expanded(
                                        child: Padding(
                                          padding:
                                              const EdgeInsets.only(top: 4),
                                          child: Text(
                                            e.value,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              color: ink,
                                              height: 1.5,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          const SizedBox(height: 21),
                          const SectionTitle('Ubicación'),
                          const SizedBox(height: 11),
                          OutlinedButton.icon(
                            onPressed: () => openMap(context),
                            icon: const Icon(Icons.map_outlined),
                            label: const Text('Abrir en Google Maps'),
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'Consejo: toca dos veces la imagen para guardar o quitar este destino de favoritos.',
                            style: TextStyle(color: muted, fontSize: 12),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Imagen ilustrativa del destino.',
                            style: TextStyle(color: muted, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: FilledButton.icon(
              onPressed: onPlan,
              icon: const Icon(Icons.luggage_outlined),
              label: const Text('Planear mi viaje'),
            ),
          ),
        ),
      );
}
