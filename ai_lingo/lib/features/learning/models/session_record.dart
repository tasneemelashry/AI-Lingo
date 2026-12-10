class SessionRecord {
  final String scenarioTitle;
  final String category;
  final String level;
  final int at;
  final int turns;
  final int newWords;
  final int knownWords;
  final int minutes;

  const SessionRecord({
    required this.scenarioTitle,
    required this.category,
    required this.level,
    required this.at,
    required this.turns,
    required this.newWords,
    required this.knownWords,
    required this.minutes,
  });

  DateTime get date => DateTime.fromMillisecondsSinceEpoch(at);

  Map<String, dynamic> toJSON() => {
    'scenarioTitle': scenarioTitle,
    'category': category,
    'level': level,
    'at': at,
    'turns': turns,
    'newWords': newWords,
    'knownWords': knownWords,
    'minutes': minutes,
  };

  factory SessionRecord.fromJSON(Map<String, dynamic> json) {
    int number(String key) => (json[key] as num?)?.toInt() ?? 0;
    return SessionRecord(
      scenarioTitle: (json['scenarioTitle'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      level: (json['level'] ?? '').toString(),
      at: number('at'),
      turns: number('turns'),
      newWords: number('newWords'),
      knownWords: number('knownWords'),
      minutes: number('minutes'),
    );
  }
}
