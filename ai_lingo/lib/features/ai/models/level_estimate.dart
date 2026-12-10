class AssessmentAnswer {
  final String question;
  final String answer;
  final bool isCorrect;

  /// CEFR level the question was written for.
  final String level;

  const AssessmentAnswer({
    required this.question,
    required this.answer,
    required this.isCorrect,
    this.level = '',
  });
}

class LevelEstimate {
  late String level;
  late String summary;

  LevelEstimate.fromJSON(Map<String, dynamic> json) {
    level = json['level'] ?? 'A1';
    summary = json['summary'] ?? '';
  }
}
