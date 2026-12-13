import 'package:ai_lingo/features/progress/models/progress_test.dart';
import 'package:ai_lingo/features/quiz/cubit/quiz_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/builders.dart';

List<QuizAnswer> mixed({
  required int currentRight,
  required int currentWrong,
  required int upperRight,
  required int upperWrong,
  String level = 'A2',
  String next = 'B1',
}) {
  return [
    for (var i = 0; i < currentRight; i++) answer(level, true),
    for (var i = 0; i < currentWrong; i++) answer(level, false),
    for (var i = 0; i < upperRight; i++) answer(next, true),
    for (var i = 0; i < upperWrong; i++) answer(next, false),
  ];
}

void main() {
  group('ProgressTestResult.percent', () {
    test('is zero for no answers', () {
      expect(ProgressTestResult.percent(const []), 0);
    });

    test('rounds to the nearest whole percent', () {
      final answers = [
        answer('A2', true),
        answer('A2', false),
        answer('A2', false),
      ];
      expect(ProgressTestResult.percent(answers), 33);
    });
  });

  group('ProgressTestResult.evaluate', () {
    test(
      'promotes with 80 percent on the current level and 50 on the next',
      () {
        final result = ProgressTestResult.evaluate(
          'A2',
          mixed(currentRight: 8, currentWrong: 2, upperRight: 3, upperWrong: 3),
        );
        expect(result.nextLevel, 'B1');
        expect(result.currentPercent, 80);
        expect(result.nextPercent, 50);
        expect(result.outcome, TestOutcome.promote);
      },
    );

    test('stays when the next level is below 50 percent', () {
      final result = ProgressTestResult.evaluate(
        'A2',
        mixed(currentRight: 9, currentWrong: 1, upperRight: 1, upperWrong: 5),
      );
      expect(result.outcome, TestOutcome.stay);
    });

    test('stays between 50 and 80 percent on the current level', () {
      final result = ProgressTestResult.evaluate(
        'A2',
        mixed(currentRight: 6, currentWrong: 4, upperRight: 3, upperWrong: 3),
      );
      expect(result.outcome, TestOutcome.stay);
    });

    test('asks for review below 50 percent on the current level', () {
      final result = ProgressTestResult.evaluate(
        'A2',
        mixed(currentRight: 4, currentWrong: 6, upperRight: 3, upperWrong: 3),
      );
      expect(result.outcome, TestOutcome.review);
    });

    test('top level has no next level and stays at 50 percent or more', () {
      final result = ProgressTestResult.evaluate('C1', [
        answer('C1', true),
        answer('C1', false),
      ]);
      expect(result.hasNext, isFalse);
      expect(result.outcome, TestOutcome.stay);
    });

    test('top level asks for review below 50 percent', () {
      final result = ProgressTestResult.evaluate('C1', [
        answer('C1', true),
        answer('C1', false),
        answer('C1', false),
      ]);
      expect(result.outcome, TestOutcome.review);
    });

    test('reports totals and weak question kinds', () {
      final answers = [
        answer('A2', true, kind: 'gap'),
        answer('A2', true, kind: 'gap'),
        answer('A2', false, kind: 'error'),
        answer('A2', false, kind: 'error'),
      ];
      final result = ProgressTestResult.evaluate('A2', answers);
      expect(result.correct, 2);
      expect(result.total, 4);
      expect(result.weakKinds, ['error']);
    });

    test('no answers gives zero percent and a review outcome', () {
      final result = ProgressTestResult.evaluate('A2', const []);
      expect(result.currentPercent, 0);
      expect(result.outcome, TestOutcome.review);
    });
  });
}
