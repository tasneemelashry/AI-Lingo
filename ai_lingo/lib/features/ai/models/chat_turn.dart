import 'package:ai_lingo/features/ai/models/dialogue.dart';
import 'package:ai_lingo/features/ai/models/reply_feedback.dart';

class ChatLine {
  final bool isUser;
  final String text;

  const ChatLine({required this.isUser, required this.text});
}

class ChatRequest {
  final String scenarioTitle;
  final String level;
  final HelpMode helpMode;
  final List<String> knownWords;
  final List<ChatLine> history;
  final int aiTurnNumber;
  final int totalAiTurns;
  final int maxNewWords;

  const ChatRequest({
    required this.scenarioTitle,
    required this.level,
    required this.helpMode,
    required this.knownWords,
    required this.history,
    required this.aiTurnNumber,
    required this.totalAiTurns,
    this.maxNewWords = 2,
  });

  bool get isFirst => history.isEmpty;

  bool get isClosing => aiTurnNumber > totalAiTurns;
}

class ChatTurn {
  late String message;
  late List<NewExpression> newExpressions;

  /// English words for Arabic words the learner typed. They are not limited
  /// by maxNewWords.
  late List<NewExpression> askedExpressions;
  late String suggestedReply;
  ReplyFeedback? feedback;

  ChatTurn.fromJSON(Map<String, dynamic> json, ChatRequest request) {
    message = (json['message'] ?? '').toString().trim();
    suggestedReply = (json['suggestedReply'] ?? '').toString().trim();

    newExpressions = ((json['newExpressions'] ?? []) as List)
        .map((e) => NewExpression.fromJSON(e))
        .where((e) => e.word.isNotEmpty)
        .take(request.maxNewWords)
        .toList();

    askedExpressions = request.isFirst
        ? []
        : ((json['askedExpressions'] ?? []) as List)
              .map((e) => NewExpression.fromJSON(e))
              .where((e) => e.word.isNotEmpty)
              .take(3)
              .map((e) => e..fromUser = true)
              .toList();

    if (!request.isFirst && json['praise'] != null) {
      feedback = ReplyFeedback.fromJSON(json);
    }
  }
}
