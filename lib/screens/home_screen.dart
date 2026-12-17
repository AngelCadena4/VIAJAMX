import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/destinations.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../widgets/ui.dart';

typedef DetailAction = void Function(Destination destination, [String? tag]);

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onExplore,
    required this.onDetail,
    required this.onPlan,
    required this.onProfile,
  });
  final void Function([String category]) onExplore;
  final DetailAction onDetail;
  final void Function([String? id]) onPlan;
  final VoidCallback onProfile;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int page = 0;
  final controller = PageController();
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final user = app.account!;
    return Content(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Brand(),
              const Spacer(),
              IconButton(
                tooltip: 'Mi perfil',
                onPressed: widget.onProfile,
                icon: CircleAvatar(
                  radius: 23,
                  backgroundColor: const Color(0xFFDDEDEA),
                  backgroundImage:
                      user.photo != null && File(user.photo!).existsSync()
                          ? FileImage(File(user.photo!))
                          : null,
                  child:
                      user.photo == null || !File(user.photo!).existsSync()
                          ? const Icon(
                            Icons.person_outline_rounded,
                            color: teal,
                          )
                          : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            'Hola, ${user.name.split(' ').first} 👋',
            style: const TextStyle(
              color: teal,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            '¿A dónde vamos\nesta vez?',
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 10),
          const Text('Encuentra rincones que te harán enamorarte de México.'),
          const SizedBox(height: 19),
          InkWell(
            borderRadius: BorderRadius.circular(17),
            onTap: () => widget.onExplore(),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(17),
                border: Border.all(color: const Color(0xFFE2E8E2)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.search_rounded, color: teal),
                  SizedBox(width: 11),
                  Expanded(child: Text('Busca un destino o estado...')),
                  Icon(Icons.tune_rounded, color: muted, size: 20),
                ],
              ),
            ),
          ),
          const SizedBox(height: 27),
          const SectionTitle('Destinos destacados'),
          const SizedBox(height: 12),
          SizedBox(
            height: 250,
            child: PageView.builder(
              controller: controller,
              itemCount: 3,
              onPageChanged: (v) => setState(() => page = v),
              itemBuilder: (context, i) {
                final d =
                    [destinations[3], destinations[0], destinations[2]][i];
                return Padding(
                  padding: const EdgeInsets.only(right: 2),
                  child: Material(
                    borderRadius: BorderRadius.circular(24),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => widget.onDetail(d, 'featured-${d.id}'),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Hero(
                            tag: 'featured-${d.id}',
                            child: DestinationPhoto(d),
                          ),
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Colors.transparent, Color(0xDC073A39)],
                                stops: [.3, 1],
                              ),
                            ),
                          ),
                          Positioned(
                            left: 14,
                            top: 14,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.auto_awesome,
                                    color: orange,
                                    size: 14,
                                  ),
                                  SizedBox(width: 5),
                                  Text(
                                    'Imperdible',
                                    style: TextStyle(
                                      color: ink,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            right: 12,
                            top: 12,
                            child: FavoriteButton(id: d.id),
                          ),
                          Positioned(
                            left: 19,
                            bottom: 19,
                            right: 17,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        d.state.toUpperCase(),
                                        style: const TextStyle(
                                          color: Color(0xFFDFF6F0),
                                          fontSize: 11,
                                          letterSpacing: 1.3,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        d.name,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 29,
                                          fontWeight: FontWeight.w900,
                                          height: 1.1,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        d.tagline,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const CircleAvatar(
                                  backgroundColor: Colors.white,
                                  radius: 20,
                                  child: Icon(
                                    Icons.arrow_forward_rounded,
                                    color: ink,
                                  ),
                                ),
                              ],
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
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              3,
              (i) => AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: page == i ? 23 : 7,
                height: 7,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: page == i ? teal : const Color(0xFFD4DDD9),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
          const SizedBox(height: 26),
          const SectionTitle(
            'Viaja a tu manera',
            subtitle: '¿Qué tipo de aventura buscas?',
          ),
          const SizedBox(height: 13),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children:
                  categories
                      .skip(1)
                      .map(
                        (cat) => Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: InkWell(
                            onTap: () => widget.onExplore(cat),
                            borderRadius: BorderRadius.circular(18),
                            child: Container(
                              width: 95,
                              padding: const EdgeInsets.symmetric(
                                vertical: 13,
                                horizontal: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: const Color(0xFFE5EAE4),
                                ),
                              ),
                              child: Column(
                                children: [
                                  CircleAvatar(
                                    radius: 23,
                                    backgroundColor:
                                        cat == 'Playas'
                                            ? const Color(0xFFFCEBD9)
                                            : const Color(0xFFE1EEEA),
                                    child: Icon(
                                      categoryIcon(cat),
                                      color:
                                          cat == 'Playas'
                                              ? const Color(0xFFB76C35)
                                              : teal,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    cat,
                                    maxLines: 2,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: ink,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
            ),
          ),
          const SizedBox(height: 25),
          SectionTitle(
            'Explora México',
            action: 'Ver todos',
            onTap: () => widget.onExplore(),
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder:
                (context, c) => GridView.builder(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: c.maxWidth > 650 ? 3 : 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: .89,
                  ),
                  itemCount: destinations.length,
                  itemBuilder: (context, i) {
                    final d = destinations[i];
                    return DestinationCard(
                      destination: d,
                      heroTag: 'home-${d.id}',
                      onTap: () => widget.onDetail(d, 'home-${d.id}'),
                    );
                  },
                ),
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: darkTeal,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Haz realidad tu viaje',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 19,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Organiza fechas, presupuesto y compañía.',
                        style: TextStyle(
                          color: Color(0xFFD9F2EC),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                IconButton.filled(
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: teal,
                  ),
                  onPressed: () => widget.onPlan(),
                  icon: const Icon(Icons.arrow_forward_rounded),
                  tooltip: 'Planear viaje',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
