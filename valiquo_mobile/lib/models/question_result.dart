class QuestionResult {
  final String question;
  final String answer;
  final List<String> sources;
  final List<String> keyPoints;

  QuestionResult({
    required this.question,
    required this.answer,
    required this.sources,
    required this.keyPoints,
  });

  factory QuestionResult.fromJson(Map<String, dynamic> json) {
    return QuestionResult(
      question: json['question'] ?? '',
      answer: json['answer'] ?? '',
      sources: List<String>.from(json['sources'] ?? []),
      keyPoints: List<String>.from(
        json['key_points'] ?? json['keyPoints'] ?? [],
      ),
    );
  }
}

class ChatMessage {
  final String content;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.content,
    required this.isUser,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}
