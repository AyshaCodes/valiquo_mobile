class Consultation {
  final int id;
  final String title;
  final String theme;
  final String date;

  Consultation({
    required this.id,
    required this.title,
    required this.theme,
    required this.date,
  });

  factory Consultation.fromJson(Map<String, dynamic> json) {
    return Consultation(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      theme: json['theme'] ?? '',
      date: json['date'] ?? '',
    );
  }
}
