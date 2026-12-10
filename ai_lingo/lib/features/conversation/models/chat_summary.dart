import 'package:ai_lingo/features/ai/models/dialogue.dart';
import 'package:ai_lingo/features/ai/models/reply_feedback.dart';
import 'package:ai_lingo/features/learning/models/session_record.dart';

class ReplyExchange {
  final String userText;
  final ReplyFeedback feedback;

  const ReplyExchange({required this.userText, required this.feedback});

  bool get hasCorrection => feedback.correctedText != null;
}

class ChatSummary {
  final SessionRecord record;
  final List<ReplyExchange> exchanges;
  final List<NewExpression> expressions;

  const ChatSummary({
    required this.record,
    required this.exchanges,
    required this.expressions,
  });

  int get replies => exchanges.length;

  int get clearReplies => exchanges.where((e) => !e.hasCorrection).length;

  List<ReplyExchange> get corrections =>
      exchanges.where((e) => e.hasCorrection).toList();

  List<String> get praises {
    final seen = <String>{};
    for (final exchange in exchanges) {
      final praise = exchange.feedback.praise.trim();
      if (praise.isNotEmpty) seen.add(praise);
    }
    return seen.take(3).toList();
  }
}
