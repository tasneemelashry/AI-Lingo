import 'package:ai_lingo/features/learning/cubit/learning_state.dart';
import 'package:ai_lingo/features/learning/models/setup_profile.dart';
import 'package:ai_lingo/features/practice/cubit/scenarios_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/builders.dart';
import 'helpers/fake_ai_service.dart';
import 'helpers/fakes.dart';

void main() {
  test(
    'BUG-03: suggestions of the previous account must not survive an account switch',
    () async {
      final ai = FakeAiService()
        ..onScenarios = (_) async => [scenario(title: 'Account A chat')];
      final learning = FakeLearning(
        initial: const LearningState(
          uid: 'user-a',
          profile: SetupProfile(completed: true, level: 'A2'),
        ),
      );
      final cubit = ScenariosCubit(ai, learning);
      await cubit.loadScenarios();
      expect(ai.scenarioRequests, hasLength(1));

      learning.push(
        const LearningState(
          uid: 'user-b',
          profile: SetupProfile(completed: true, level: 'C1'),
        ),
      );
      await Future<void>.delayed(Duration.zero);

      cubit.loadIfNeeded();
      await Future<void>.delayed(Duration.zero);

      expect(ai.scenarioRequests, hasLength(2));
      expect(ai.scenarioRequests.last.level, 'C1');
    },
  );
}
