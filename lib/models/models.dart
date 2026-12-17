class Destination {
  const Destination({
    required this.id,
    required this.name,
    required this.state,
    required this.category,
    required this.image,
    required this.tagline,
    required this.description,
    required this.tips,
    required this.season,
    required this.latitude,
    required this.longitude,
  });
  final String id, name, state, category, image, tagline, description, season;
  final List<String> tips;
  final double latitude, longitude;
  String get asset => 'assets/images/$image.jpg';
}

class Account {
  const Account({
    required this.id,
    required this.name,
    required this.email,
    this.photo,
  });
  final int id;
  final String name, email;
  final String? photo;
  factory Account.fromMap(Map<String, Object?> m) => Account(
        id: m['id'] as int,
        name: m['name'] as String,
        email: m['email'] as String,
        photo: m['photo'] as String?,
      );
}

class Trip {
  const Trip({
    this.id,
    required this.destinationId,
    required this.start,
    required this.end,
    required this.budget,
    required this.travelers,
    required this.notes,
  });
  final int? id;
  final String destinationId, notes;
  final DateTime start, end;
  final double budget;
  final int travelers;
  Map<String, Object?> toMap(int userId) => {
        'user_id': userId,
        'destination_id': destinationId,
        'start_date': start.toIso8601String(),
        'end_date': end.toIso8601String(),
        'budget': budget,
        'travelers': travelers,
        'notes': notes,
      };
  factory Trip.fromMap(Map<String, Object?> m) => Trip(
        id: m['id'] as int,
        destinationId: m['destination_id'] as String,
        start: DateTime.parse(m['start_date'] as String),
        end: DateTime.parse(m['end_date'] as String),
        budget: (m['budget'] as num).toDouble(),
        travelers: m['travelers'] as int,
        notes: m['notes'] as String,
      );
}
