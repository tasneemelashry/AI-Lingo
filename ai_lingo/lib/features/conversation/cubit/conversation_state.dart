import 'package:ai_lingo/features/ai/models/dialogue.dart';
import 'package:ai_lingo/features/conversation/models/chat_message.dart';

abstract class ConversationState {}

class ConversationLoading extends ConversationState {}

class ConversationError extends ConversationState {
  final String message;
  ConversationError(this.message);
}

class ConversationActive extends ConversationState {
  final List<String> knownWords;
  final List<NewExpression> newExpressions;
  final List<ChatMessage> messages;
  final String suggestion;
  final NewExpression? wordCard;
  final bool isThinking;
  final bool isFinished;
  final int totalTurns;
  final String? error;
  final String? failedReply;

  ConversationActive({
    required this.knownWords,
    required this.newExpressions,
    required this.messages,
    required this.suggestion,
    required this.wordCard,
    required this.isThinking,
    required this.isFinished,
    required this.totalTurns,
    this.error,
    this.failedReply,
  });

  int get turn =>
      messages.length > totalTurns ? totalTurns : messages.length;

  List<String> get newWords => newExpressions.map((e) => e.word).toList();

  String get aiText => messages
      .where((message) => !message.isUser)
      .map((message) => message.text.toLowerCase())
      .join(' ');

  int get knownSeen =>
      knownWords.where((word) => aiText.contains(word.toLowerCase())).length;

  int get newSeen => newExpressions.length;
}
