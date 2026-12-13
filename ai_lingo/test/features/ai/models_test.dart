import 'package:ai_lingo/features/ai/models/chat_turn.dart';
import 'package:ai_lingo/features/ai/models/dialogue.dart';
import 'package:ai_lingo/features/ai/models/quiz_question.dart';
import 'package:ai_lingo/features/ai/models/reply_feedback.dart';
import 'package:ai_lingo/features/ai/models/scenario.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/builders.dart';

void main() {
  group('ChatTurn.fromJSON', () {
    test('first turn has no feedback and ignores asked expressions', () {
      final turn = ChatTurn.fromJSON({
        'message': '  Hello!  ',
        'suggestedReply': ' Hi ',
        'praise': 'Nice',
        'askedExpressions': [expressionJson('menu')],
      }, chatRequest(first: true));

      expect(turn.message, 'Hello!');
      expect(turn.suggestedReply, 'Hi');
      expect(turn.feedback, isNull);
      expect(turn.askedExpressions, isEmpty);
    });

    test('later turn keeps feedback and marks asked words as fromUser', () {
      final turn = ChatTurn.fromJSON({
        'message': 'Great!',
        'praise': 'Clear sentence',
        'askedExpressions': [expressionJson('menu')],
      }, chatRequest(first: false));

      expect(turn.feedback?.praise, 'Clear sentence');
      expect(turn.askedExpressions.single.word, 'menu');
      expect(turn.askedExpressions.single.fromUser, isTrue);
    });

    test('limits new expressions to maxNewWords', () {
      final turn = ChatTurn.fromJSON({
        'message': 'Hi',
        'newExpressions': [
          expressionJson('a'),
          expressionJson('b'),
          expressionJson('c'),
        ],
      }, chatRequest(maxNewWords: 2));

      expect(turn.newExpressions.map((e) => e.word), ['a', 'b']);
    });

    test('limits asked expressions to three', () {
      final turn = ChatTurn.fromJSON({
        'message': 'Hi',
        'askedExpressions': [
          for (final w in ['a', 'b', 'c', 'd']) expressionJson(w),
        ],
      }, chatRequest(first: false));

      expect(turn.askedExpressions, hasLength(3));
    });

    test('drops expressions with an empty word', () {
      final turn = ChatTurn.fromJSON({
        'message': 'Hi',
        'newExpressions': [expressionJson('  '), expressionJson('ok')],
      }, chatRequest());

      expect(turn.newExpressions.map((e) => e.word), ['ok']);
    });

    test('missing optional lists do not crash', () {
      final turn = ChatTurn.fromJSON({'message': 'Hi'}, chatRequest());
      expect(turn.newExpressions, isEmpty);
      expect(turn.askedExpressions, isEmpty);
      expect(turn.suggestedReply, '');
    });
  });

  group('ChatRequest', () {
    test('isFirst depends on history', () {
      expect(chatRequest(first: true).isFirst, isTrue);
      expect(chatRequest(first: false).isFirst, isFalse);
    });

    test('isClosing is true only after the planned AI turns', () {
      ChatRequest at(int n) => ChatRequest(
        scenarioTitle: 't',
        level: 'A2',
        helpMode: HelpMode.guided,
        knownWords: const [],
        history: const [],
        aiTurnNumber: n,
        totalAiTurns: 3,
      );
      expect(at(3).isClosing, isFalse);
      expect(at(4).isClosing, isTrue);
    });
  });

  group('ReplyFeedback.fromJSON', () {
    test('turns blank corrected text and tip into null', () {
      final feedback = ReplyFeedback.fromJSON({
        'praise': 'Good',
        'correctedText': '   ',
        'tip': '',
      });
      expect(feedback.correctedText, isNull);
      expect(feedback.tip, isNull);
    });

    test('keeps real corrected text and tip', () {
      final feedback = ReplyFeedback.fromJSON({
        'praise': 'Good',
        'correctedText': 'I went home.',
        'tip': 'Use past simple.',
      });
      expect(feedback.correctedText, 'I went home.');
      expect(feedback.tip, 'Use past simple.');
    });
  });

  group('Dialogue.fromJSON', () {
    final json = {
      'turns': [
        {'speaker': 'ai', 'text': 'Hello'},
        {'speaker': 'user', 'text': 'Hi there'},
        {'speaker': 'ai', 'text': 'How are you?'},
      ],
      'newExpressions': [
        expressionJson('a'),
        expressionJson('b'),
        expressionJson('c'),
        expressionJson('d'),
      ],
      'suggestedReply': 'Fine, thanks.',
    };

    test('limits new expressions and parses turns', () {
      final dialogue = Dialogue.fromJSON(json, 3);
      expect(dialogue.newExpressions, hasLength(3));
      expect(dialogue.turns, hasLength(3));
      expect(dialogue.aiTurns, hasLength(2));
    });

    test('suggestionAfter uses the next user turn or the fallback', () {
      final dialogue = Dialogue.fromJSON(json, 3);
      expect(dialogue.suggestionAfter(dialogue.turns[0]), 'Hi there');
      expect(dialogue.suggestionAfter(dialogue.turns[2]), 'Fine, thanks.');
    });
  });

  group('Scenario.fromJSON', () {
    test('uses defaults for missing optional fields', () {
      final s = Scenario.fromJSON({'id': 'x', 'title': 'T', 'steps': []}, 'B1');
      expect(s.icon, 'chat');
      expect(s.estimatedMinutes, 5);
      expect(s.newWordsCount, 3);
      expect(s.level, 'B1');
      expect(s.categoryLabel, 'General');
    });

    test('keeps a provided category', () {
      expect(scenario().categoryLabel, 'Daily life');
    });

    test('throws when steps are missing', () {
      expect(
        () => Scenario.fromJSON({'id': 'x', 'title': 'T'}, 'A1'),
        throwsA(isA<TypeError>()),
      );
    });
  });

  group('QuizQuestion.fromJSON', () {
    Map<String, dynamic> json({
      String prompt = 'Pick one',
      List<Object?> options = const ['a', 'b', 'c'],
      Object? answerIndex = 1,
    }) {
      return {
        'kind': 'gap',
        'level': 'A2',
        'prompt': prompt,
        'options': options,
        'answerIndex': answerIndex,
      };
    }

    test('keeps the correct answer after shuffling the options', () {
      for (var i = 0; i < 50; i++) {
        final q = QuizQuestion.fromJSON(json())!;
        expect(q.answer, 'b');
        expect(q.options.toSet(), {'a', 'b', 'c'});
      }
    });

    test('returns null for an empty prompt', () {
      expect(QuizQuestion.fromJSON(json(prompt: '  ')), isNull);
    });

    test('returns null when fewer than two usable options exist', () {
      expect(QuizQuestion.fromJSON(json(options: ['a', ' '])), isNull);
    });

    test('returns null for an out-of-range or missing answer index', () {
      expect(QuizQuestion.fromJSON(json(answerIndex: 3)), isNull);
      expect(QuizQuestion.fromJSON(json(answerIndex: -1)), isNull);
      expect(QuizQuestion.fromJSON(json(answerIndex: null)), isNull);
    });
  });

  group('QuestionRequest.buildPlan', () {
    test('placement plan spreads questions over all five levels', () {
      final plan = const QuestionRequest(
        mode: QuizMode.placement,
        level: 'A2',
        count: 15,
      ).buildPlan();

      expect(plan, hasLength(15));
      expect(plan.first['level'], 'A1');
      expect(plan.last['level'], 'C1');
      expect(
        plan.map((p) => p['level']).toSet(),
        QuestionRequest.levels.toSet(),
      );
    });

    test('review plan has one question per word and uses all three kinds', () {
      final plan = const QuestionRequest(
        mode: QuizMode.review,
        level: 'A2',
        words: [QuizWord('a', 'x'), QuizWord('b', 'x'), QuizWord('c', 'x')],
      ).buildPlan();

      expect(plan.map((p) => p['kind']), ['meaning', 'gap', 'usage']);
    });

    test('progress plan switches to the next level after 60 percent', () {
      final plan = const QuestionRequest(
        mode: QuizMode.progress,
        level: 'A2',
        nextLevel: 'B1',
        count: 10,
      ).buildPlan();

      expect(plan.take(6).every((p) => p['level'] == 'A2'), isTrue);
      expect(plan.skip(6).every((p) => p['level'] == 'B1'), isTrue);
    });

    test('progress plan at the top level stays on the current level', () {
      final plan = const QuestionRequest(
        mode: QuizMode.progress,
        level: 'C1',
        count: 10,
      ).buildPlan();

      expect(plan.every((p) => p['level'] == 'C1'), isTrue);
    });

    test('total follows word count in review mode and count otherwise', () {
      expect(
        const QuestionRequest(
          mode: QuizMode.review,
          level: 'A2',
          words: [QuizWord('a', 'x')],
          count: 9,
        ).total,
        1,
      );
      expect(
        const QuestionRequest(
          mode: QuizMode.grammar,
          level: 'A2',
          count: 5,
        ).total,
        5,
      );
    });
  });
}
