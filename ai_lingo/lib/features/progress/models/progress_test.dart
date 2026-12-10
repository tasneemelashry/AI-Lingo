import 'package:ai_lingo/features/ai/models/quiz_question.dart';
import 'package:ai_lingo/features/quiz/cubit/quiz_cubit.dart';

enum TestOutcome { promote, stay, review }

class TestRecord {
  final int at;
  final String level;
  final String newLevel;
  final int currentPercent;
  final int nextPercent;
  final String outcome;

  const TestRecord({
    required this.at,
    required this.level,
    required this.newLevel,
    required this.currentPercent,
    required this.nextPercent,
    required this.outcome,
  });

  DateTime get date => DateTime.fromMillisecondsSinceEpoch(at);

  Map<String, dynamic> toJSON() => {
    'at': at,
    'level': level,
    'newLevel': newLevel,
    'currentPercent': currentPercent,
    'nextPercent': nextPercent,
    'outcome': outcome,
  };

  factory TestRecord.fromJSON(Map<String, dynamic> json) {
    return TestRecord(
      at: (json['at'] as num?)?.toInt() ?? 0,
      level: (json['level'] ?? 'A2').toString(),
      newLevel: (json['newLevel'] ?? 'A2').toString(),
      currentPercent: (json['currentPercent'] as num?)?.toInt() ?? 0,
      nextPercent: (json['nextPercent'] as num?)?.toInt() ?? 0,
      outcome: (json['outcome'] ?? 'stay').toString(),
    );
  }
}

class ProgressTestResult {
  final String level;
  final String? nextLevel;
  final int currentPercent;
  final int nextPercent;
  final TestOutcome outcome;
  final int correct;
  final int total;
  final List<String> weakKinds;

  const ProgressTestResult({
    required this.level,
    required this.nextLevel,
    required this.currentPercent,
    required this.nextPercent,
    required this.outcome,
    required this.correct,
    required this.total,
    required this.weakKinds,
  });

  bool get hasNext => nextLevel != null;

  static int percent(Iterable<QuizAnswer> answers) {
    final list = answers.toList();
    if (list.isEmpty) return 0;
    return (list.where((a) => a.isCorrect).length * 100 / list.length).round();
  }

  static ProgressTestResult evaluate(
    String level,
    List<QuizAnswer> answers,
  ) {
    final index = QuestionRequest.levels.indexOf(level);
    final next = index >= 0 && index < QuestionRequest.levels.length - 1
        ? QuestionRequest.levels[index + 1]
        : null;
    final current = <QuizAnswer>[];
    final upper = <QuizAnswer>[];
    for (var i = 0; i < answers.length; i++) {
      final q = answers[i].question.level;
      final isUpper = next != null &&
          (q == next || (q != level && i >= (answers.length * 0.6).ceil()));
      (isUpper ? upper : current).add(answers[i]);
    }
    final currentPercent = percent(current);
    final nextPercent = percent(upper);
    final TestOutcome outcome;
    if (next == null) {
      outcome = currentPercent >= 50 ? TestOutcome.stay : TestOutcome.review;
    } else if (currentPercent >= 80 && (upper.isEmpty || nextPercent >= 50)) {
      outcome = TestOutcome.promote;
    } else if (currentPercent < 50) {
      outcome = TestOutcome.review;
    } else {
      outcome = TestOutcome.stay;
    }
    final byKind = <String, List<QuizAnswer>>{};
    for (final a in answers) {
      byKind.putIfAbsent(a.question.kind, () => []).add(a);
    }
    final weak = [
      for (final entry in byKind.entries)
        if (percent(entry.value) < 60) entry.key,
    ];
    return ProgressTestResult(
      level: level,
      nextLevel: next,
      currentPercent: currentPercent,
      nextPercent: nextPercent,
      outcome: outcome,
      correct: answers.where((a) => a.isCorrect).length,
      total: answers.length,
      weakKinds: weak,
    );
  }
}
