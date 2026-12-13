import 'package:ai_lingo/features/ai/data/ai_failure.dart';
import 'package:ai_lingo/features/conversation/cubit/conversation_cubit.dart';
import 'package:ai_lingo/features/conversation/cubit/conversation_state.dart';
import 'package:ai_lingo/features/learning/cubit/learning_state.dart';
import 'package:ai_lingo/features/learning/models/setup_profile.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/builders.dart';
import '../../helpers/fake_ai_service.dart';
import '../../helpers/fakes.dart';

void main() {
  late FakeAiService ai;
  late FakeLearning learning;
  late ConversationCubit cubit;
  var calls = 0;

  setUp(() {
    calls = 0;
    ai = FakeAiService()
      ..onChat = (request) async {
        calls++;
        return aiTurn(
          first: request.isFirst,
          message: 'AI message $calls',
          withFeedback: !request.isFirst,
        );
      };
    learning = FakeLearning(
      initial: LearningState(
        profile: const SetupProfile(completed: true, level: 'B1'),
        words: [savedWord('menu', mastery: 3, reviews: 3), savedWord('bill')],
      ),
    );
    cubit = ConversationCubit(ai, learning);
  });

  test('start sends the first request and shows the AI greeting', () async {
    await cubit.start(scenario());
    final request = ai.chatRequests.single;
    expect(request.isFirst, isTrue);
    expect(request.level, 'B1');
    expect(request.aiTurnNumber, 1);
    expect(request.knownWords, ['menu']);

    final state = cubit.state as ConversationActive;
    expect(state.messages.single.isUser, isFalse);
    expect(state.messages.single.text, 'AI message 1');
    expect(state.isThinking, isFalse);
    expect(state.isFinished, isFalse);
  });

  test('start shows an error when the AI fails', () async {
    ai.onChat = (_) async => throw AiException('The AI is very busy.');
    await cubit.start(scenario());
    expect(
      cubit.state,
      isA<ConversationError>().having(
        (s) => s.message,
        'message',
        'The AI is very busy.',
      ),
    );
  });

  test('sendReply ignores blank text', () async {
    await cubit.start(scenario());
    await cubit.sendReply('   ');
    expect(ai.chatRequests, hasLength(1));
  });

  test(
    'sendReply trims the text, adds both messages and attaches feedback',
    () async {
      await cubit.start(scenario());
      await cubit.sendReply('  I would like a coffee  ');

      final state = cubit.state as ConversationActive;
      expect(state.messages.map((m) => m.text), [
        'AI message 1',
        'I would like a coffee',
        'AI message 2',
      ]);
      expect(state.messages[1].feedback?.praise, 'Clear and friendly');
      expect(ai.chatRequests.last.aiTurnNumber, 2);
      expect(ai.chatRequests.last.history, hasLength(2));
    },
  );

  test('a failed reply is removed and returned for retry', () async {
    await cubit.start(scenario());
    ai.onChat = (_) async => throw AiException('No connection.');
    await cubit.sendReply('Hello there');

    final state = cubit.state as ConversationActive;
    expect(state.messages, hasLength(1));
    expect(state.error, 'No connection.');
    expect(state.failedReply, 'Hello there');
    expect(state.isThinking, isFalse);
  });

  test('an unexpected error gives the generic message', () async {
    await cubit.start(scenario());
    ai.onChat = (_) async => throw StateError('boom');
    await cubit.sendReply('Hello there');
    expect(
      (cubit.state as ConversationActive).error,
      'Something went wrong. Please try again.',
    );
  });

  test('chat finishes after the closing AI turn', () async {
    await cubit.start(scenario());
    for (var i = 0; i < 3; i++) {
      await cubit.sendReply('reply $i');
      expect((cubit.state as ConversationActive).isFinished, i == 2);
    }
    expect(cubit.aiCount, 4);
    expect(ai.chatRequests.last.isClosing, isTrue);
  });

  test('new expressions are collected without duplicates', () async {
    ai.onChat = (request) async => aiTurn(
      first: request.isFirst,
      newWords: ['receipt'],
      withFeedback: !request.isFirst,
    );
    await cubit.start(scenario());
    await cubit.sendReply('ok');
    expect(cubit.newExpressions.map((e) => e.word), ['receipt']);
  });

  test('asked words become cards one after another', () async {
    ai.onChat = (request) async => aiTurn(
      first: request.isFirst,
      askedWords: request.isFirst ? [] : ['napkin', 'straw'],
      withFeedback: !request.isFirst,
    );
    await cubit.start(scenario());
    await cubit.sendReply('كيف أقول منديل');

    var state = cubit.state as ConversationActive;
    expect(state.wordCard?.word, 'napkin');
    cubit.dismissWord();
    state = cubit.state as ConversationActive;
    expect(state.wordCard?.word, 'straw');
    cubit.dismissWord();
    state = cubit.state as ConversationActive;
    expect(state.wordCard, isNull);
  });

  test('asked words that are already saved are skipped', () async {
    learning.current = LearningState(words: [savedWord('napkin')]);
    ai.onChat = (request) async => aiTurn(
      first: request.isFirst,
      askedWords: request.isFirst ? [] : ['napkin'],
      withFeedback: !request.isFirst,
    );
    await cubit.start(scenario());
    await cubit.sendReply('x');
    expect(cubit.newExpressions, isEmpty);
    expect((cubit.state as ConversationActive).wordCard, isNull);
  });

  test('saveWord stores the card once and dismisses it', () async {
    ai.onChat = (request) async => aiTurn(
      first: request.isFirst,
      askedWords: request.isFirst ? [] : ['napkin'],
      withFeedback: !request.isFirst,
    );
    await cubit.start(scenario());
    await cubit.sendReply('x');
    cubit.saveWord();
    expect(cubit.savedWords.map((w) => w.word), ['napkin']);
    expect(learning.savedWordKeys, ['napkin']);
    expect((cubit.state as ConversationActive).wordCard, isNull);
  });

  test('showWord finds a word ignoring case', () async {
    ai.onChat = (request) async =>
        aiTurn(first: request.isFirst, newWords: ['Receipt']);
    await cubit.start(scenario());
    cubit.showWord('receipt');
    expect((cubit.state as ConversationActive).wordCard?.word, 'Receipt');
  });

  test('finish returns null when the learner never replied', () async {
    await cubit.start(scenario());
    expect(cubit.finish(), isNull);
    expect(learning.recordedSessions, isEmpty);
  });

  test(
    'finish records one session and returns the same summary again',
    () async {
      ai.onChat = (request) async => aiTurn(
        first: request.isFirst,
        message: 'Would you like the menu?',
        newWords: ['receipt'],
        withFeedback: !request.isFirst,
        correctedText: request.isFirst ? null : 'I would like coffee.',
      );
      await cubit.start(scenario(title: 'Cafe'));
      await cubit.sendReply('i want coffee');

      final summary = cubit.finish()!;
      expect(summary.record.scenarioTitle, 'Cafe');
      expect(summary.record.turns, 3);
      expect(summary.record.newWords, 1);
      expect(summary.record.knownWords, 1);
      expect(summary.record.minutes, 1);
      expect(summary.replies, 1);
      expect(summary.corrections, hasLength(1));
      expect(identical(cubit.finish(), summary), isTrue);
      expect(learning.recordedSessions, hasLength(1));
    },
  );

  test('restarting clears the previous chat', () async {
    await cubit.start(scenario());
    await cubit.sendReply('hello');
    await cubit.start(scenario(id: 'other', title: 'Other'));
    expect(cubit.messages, hasLength(1));
    expect(cubit.summary, isNull);
    expect(cubit.newExpressions, isEmpty);
  });
}
