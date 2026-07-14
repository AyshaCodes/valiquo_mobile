class User {
  final int id;
  final String name;
  final String email;
  final String city;
  final int consultationsCount;
  final int questionsCount;
  final int themesCount;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.city,
    this.consultationsCount = 0,
    this.questionsCount = 0,
    this.themesCount = 0,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      city: json['city'] ?? '',
      consultationsCount: json['consultations_count'] ?? 0,
      questionsCount: json['questions_count'] ?? 0,
      themesCount: json['themes_count'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'city': city,
      'consultations_count': consultationsCount,
      'questions_count': questionsCount,
      'themes_count': themesCount,
    };
  }
}
