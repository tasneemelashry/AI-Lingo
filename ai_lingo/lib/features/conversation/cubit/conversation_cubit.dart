import 'package:ai_lingo/features/ai/data/ai_failure.dart';
import 'package:ai_lingo/features/ai/data/ai_service.dart';
import 'package:ai_lingo/features/ai/models/chat_turn.dart';
import 'package:ai_lingo/features/ai/models/dialogue.dart';
import 'package:ai_lingo/features/ai/models/scenario.dart';
import 'package:ai_lingo/features/conversation/cubit/conversation_state.dart';
import 'package:ai_lingo/features/conversation/models/chat_message.dart';
import 'package:ai_lingo/features/conversation/models/chat_summary.dart';
import 'package:ai_lingo/features/learning/cubit/learning_cubit.dart';
import 'package:ai_lingo/features/learning/models/session_record.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ConversationCubit extends Cubit<ConversationState> {
  final AiService ai;
  final LearningCubit learning;

  late final List<String> knownWords = buildKnownWords();
  final List<NewExpression> newExpressions = [];
  final List<NewExpression> savedWords = [];

  /// Cards for words the learner asked for in Arabic, shown one after another.
  final List<NewExpression> pendingCards = [];
  final List<ChatMessage> messages = [];
  final int totalAiTurns = 3;

  late Scenario scenario;
  String suggestion = '';
  NewExpression? wordCard;
  bool isFinished = false;

  DateTime startedAt = DateTime.now();
  ChatSummary? summary;

  ConversationCubit(this.ai, this.learning) : super(ConversationLoading());

  List<String> buildKnownWords() {
    // Only the learner's own mastered words. No made-up fallback words, so
    // nothing unrelated gets pushed into the situation.
    return learning.state.words
        .where((w) => w.isKnown)
        .map((w) => w.word)
        .toList();
  }

  int get aiCount => messages.where((message) => !message.isUser).length;

  List<ChatLine> get history => messages
      .map((message) => ChatLine(isUser: message.isUser, text: message.text))
      .toList();

  ChatRequest buildRequest() {
    return ChatRequest(
      scenarioTitle: scenario.title,
      level: learning.state.profile.level,
      helpMode: learning.state.profile.help,
      knownWords: knownWords,
      history: history,
      aiTurnNumber: aiCount + 1,
      totalAiTurns: totalAiTurns,
    );
  }

  Future<void> start(Scenario scenario) async {
    this.scenario = scenario;
    startedAt = DateTime.now();
    summary = null;
    emit(ConversationLoading());
    messages.clear();
    newExpressions.clear();
    pendingCards.clear();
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
    // Words the learner asked for count as new words, unless already saved.
    for (final asked in turn.askedExpressions) {
      if (learning.isSaved(asked.word)) continue;
      final key = asked.word.toLowerCase();
      final exists = newExpressions.any((e) => e.word.toLowerCase() == key);
      if (exists) continue;
      newExpressions.add(asked);
      pendingCards.add(asked);
    }
    suggestion = turn.suggestedReply;
    wordCard = pendingCards.isEmpty ? null : pendingCards.removeAt(0);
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
    pendingCards.clear();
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
    wordCard = pendingCards.isEmpty ? null : pendingCards.removeAt(0);
    emitActive(false);
  }

  void saveWord() {
    final card = wordCard;
    if (card != null) {
      if (!savedWords.any((w) => w.word == card.word)) savedWords.add(card);
      learning.saveWord(card, scenario.title);
    }
    dismissWord();
  }

  ChatSummary? finish() {
    final existing = summary;
    if (existing != null) return existing;
    final userTurns = messages.where((m) => m.isUser).length;
    if (userTurns == 0) return null;
    final minutes = DateTime.now().difference(startedAt).inMinutes;
    final seen = messages
        .where((m) => !m.isUser)
        .map((m) => m.text.toLowerCase())
        .join(' ');
    final record = SessionRecord(
      scenarioTitle: scenario.title,
      category: scenario.categoryLabel,
      level: learning.state.profile.level,
      at: DateTime.now().millisecondsSinceEpoch,
      turns: messages.length,
      newWords: newExpressions.length,
      knownWords: knownWords
          .where((word) => seen.contains(word.toLowerCase()))
          .length,
      minutes: minutes < 1 ? 1 : minutes,
    );
    final created = ChatSummary(
      record: record,
      exchanges: [
        for (final message in messages)
          if (message.isUser && message.feedback != null)
            ReplyExchange(userText: message.text, feedback: message.feedback!),
      ],
      expressions: List.of(newExpressions),
    );
    summary = created;
    learning.recordSession(record);
    return created;
  }
}
