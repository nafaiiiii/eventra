
class Exhibition {
  final String id;
  final String title;
  final String description;
  final String location;
  final DateTime startDate;
  final DateTime endDate;
  final String? coverImagePath;
  final List<Map<String, dynamic>> booths;

  Exhibition({
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.startDate,
    required this.endDate,
    this.coverImagePath,
    this.booths = const [],
  });
}

