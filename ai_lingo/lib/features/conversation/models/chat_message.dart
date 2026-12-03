import 'package:ai_lingo/features/ai/models/reply_feedback.dart';

class ChatMessage {
  final bool isUser;
  final String text;
  ReplyFeedback? feedback;

  ChatMessage({required this.isUser, required this.text, this.feedback});
}
