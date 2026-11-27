class ReplyRequest {
  final String level;
  final String aiMessage;
  final String userReply;

  const ReplyRequest({
    required this.level,
    required this.aiMessage,
    required this.userReply,
  });
}

class ReplyFeedback {
  late String praise;
  late String? correctedText;
  late String? tip;

  ReplyFeedback.fromJSON(Map<String, dynamic> json) {
    praise = json['praise'] ?? '';
    correctedText = json['correctedText'];
    tip = json['tip'];

    if (correctedText != null && correctedText!.trim().isEmpty) {
      correctedText = null;
    }
    if (tip != null && tip!.trim().isEmpty) {
      tip = null;
    }
  }
}
