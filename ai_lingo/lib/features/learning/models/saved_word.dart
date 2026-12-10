class SavedWord {
  final String word;
  final String definition;
  final int savedAt;
  final String partOfSpeech;
  final String example;
  final String scenarioTitle;
  final int mastery;
  final int reviews;

  const SavedWord({
    required this.word,
    required this.definition,
    required this.savedAt,
    this.partOfSpeech = '',
    this.example = '',
    this.scenarioTitle = '',
    this.mastery = 0,
    this.reviews = 0,
  });

  static const int knownMastery = 3;

  String get key => word.trim().toLowerCase();

  bool get isKnown => mastery >= knownMastery;

  bool get isNew => reviews == 0 && !isKnown;

  int get statusIndex {
    if (isKnown) return 2;
    if (reviews > 0) return 1;
    return 0;
  }

  SavedWord copyWith({int? mastery, int? reviews}) {
    return SavedWord(
      word: word,
      definition: definition,
      savedAt: savedAt,
      partOfSpeech: partOfSpeech,
      example: example,
      scenarioTitle: scenarioTitle,
      mastery: mastery ?? this.mastery,
      reviews: reviews ?? this.reviews,
    );
  }

  Map<String, dynamic> toJSON() => {
    'word': word,
    'definition': definition,
    'savedAt': savedAt,
    'partOfSpeech': partOfSpeech,
    'example': example,
    'scenarioTitle': scenarioTitle,
    'mastery': mastery,
    'reviews': reviews,
  };

  factory SavedWord.fromJSON(Map<String, dynamic> json) {
    return SavedWord(
      word: (json['word'] ?? '').toString(),
      definition: (json['definition'] ?? '').toString(),
      savedAt: (json['savedAt'] as num?)?.toInt() ?? 0,
      partOfSpeech: (json['partOfSpeech'] ?? '').toString(),
      example: (json['example'] ?? '').toString(),
      scenarioTitle: (json['scenarioTitle'] ?? '').toString(),
      mastery: (json['mastery'] as num?)?.toInt() ?? 0,
      reviews: (json['reviews'] as num?)?.toInt() ?? 0,
    );
  }
}
