import 'package:ai_lingo/features/ai/data/ai_failure.dart';
import 'package:ai_lingo/features/learning/cubit/learning_state.dart';
import 'package:ai_lingo/features/learning/models/setup_profile.dart';
import 'package:ai_lingo/features/practice/cubit/scenarios_cubit.dart';
import 'package:ai_lingo/features/practice/cubit/scenarios_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/builders.dart';
import '../../helpers/fake_ai_service.dart';
import '../../helpers/fakes.dart';

void main() {
  late FakeAiService ai;
  late FakeLearning learning;

  setUp(() {
    ai = FakeAiService()
      ..onScenarios = (_) async => [
        scenario(id: 'a', title: 'Ordering at a cafe'),
        scenario(id: 'b', title: 'Asking for directions'),
      ];
    learning = FakeLearning(
      initial: const LearningState(
        profile: SetupProfile(completed: true, level: 'B1'),
      ),
    );
  });

  test('normalize keeps only lower case letters and digits', () {
    expect(ScenariosCubit.normalize('Ordering at a Cafe!'), 'orderingatacafe');
  });

  test(
    'loadScenarios sends level, interests and goals from the profile',
    () async {
      learning.current = const LearningState(
        profile: SetupProfile(
          completed: true,
          level: 'B1',
          interests: ['Sports'],
          goals: ['Work'],
        ),
      );
      final cubit = ScenariosCubit(ai, learning);
      await cubit.loadScenarios();
      final request = ai.scenarioRequests.single;
      expect(request.level, 'B1');
      expect(request.interests, ['Sports']);
      expect(request.goals, ['Work']);
      expect(cubit.state, isA<ScenariosLoaded>());
    },
  );

  test('empty interests and goals fall back to defaults', () async {
    final cubit = ScenariosCubit(ai, learning);
    await cubit.loadScenarios();
    final request = ai.scenarioRequests.single;
    expect(request.interests, ['Travel', 'Daily life']);
    expect(request.goals, ['Conversation', 'Vocabulary']);
  });

  test('titles of finished chats are sent so they are not repeated', () async {
    learning.current = LearningState(
      sessions: [session(day: DateTime(2026, 12, 1), title: 'Old chat')],
    );
    final cubit = ScenariosCubit(ai, learning);
    await cubit.loadScenarios();
    expect(ai.scenarioRequests.single.avoidTitles, ['Old chat']);
  });

  test('only the latest twenty finished chats are sent', () async {
    learning.current = LearningState(
      sessions: [
        for (var i = 0; i < 25; i++)
          session(day: DateTime(2026, 12, 1), title: 'Chat $i'),
      ],
    );
    final cubit = ScenariosCubit(ai, learning);
    await cubit.loadScenarios();
    final avoid = ai.scenarioRequests.single.avoidTitles;
    expect(avoid, hasLength(ScenariosCubit.avoidLimit));
    expect(avoid.first, 'Chat 24');
  });

  test('situations already done are dropped from the list', () async {
    learning.current = LearningState(
      sessions: [
        session(day: DateTime(2026, 12, 1), title: 'Ordering at a cafe'),
      ],
    );
    final cubit = ScenariosCubit(ai, learning);
    await cubit.loadScenarios();
    final loaded = cubit.state as ScenariosLoaded;
    expect(loaded.scenarios.map((s) => s.title), ['Asking for directions']);
  });

  test('when every suggestion is done the full list is kept', () async {
    learning.current = LearningState(
      sessions: [
        session(day: DateTime(2026, 12, 1), title: 'Ordering at a cafe'),
        session(day: DateTime(2026, 12, 1), title: 'Asking for directions'),
      ],
    );
    final cubit = ScenariosCubit(ai, learning);
    await cubit.loadScenarios();
    expect((cubit.state as ScenariosLoaded).scenarios, hasLength(2));
  });

  test('pick returns the first unfinished scenario, else the first one', () {
    learning.current = LearningState(
      sessions: [
        session(day: DateTime(2026, 12, 1), title: 'Ordering at a cafe'),
      ],
    );
    final cubit = ScenariosCubit(ai, learning);
    final list = [
      scenario(id: 'a', title: 'Ordering at a cafe'),
      scenario(id: 'b', title: 'Asking for directions'),
    ];
    expect(cubit.pick(list)!.id, 'b');
    expect(cubit.pick([list.first])!.id, 'a');
    expect(cubit.pick(const []), isNull);
  });

  test('an AI failure becomes an error state with its message', () async {
    ai.onScenarios = (_) async =>
        throw AiException('Too many requests for now.');
    final cubit = ScenariosCubit(ai, learning);
    await cubit.loadScenarios();
    expect(
      cubit.state,
      isA<ScenariosError>().having(
        (s) => s.message,
        'message',
        'Too many requests for now.',
      ),
    );
  });

  test('loadIfNeeded loads once and then does not reload fresh data', () async {
    final cubit = ScenariosCubit(ai, learning);
    cubit.loadIfNeeded();
    await Future<void>.delayed(Duration.zero);
    cubit.loadIfNeeded();
    await Future<void>.delayed(Duration.zero);
    expect(ai.scenarioRequests, hasLength(1));
  });

  test('loadIfNeeded retries after an error', () async {
    ai.onScenarios = (_) async => throw AiException('x');
    final cubit = ScenariosCubit(ai, learning);
    await cubit.loadScenarios();
    ai.onScenarios = (_) async => [scenario()];
    cubit.loadIfNeeded();
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state, isA<ScenariosLoaded>());
  });

  test('loadIfNeeded reloads data older than six hours', () async {
    final cubit = ScenariosCubit(ai, learning);
    await cubit.loadScenarios();
    cubit.loadedAt = DateTime.now().subtract(const Duration(hours: 7));
    expect(cubit.isStale, isTrue);
    cubit.loadIfNeeded();
    await Future<void>.delayed(Duration.zero);
    expect(ai.scenarioRequests, hasLength(2));
  });

  test('finishing the last suggested chat loads new situations', () async {
    final cubit = ScenariosCubit(ai, learning);
    await cubit.loadScenarios();
    expect(ai.scenarioRequests, hasLength(1));

    learning.push(
      LearningState(
        sessions: [
          session(day: DateTime(2026, 12, 1), title: 'Ordering at a cafe'),
          session(day: DateTime(2026, 12, 1), title: 'Asking for directions'),
        ],
      ),
    );
    await Future<void>.delayed(Duration.zero);
    expect(ai.scenarioRequests, hasLength(2));
  });

  test('finishing one of several chats does not reload', () async {
    final cubit = ScenariosCubit(ai, learning);
    await cubit.loadScenarios();
    learning.push(
      LearningState(
        sessions: [
          session(day: DateTime(2026, 12, 1), title: 'Ordering at a cafe'),
        ],
      ),
    );
    await Future<void>.delayed(Duration.zero);
    expect(ai.scenarioRequests, hasLength(1));
  });
}
