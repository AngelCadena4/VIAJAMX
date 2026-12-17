import '../models/models.dart';

const destinations = <Destination>[
  Destination(
    id: 'cancun',
    name: 'Cancún',
    state: 'Quintana Roo',
    category: 'Playas',
    image: 'cancun',
    tagline: 'El Caribe en su mejor versión',
    description:
        'Arena blanca, agua turquesa y días que parecen no terminar. Disfruta la costa del Caribe mexicano, sus lagunas y la gastronomía de la península.',
    season: 'Noviembre a abril',
    latitude: 21.1619,
    longitude: -86.8515,
    tips: [
      'Camina por Playa Delfines y disfruta la vista del mar.',
      'Reserva tiempo para visitar la zona hotelera y la laguna Nichupté.',
      'Lleva protección solar, agua y respeta las indicaciones de las playas.',
    ],
  ),
  Destination(
    id: 'chichen',
    name: 'Chichén Itzá',
    state: 'Yucatán',
    category: 'Cultura',
    image: 'chichen',
    tagline: 'Un viaje al corazón del mundo maya',
    description:
        'Explora uno de los grandes testimonios de la civilización maya. La arquitectura de El Castillo y las plazas antiguas invitan a descubrir siglos de historia.',
    season: 'Noviembre a marzo',
    latitude: 20.6843,
    longitude: -88.5678,
    tips: [
      'Llega temprano y usa zapatos cómodos.',
      'Considera contratar una visita guiada local.',
      'Combina la visita con un cenote autorizado en los alrededores.',
    ],
  ),
  Destination(
    id: 'sanmiguel',
    name: 'San Miguel de Allende',
    state: 'Guanajuato',
    category: 'Ciudades',
    image: 'sanmiguel',
    tagline: 'Calles llenas de arte y color',
    description:
        'Una ciudad de fachadas cálidas, plazas tranquilas y talleres de artistas. Recorre su centro histórico y conoce la cultura, los mercados y la cocina local.',
    season: 'Marzo a mayo',
    latitude: 20.9144,
    longitude: -100.7452,
    tips: [
      'Explora el Jardín Principal y la Parroquia.',
      'Visita galerías y talleres de artesanos.',
      'Dedica una tarde a probar la comida regional.',
    ],
  ),
  Destination(
    id: 'bacalar',
    name: 'Bacalar',
    state: 'Quintana Roo',
    category: 'Pueblos mágicos',
    image: 'bacalar',
    tagline: 'Siete tonos de azul, infinitos recuerdos',
    description:
        'A orillas de una laguna de tonos azules se encuentra este Pueblo Mágico. Es ideal para disfrutar un ritmo tranquilo, navegar con cuidado y conectar con la naturaleza.',
    season: 'Diciembre a abril',
    latitude: 18.6810,
    longitude: -88.3931,
    tips: [
      'Elige actividades acuáticas responsables.',
      'Visita el Fuerte de San Felipe.',
      'No toques los estromatolitos y sigue las normas de conservación.',
    ],
  ),
  Destination(
    id: 'palenque',
    name: 'Palenque',
    state: 'Chiapas',
    category: 'Naturaleza',
    image: 'palenque',
    tagline: 'Historia escondida en la selva',
    description:
        'La selva chiapaneca enmarca los templos y vestigios de esta antigua ciudad maya. La combinación de arqueología y naturaleza hace de Palenque una experiencia única.',
    season: 'Diciembre a marzo',
    latitude: 17.4848,
    longitude: -92.0460,
    tips: [
      'Recorre la zona arqueológica respetando los senderos.',
      'Lleva repelente, agua y calzado cómodo.',
      'Considera visitar cascadas de la región con un operador local.',
    ],
  ),
  Destination(
    id: 'oaxaca',
    name: 'Oaxaca de Juárez',
    state: 'Oaxaca',
    category: 'Ciudades',
    image: 'oaxaca',
    tagline: 'Sabores, tradiciones y calles de cantera',
    description:
        'Descubre mercados, artesanías, cocina local y arquitectura histórica. El centro de Oaxaca es una invitación a caminar sin prisa y conocer su riqueza cultural.',
    season: 'Octubre a abril',
    latitude: 17.0654,
    longitude: -96.7236,
    tips: [
      'Recorre Santo Domingo y el centro histórico.',
      'Conoce los mercados y prueba un platillo regional.',
      'Visita talleres artesanales y respeta las tradiciones locales.',
    ],
  ),
];
const categories = [
  'Todos',
  'Playas',
  'Ciudades',
  'Pueblos mágicos',
  'Naturaleza',
  'Cultura',
];
Destination destinationById(String id) => destinations.firstWhere(
      (d) => d.id == id,
      orElse: () => destinations.first,
    );
String normalized(String value) {
  const from = 'áéíóúüñ';
  const to = 'aeiouun';
  var text = value.toLowerCase().trim();
  for (var i = 0; i < from.length; i++) {
    text = text.replaceAll(from[i], to[i]);
  }
  return text;
}

List<Destination> searchDestinations(String query, String category) {
  final q = normalized(query);
  return destinations
      .where(
        (d) =>
            (category == 'Todos' || d.category == category) &&
            normalized(
              '${d.name} ${d.state} ${d.category} ${d.tagline}',
            ).contains(q),
      )
      .toList();
}
