import 'package:ai_lingo/features/ai/data/ai_failure.dart';
import 'package:ai_lingo/features/ai/data/ai_service.dart';
import 'package:ai_lingo/features/ai/models/chat_turn.dart';
import 'package:ai_lingo/features/ai/models/dialogue.dart';
import 'package:ai_lingo/features/ai/models/scenario.dart';
import 'package:ai_lingo/features/conversation/cubit/conversation_state.dart';
import 'package:ai_lingo/features/conversation/models/chat_message.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ConversationCubit extends Cubit<ConversationState> {
  final AiService ai;

  final List<String> knownWords = [
    'recommend',
    'available',
    'coffee',
    'order',
    'please',
  ];
  final List<NewExpression> newExpressions = [];
  final List<NewExpression> savedWords = [];
  final List<ChatMessage> messages = [];
  final int totalAiTurns = 3;

  late Scenario scenario;
  String suggestion = '';
  NewExpression? wordCard;
  bool isFinished = false;

  ConversationCubit(this.ai) : super(ConversationLoading());

  int get aiCount => messages.where((message) => !message.isUser).length;

  List<ChatLine> get history => messages
      .map((message) => ChatLine(isUser: message.isUser, text: message.text))
      .toList();

  ChatRequest buildRequest() {
    return ChatRequest(
      scenarioTitle: scenario.title,
      level: scenario.level,
      helpMode: HelpMode.guided,
      knownWords: knownWords,
      history: history,
      aiTurnNumber: aiCount + 1,
      totalAiTurns: totalAiTurns,
    );
  }

  Future<void> start(Scenario scenario) async {
    this.scenario = scenario;
    emit(ConversationLoading());
    messages.clear();
    newExpressions.clear();
    suggestion = '';
    wordCard = null;
    isFinished = false;

    try {
      final turn = await ai.continueChat(buildRequest());
      addAiTurn(turn);
      emitActive(false);
    } on AiException catch (e) {
      emit(ConversationError(e.message));
    } catch (e) {
      emit(ConversationError('Something went wrong. Please try again.'));
    }
  }

  void addAiTurn(ChatTurn turn) {
    messages.add(ChatMessage(isUser: false, text: turn.message));
    for (final expression in turn.newExpressions) {
      final exists = newExpressions.any((e) => e.word == expression.word);
      if (!exists) newExpressions.add(expression);
    }
    suggestion = turn.suggestedReply;
    wordCard = null;
    isFinished = aiCount > totalAiTurns;
  }

  void emitActive(bool isThinking, {String? error, String? failedReply}) {
    emit(
      ConversationActive(
        knownWords: knownWords,
        newExpressions: List.of(newExpressions),
        messages: List.of(messages),
        suggestion: suggestion,
        wordCard: wordCard,
        isThinking: isThinking,
        isFinished: isFinished,
        totalTurns: totalAiTurns * 2,
        error: error,
        failedReply: failedReply,
      ),
    );
  }

  Future<void> sendReply(String reply) async {
    final text = reply.trim();
    if (text.isEmpty) return;

    final message = ChatMessage(isUser: true, text: text);
    messages.add(message);
    wordCard = null;
    emitActive(true);

    try {
      final turn = await ai.continueChat(buildRequest());
      message.feedback = turn.feedback;
      addAiTurn(turn);
      emitActive(false);
    } on AiException catch (e) {
      messages.remove(message);
      emitActive(false, error: e.message, failedReply: text);
    } catch (e) {
      messages.remove(message);
      emitActive(
        false,
        error: 'Something went wrong. Please try again.',
        failedReply: text,
      );
    }
  }

  void showWord(String word) {
    for (final expression in newExpressions) {
      if (expression.word.toLowerCase() == word.toLowerCase()) {
        wordCard = expression;
        emitActive(false);
        return;
      }
    }
  }

  void dismissWord() {
    wordCard = null;
    emitActive(false);
  }

  void saveWord() {
    if (wordCard != null) savedWords.add(wordCard!);
    dismissWord();
  }
}
