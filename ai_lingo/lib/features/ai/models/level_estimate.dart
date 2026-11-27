class AssessmentAnswer {
  final String question;
  final String answer;
  final bool isCorrect;

  const AssessmentAnswer({
    required this.question,
    required this.answer,
    required this.isCorrect,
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
