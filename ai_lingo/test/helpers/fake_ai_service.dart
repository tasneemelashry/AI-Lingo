import 'package:ai_lingo/features/ai/data/ai_service.dart';
import 'package:ai_lingo/features/ai/models/chat_turn.dart';
import 'package:ai_lingo/features/ai/models/dialogue.dart';
import 'package:ai_lingo/features/ai/models/level_estimate.dart';
import 'package:ai_lingo/features/ai/models/quiz_question.dart';
import 'package:ai_lingo/features/ai/models/reply_feedback.dart';
import 'package:ai_lingo/features/ai/models/scenario.dart';
import 'package:ai_lingo/features/grammar/models/grammar_lesson.dart';

class FakeAiService implements AiService {
  Future<List<Scenario>> Function(ScenarioRequest request)? onScenarios;
  Future<ChatTurn> Function(ChatRequest request)? onChat;
  Future<List<QuizQuestion>> Function(QuestionRequest request)? onQuestions;

  final List<ScenarioRequest> scenarioRequests = [];
  final List<ChatRequest> chatRequests = [];
  final List<QuestionRequest> questionRequests = [];

  @override
  Future<List<Scenario>> generateScenarios(ScenarioRequest request) {
    scenarioRequests.add(request);
    return onScenarios!(request);
  }

  @override
  Future<ChatTurn> continueChat(ChatRequest request) {
    chatRequests.add(request);
    return onChat!(request);
  }

  @override
  Future<List<QuizQuestion>> generateQuestions(QuestionRequest request) {
    questionRequests.add(request);
    return onQuestions!(request);
  }

  @override
  Future<Dialogue> generateDialogue(DialogueRequest request) {
    throw UnimplementedError();
  }

  @override
  Future<LevelEstimate> estimateLevel(List<AssessmentAnswer> answers) {
    throw UnimplementedError();
  }

  @override
  Future<ReplyFeedback> reviewReply(ReplyRequest request) {
    throw UnimplementedError();
  }

  @override
  Future<GrammarLesson> generateGrammarLesson(GrammarRequest request) {
    throw UnimplementedError();
  }
}
