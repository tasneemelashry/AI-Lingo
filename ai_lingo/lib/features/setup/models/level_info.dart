class LevelInfo {
  final String code;
  final String name;
  final String description;

  const LevelInfo(this.code, this.name, this.description);

  static const List<LevelInfo> all = [
    LevelInfo('A1', 'Beginner', 'I know a few words and phrases'),
    LevelInfo('A2', 'Elementary', 'I can handle simple everyday situations'),
    LevelInfo('B1', 'Intermediate', 'I can discuss familiar topics'),
    LevelInfo(
      'B2',
      'Upper intermediate',
      'I can speak with growing confidence',
    ),
    LevelInfo('C1', 'Advanced', 'I can express ideas fluently'),
  ];

  static LevelInfo of(String code) {
    return all.firstWhere((level) => level.code == code, orElse: () => all[1]);
  }
}
