class GrammarExample {
  final String sentence;
  final String note;

  const GrammarExample(this.sentence, this.note);

  Map<String, dynamic> toJSON() => {'sentence': sentence, 'note': note};

  static GrammarExample? fromJSON(Map<String, dynamic> json) {
    final sentence = (json['sentence'] ?? '').toString().trim();
    if (sentence.isEmpty) return null;
    return GrammarExample(sentence, (json['note'] ?? '').toString().trim());
  }
}

class GrammarMistake {
  final String wrong;
  final String right;
  final String why;

  const GrammarMistake(this.wrong, this.right, this.why);

  Map<String, dynamic> toJSON() => {'wrong': wrong, 'right': right, 'why': why};

  static GrammarMistake? fromJSON(Map<String, dynamic> json) {
    final wrong = (json['wrong'] ?? '').toString().trim();
    final right = (json['right'] ?? '').toString().trim();
    if (wrong.isEmpty || right.isEmpty) return null;
    return GrammarMistake(wrong, right, (json['why'] ?? '').toString().trim());
  }
}

class GrammarLesson {
  final String rule;
  final String form;
  final List<String> points;
  final List<GrammarExample> examples;
  final List<GrammarMistake> mistakes;

  const GrammarLesson({
    required this.rule,
    required this.form,
    required this.points,
    required this.examples,
    required this.mistakes,
  });

  Map<String, dynamic> toJSON() => {
    'rule': rule,
    'form': form,
    'points': points,
    'examples': examples.map((e) => e.toJSON()).toList(),
    'mistakes': mistakes.map((m) => m.toJSON()).toList(),
  };

  static GrammarLesson? fromJSON(Map<String, dynamic>? json) {
    if (json == null) return null;
    final rule = (json['rule'] ?? '').toString().trim();
    final examples = ((json['examples'] ?? []) as List)
        .whereType<Map<String, dynamic>>()
        .map(GrammarExample.fromJSON)
        .whereType<GrammarExample>()
        .toList();
    if (rule.isEmpty || examples.isEmpty) return null;
    return GrammarLesson(
      rule: rule,
      form: (json['form'] ?? '').toString().trim(),
      points: ((json['points'] ?? []) as List)
          .map((p) => p.toString().trim())
          .where((p) => p.isNotEmpty)
          .toList(),
      examples: examples,
      mistakes: ((json['mistakes'] ?? []) as List)
          .whereType<Map<String, dynamic>>()
          .map(GrammarMistake.fromJSON)
          .whereType<GrammarMistake>()
          .toList(),
    );
  }
}

class GrammarRequest {
  final String level;
  final String topic;
  final List<String> interests;

  const GrammarRequest({
    required this.level,
    required this.topic,
    this.interests = const [],
  });
}
