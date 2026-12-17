import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/destinations.dart';
import '../state/app_state.dart';
import '../widgets/ui.dart';
import 'home_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({
    super.key,
    required this.onDetail,
    required this.onExplore,
  });
  final DetailAction onDetail;
  final VoidCallback onExplore;
  @override
  Widget build(BuildContext context) {
    final saved = context.watch<AppState>().favorites;
    final list = destinations.where((d) => saved.contains(d.id)).toList();
    return Content(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Brand(),
          const SizedBox(height: 24),
          Text(
            'Mis favoritos',
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 7),
          const Text('Tu colección de lugares que quieres conocer.'),
          const SizedBox(height: 24),
          if (list.isEmpty)
            EmptyState(
              icon: Icons.favorite_border,
              title: 'Todavía no hay favoritos',
              message:
                  'Toca el corazón de cualquier destino y guárdalo para tu próxima aventura.',
              action: 'Explorar destinos',
              onTap: onExplore,
            )
          else ...[
            SectionTitle(
              '${list.length} ${list.length == 1 ? 'destino guardado' : 'destinos guardados'}',
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder:
                  (context, c) => GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: c.maxWidth > 650 ? 3 : 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: .84,
                    ),
                    itemCount: list.length,
                    itemBuilder: (context, i) {
                      final d = list[i];
                      return DestinationCard(
                        destination: d,
                        heroTag: 'fav-${d.id}',
                        onTap: () => onDetail(d, 'fav-${d.id}'),
                      );
                    },
                  ),
            ),
          ],
        ],
      ),
    );
  }
}
