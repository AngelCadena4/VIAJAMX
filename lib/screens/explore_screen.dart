import 'package:flutter/material.dart';
import '../data/destinations.dart';
import '../widgets/ui.dart';
import 'home_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    this.initialCategory = 'Todos',
    required this.onDetail,
  });
  final String initialCategory;
  final DetailAction onDetail;
  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final search = TextEditingController();
  late String category;
  @override
  void initState() {
    super.initState();
    category = widget.initialCategory;
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final results = searchDestinations(search.text, category);
    return Content(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Brand(),
          const SizedBox(height: 24),
          Text(
            'Explora México',
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 7),
          const Text('Descubre un nuevo lugar para tu lista de viajes.'),
          const SizedBox(height: 18),
          TextField(
            controller: search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Destino, estado o categoría',
              prefixIcon: const Icon(Icons.search),
              suffixIcon:
                  search.text.isNotEmpty
                      ? IconButton(
                        onPressed: () => setState(() => search.clear()),
                        icon: const Icon(Icons.close),
                        tooltip: 'Borrar búsqueda',
                      )
                      : null,
            ),
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children:
                  categories
                      .map(
                        (c) => Padding(
                          padding: const EdgeInsets.only(right: 7),
                          child: ChoiceChip(
                            label: Text(c),
                            avatar: Icon(
                              categoryIcon(c),
                              size: 17,
                              color: category == c ? Colors.white : teal,
                            ),
                            selected: category == c,
                            selectedColor: teal,
                            labelStyle: TextStyle(
                              color: category == c ? Colors.white : ink,
                              fontWeight: FontWeight.w600,
                            ),
                            showCheckmark: false,
                            onSelected: (_) => setState(() => category = c),
                          ),
                        ),
                      )
                      .toList(),
            ),
          ),
          const SizedBox(height: 20),
          SectionTitle(
            '${results.length} ${results.length == 1 ? 'destino' : 'destinos'}',
            subtitle: category == 'Todos' ? 'Lugares para descubrir' : category,
          ),
          const SizedBox(height: 12),
          if (results.isEmpty)
            EmptyState(
              icon: Icons.search_off_rounded,
              title: 'No encontramos destinos',
              message: 'Intenta con otra palabra o categoría.',
              action: 'Limpiar filtros',
              onTap:
                  () => setState(() {
                    search.clear();
                    category = 'Todos';
                  }),
            )
          else
            LayoutBuilder(
              builder:
                  (context, c) => GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: c.maxWidth > 650 ? 3 : 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 13,
                      childAspectRatio: .83,
                    ),
                    itemCount: results.length,
                    itemBuilder: (context, i) {
                      final d = results[i];
                      return DestinationCard(
                        destination: d,
                        heroTag: 'explore-${d.id}',
                        onTap: () => widget.onDetail(d, 'explore-${d.id}'),
                      );
                    },
                  ),
            ),
        ],
      ),
    );
  }
}
