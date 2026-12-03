import 'package:ai_lingo/features/ai/models/chat_turn.dart';
import 'package:ai_lingo/features/ai/models/dialogue.dart';
import 'package:ai_lingo/features/ai/models/level_estimate.dart';
import 'package:ai_lingo/features/ai/models/reply_feedback.dart';
import 'package:ai_lingo/features/ai/models/scenario.dart';

abstract class AiService {
  Future<List<Scenario>> generateScenarios(ScenarioRequest request);

  Future<Dialogue> generateDialogue(DialogueRequest request);

  Future<ChatTurn> continueChat(ChatRequest request);

  Future<LevelEstimate> estimateLevel(List<AssessmentAnswer> answers);

  Future<ReplyFeedback> reviewReply(ReplyRequest request);
}
