import 'package:ai_lingo/features/ai/models/chat_turn.dart';
import 'package:ai_lingo/features/ai/models/dialogue.dart';
import 'package:ai_lingo/features/ai/models/quiz_question.dart';
import 'package:ai_lingo/features/ai/models/scenario.dart';
import 'package:ai_lingo/features/learning/models/saved_word.dart';
import 'package:ai_lingo/features/learning/models/session_record.dart';
import 'package:ai_lingo/features/quiz/cubit/quiz_cubit.dart';

ChatRequest chatRequest({bool first = true, int maxNewWords = 2}) {
  return ChatRequest(
    scenarioTitle: 'Ordering at a cafe',
    level: 'A2',
    helpMode: HelpMode.guided,
    knownWords: const [],
    history: first ? const [] : const [ChatLine(isUser: false, text: 'Hi')],
    aiTurnNumber: 1,
    totalAiTurns: 3,
    maxNewWords: maxNewWords,
  );
}

Map<String, dynamic> expressionJson(String word) {
  return {
    'word': word,
    'partOfSpeech': 'noun',
    'definition': 'Meaning of $word.',
    'example': 'An example with $word.',
  };
}

ChatTurn aiTurn({
  bool first = true,
  String message = 'Hello! What can I get you?',
  List<String> newWords = const [],
  List<String> askedWords = const [],
  String suggestion = 'I would like a coffee.',
  bool withFeedback = false,
  String praise = 'Clear and friendly',
  String? correctedText,
}) {
  final json = <String, dynamic>{
    'message': message,
    'suggestedReply': suggestion,
    'newExpressions': [for (final word in newWords) expressionJson(word)],
    'askedExpressions': [for (final word in askedWords) expressionJson(word)],
  };
  if (withFeedback) {
    json['praise'] = praise;
    if (correctedText != null) json['correctedText'] = correctedText;
  }
  return ChatTurn.fromJSON(json, chatRequest(first: first));
}

Scenario scenario({
  String id = 'cafe-order',
  String title = 'Ordering at a cafe',
}) {
  return Scenario.fromJSON({
    'id': id,
    'title': title,
    'category': 'Daily life',
    'icon': 'chat',
    'description': 'Order a drink.',
    'steps': ['Greet', 'Order', 'Pay'],
    'estimatedMinutes': 8,
    'newWordsCount': 3,
  }, 'A2');
}

QuizQuestion question({
  String level = 'A2',
  String kind = 'gap',
  int answerIndex = 0,
}) {
  return QuizQuestion(
    kind: kind,
    level: level,
    prompt: 'She ___ to school every day.',
    options: const ['goes', 'go', 'going'],
    answerIndex: answerIndex,
    explanation: 'Third person singular.',
    word: '',
  );
}

QuizAnswer answer(String level, bool correct, {String kind = 'gap'}) {
  return QuizAnswer(question(level: level, kind: kind), correct ? 0 : 1);
}

SessionRecord session({
  required DateTime day,
  int minutes = 5,
  String title = 'Ordering at a cafe',
}) {
  return SessionRecord(
    scenarioTitle: title,
    category: 'Daily life',
    level: 'A2',
    at: DateTime(day.year, day.month, day.day, 12).millisecondsSinceEpoch,
    turns: 6,
    newWords: 2,
    knownWords: 1,
    minutes: minutes,
  );
}

SavedWord savedWord(
  String word, {
  int mastery = 0,
  int reviews = 0,
  int savedAt = 0,
}) {
  return SavedWord(
    word: word,
    definition: 'Meaning of $word.',
    savedAt: savedAt,
    mastery: mastery,
    reviews: reviews,
  );
}
