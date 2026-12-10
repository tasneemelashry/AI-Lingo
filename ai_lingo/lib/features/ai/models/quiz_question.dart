import 'dart:math';

enum QuizMode { placement, review, grammar, progress }

class QuizWord {
  final String word;
  final String definition;

  const QuizWord(this.word, this.definition);
}

class QuestionRequest {
  final String topic;
  final List<String> topics;
  final String? nextLevel;
  final QuizMode mode;
  final String level;
  final int count;
  final List<QuizWord> words;
  final List<String> interests;

  const QuestionRequest({
    required this.mode,
    required this.level,
    this.count = 5,
    this.words = const [],
    this.interests = const [],
    this.topic = '',
    this.topics = const [],
    this.nextLevel,
  });

  static const List<String> levels = ['A1', 'A2', 'B1', 'B2', 'C1'];

  static const List<String> themes = [
    'food and drinks',
    'travel',
    'school',
    'work',
    'family',
    'weather',
    'shopping',
    'health',
    'hobbies',
    'technology',
    'the city',
    'friends',
    'sports',
    'music',
    'home',
  ];

  int get total => mode == QuizMode.review ? words.length : count;

  Map<String, Object> progressItem(int i) {
    final useWord = words.isNotEmpty && i % 3 == 0;
    if (useWord) {
      final word = words[(i ~/ 3) % words.length];
      return {
        'kind': 'meaning',
        'word': word.word,
        'definition': word.definition,
      };
    }
    if (topics.isNotEmpty) {
      return {
        'kind': i.isEven ? 'gap' : 'error',
        'topic': topics[i % topics.length],
      };
    }
    return {
      'kind': i.isEven ? 'gap' : 'error',
      'theme': themes[(i * 4) % themes.length],
    };
  }

  List<Map<String, Object>> buildPlan() {
    final random = Random();
    if (mode == QuizMode.placement) {
      final shuffled = [...themes]..shuffle(random);
      return [
        for (var i = 0; i < count; i++)
          {
            'number': i + 1,
            'level': levels[min(i * levels.length ~/ count, 4)],
            // Mix vocabulary/gap and grammar/error questions at each level.
            'kind': i.isEven ? 'gap' : 'error',
            'theme': shuffled[i % shuffled.length],
          },
      ];
    }
    if (mode == QuizMode.progress) {
      final upperStart = nextLevel == null ? count : (count * 0.6).ceil();
      return [
        for (var i = 0; i < count; i++)
          {
            'number': i + 1,
            'level': i < upperStart ? level : nextLevel!,
            ...progressItem(i),
          },
      ];
    }
    if (mode == QuizMode.grammar) {
      final shuffled = [...themes]..shuffle(random);
      return [
        for (var i = 0; i < count; i++)
          {
            'number': i + 1,
            'kind': i.isEven ? 'gap' : 'error',
            'theme': shuffled[i % shuffled.length],
          },
      ];
    }
    final size = words.length;
    final firstEnd = (size / 3).ceil();
    final secondEnd = (size * 2 / 3).ceil();
    return [
      for (var i = 0; i < size; i++)
        {
          'number': i + 1,
          'word': words[i].word,
          'definition': words[i].definition,
          'kind': i < firstEnd
              ? 'meaning'
              : i < secondEnd
              ? 'gap'
              : 'usage',
        },
    ];
  }
}

class QuizQuestion {
  final String kind;
  final String level;
  final String prompt;
  final List<String> options;
  final int answerIndex;
  final String explanation;
  final String word;

  QuizQuestion({
    required this.kind,
    required this.level,
    required this.prompt,
    required this.options,
    required this.answerIndex,
    required this.explanation,
    required this.word,
  });

  String get answer => options[answerIndex];

  static QuizQuestion? fromJSON(Map<String, dynamic> json) {
    final raw = ((json['options'] ?? []) as List)
        .map((option) => option.toString().trim())
        .where((option) => option.isNotEmpty)
        .toList();
    final index = (json['answerIndex'] as num?)?.toInt() ?? -1;
    final prompt = (json['prompt'] ?? '').toString().trim();
    if (prompt.isEmpty || raw.length < 2 || index < 0 || index >= raw.length) {
      return null;
    }
    final correct = raw[index];
    final options = [...raw]..shuffle(Random());
    return QuizQuestion(
      kind: (json['kind'] ?? 'gap').toString(),
      level: (json['level'] ?? '').toString(),
      prompt: prompt,
      options: options,
      answerIndex: options.indexOf(correct),
      explanation: (json['explanation'] ?? '').toString().trim(),
      word: (json['word'] ?? '').toString().trim(),
    );
  }
}
