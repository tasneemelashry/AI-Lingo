enum HelpMode { guided, balanced, challenge }

class DialogueRequest {
  final String scenarioId;
  final String scenarioTitle;
  final String level;
  final HelpMode helpMode;
  final List<String> knownWords;
  final int maxNewWords;
  final int turns;

  const DialogueRequest({
    required this.scenarioId,
    required this.scenarioTitle,
    required this.level,
    required this.helpMode,
    required this.knownWords,
    this.maxNewWords = 3,
    this.turns = 6,
  });
}

class DialogueTurn {
  late String speaker;
  late String text;

  DialogueTurn.fromJSON(Map<String, dynamic> json) {
    speaker = json['speaker'] ?? 'ai';
    text = (json['text'] ?? '').toString().trim();
  }

  bool get isAi => speaker == 'ai';
}

class NewExpression {
  late String word;
  late String partOfSpeech;
  late String definition;
  late String example;

  /// True when the learner asked for this word by typing it in Arabic.
  bool fromUser = false;

  NewExpression.fromJSON(Map<String, dynamic> json) {
    word = (json['word'] ?? '').toString().trim();
    partOfSpeech = json['partOfSpeech'] ?? '';
    definition = (json['definition'] ?? '').toString().trim();
    example = json['example'] ?? '';
  }
}

class Dialogue {
  late List<DialogueTurn> turns;
  late List<NewExpression> newExpressions;
  late String suggestedReply;

  Dialogue.fromJSON(Map<String, dynamic> json, int maxNewWords) {
    turns = (json['turns'] as List)
        .map((turn) => DialogueTurn.fromJSON(turn))
        .toList();

    newExpressions = (json['newExpressions'] as List)
        .map((e) => NewExpression.fromJSON(e))
        .take(maxNewWords)
        .toList();

    suggestedReply = (json['suggestedReply'] ?? '').toString().trim();
  }

  List<DialogueTurn> get aiTurns => turns.where((turn) => turn.isAi).toList();

  String suggestionAfter(DialogueTurn aiTurn) {
    final next = turns.indexOf(aiTurn) + 1;
    if (next < turns.length && !turns[next].isAi) return turns[next].text;
    return suggestedReply;
  }
}
