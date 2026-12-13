import 'package:ai_lingo/features/ai/data/ai_failure.dart';
import 'package:ai_lingo/features/ai/models/quiz_question.dart';
import 'package:ai_lingo/features/quiz/cubit/quiz_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/builders.dart';
import '../../helpers/fake_ai_service.dart';

void main() {
  const request = QuestionRequest(
    mode: QuizMode.grammar,
    level: 'A2',
    count: 2,
  );

  late FakeAiService ai;

  setUp(() {
    ai = FakeAiService()
      ..onQuestions = (_) async => [question(), question(answerIndex: 1)];
  });

  Future<QuizCubit> started({bool feedback = true}) async {
    final cubit = QuizCubit(ai, showFeedback: feedback);
    await cubit.start(request);
    return cubit;
  }

  test('starts in loading and becomes active on the first question', () async {
    final cubit = QuizCubit(ai, showFeedback: true);
    expect(cubit.state, isA<QuizLoading>());
    await cubit.start(request);
    final state = cubit.state as QuizActive;
    expect(state.index, 0);
    expect(state.total, 2);
    expect(state.selected, isNull);
    expect(state.revealed, isFalse);
    expect(state.isLast, isFalse);
  });

  test('emits the AI message when generation fails', () async {
    ai.onQuestions = (_) async => throw AiException('No questions came back.');
    final cubit = QuizCubit(ai, showFeedback: true);
    await cubit.start(request);
    expect(
      cubit.state,
      isA<QuizError>().having(
        (s) => s.message,
        'message',
        'No questions came back.',
      ),
    );
  });

  test('emits a generic message on an unexpected error', () async {
    ai.onQuestions = (_) async => throw StateError('boom');
    final cubit = QuizCubit(ai, showFeedback: true);
    await cubit.start(request);
    expect(
      cubit.state,
      isA<QuizError>().having(
        (s) => s.message,
        'message',
        'Something went wrong. Please try again.',
      ),
    );
  });

  test('retry asks the AI again with the same request', () async {
    ai.onQuestions = (_) async => throw AiException('x');
    final cubit = QuizCubit(ai, showFeedback: true);
    await cubit.start(request);
    ai.onQuestions = (_) async => [question()];
    cubit.retry();
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state, isA<QuizActive>());
    expect(ai.questionRequests, hasLength(2));
    expect(
      identical(ai.questionRequests.first, ai.questionRequests.last),
      isTrue,
    );
  });

  test('retry does nothing before the first start', () {
    final cubit = QuizCubit(ai, showFeedback: true)..retry();
    expect(cubit.state, isA<QuizLoading>());
    expect(ai.questionRequests, isEmpty);
  });

  test(
    'select stores the choice and submit without a choice is ignored',
    () async {
      final cubit = await started();
      cubit.submit();
      expect((cubit.state as QuizActive).revealed, isFalse);
      cubit.select(2);
      expect((cubit.state as QuizActive).selected, 2);
    },
  );

  test(
    'with feedback, submit reveals the answer and locks the choice',
    () async {
      final cubit = await started();
      cubit.select(1);
      cubit.submit();
      var state = cubit.state as QuizActive;
      expect(state.revealed, isTrue);
      cubit.select(0);
      state = cubit.state as QuizActive;
      expect(state.selected, 1);
      cubit.submit();
      expect(cubit.answers, hasLength(1));
    },
  );

  test(
    'without feedback, submit moves straight to the next question',
    () async {
      final cubit = await started(feedback: false);
      cubit.select(0);
      cubit.submit();
      final state = cubit.state as QuizActive;
      expect(state.index, 1);
      expect(state.selected, isNull);
      expect(state.isLast, isTrue);
    },
  );

  test(
    'advance resets selection and the last advance finishes the quiz',
    () async {
      final cubit = await started();
      cubit.select(0);
      cubit.submit();
      cubit.advance();
      var state = cubit.state as QuizActive;
      expect(state.index, 1);
      expect(state.revealed, isFalse);
      expect(state.selected, isNull);

      cubit.select(0);
      cubit.submit();
      cubit.advance();
      expect(cubit.state, isA<QuizDone>());
    },
  );

  test('QuizDone counts correct answers', () async {
    final cubit = await started(feedback: false);
    final first = (cubit.state as QuizActive).question;
    cubit.select(first.answerIndex);
    cubit.submit();
    final second = (cubit.state as QuizActive).question;
    cubit.select((second.answerIndex + 1) % second.options.length);
    cubit.submit();
    final done = cubit.state as QuizDone;
    expect(done.answers, hasLength(2));
    expect(done.correct, 1);
  });

  test('starting again clears earlier answers', () async {
    final cubit = await started(feedback: false);
    cubit.select(0);
    cubit.submit();
    await cubit.start(request);
    expect(cubit.answers, isEmpty);
    expect((cubit.state as QuizActive).index, 0);
  });
}
