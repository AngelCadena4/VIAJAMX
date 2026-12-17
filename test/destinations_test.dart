import 'package:flutter_test/flutter_test.dart';
import 'package:viajamx/data/destinations.dart';
import 'package:viajamx/models/models.dart';

void main() {
  test('Busqueda sin acentos y por estado', () {
    expect(searchDestinations('cancun', 'Todos').single.id, 'cancun');
    expect(
      searchDestinations('quintana roo', 'Todos').map((d) => d.id),
      containsAll(['cancun', 'bacalar']),
    );
  });
  test('Filtro combinado por categoria', () {
    expect(searchDestinations('', 'Playas').single.name, 'Cancún');
    expect(searchDestinations('cancun', 'Ciudades'), isEmpty);
  });
  test('Viajes se serializan y restauran correctamente', () {
    final trip = Trip(
      id: 7,
      destinationId: 'oaxaca',
      start: DateTime(2027, 3, 1),
      end: DateTime(2027, 3, 5),
      budget: 5700.5,
      travelers: 2,
      notes: 'Mercados',
    );
    final data = trip.toMap(1)..['id'] = 7;
    final restored = Trip.fromMap(data);
    expect(restored.id, 7);
    expect(restored.destinationId, 'oaxaca');
    expect(restored.start, trip.start);
    expect(restored.end, trip.end);
    expect(restored.budget, 5700.5);
    expect(restored.travelers, 2);
    expect(restored.notes, 'Mercados');
  });
}
