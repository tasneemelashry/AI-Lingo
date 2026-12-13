import 'package:ai_lingo/features/learning/models/setup_profile.dart';
import 'package:ai_lingo/features/setup/cubit/setup_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('starts with the default draft', () {
    final draft = SetupCubit().state;
    expect(draft.level, 'A2');
    expect(draft.interests, isEmpty);
    expect(draft.goals, isEmpty);
    expect(draft.dailyMinutes, 10);
    expect(draft.helpMode, 'guided');
  });

  test('toggleInterest adds and removes', () {
    final cubit = SetupCubit();
    cubit.toggleInterest('Travel');
    cubit.toggleInterest('Music');
    expect(cubit.state.interests, ['Travel', 'Music']);
    cubit.toggleInterest('Travel');
    expect(cubit.state.interests, ['Music']);
  });

  test('toggleGoal adds and removes', () {
    final cubit = SetupCubit();
    cubit.toggleGoal('Work');
    expect(cubit.state.goals, ['Work']);
    cubit.toggleGoal('Work');
    expect(cubit.state.goals, isEmpty);
  });

  test('setLevel stores the summary and resets it when omitted', () {
    final cubit = SetupCubit();
    cubit.setLevel('B1', summary: 'Solid base');
    expect(cubit.state.level, 'B1');
    expect(cubit.state.levelSummary, 'Solid base');
    cubit.setLevel('B2');
    expect(cubit.state.levelSummary, '');
  });

  test('setMinutes and setHelpMode update the draft', () {
    final cubit = SetupCubit();
    cubit.setMinutes(30);
    cubit.setHelpMode('challenge');
    expect(cubit.state.dailyMinutes, 30);
    expect(cubit.state.helpMode, 'challenge');
  });

  test('begin copies an existing profile into the draft', () {
    final cubit = SetupCubit();
    cubit.begin(
      const SetupProfile(
        level: 'C1',
        interests: ['Sports'],
        goals: ['Exams'],
        dailyMinutes: 45,
        helpMode: 'balanced',
      ),
    );
    expect(cubit.state.level, 'C1');
    expect(cubit.state.interests, ['Sports']);
    expect(cubit.state.dailyMinutes, 45);
    expect(cubit.state.helpMode, 'balanced');
  });

  test('toProfile marks the setup as completed', () {
    final cubit = SetupCubit();
    cubit.setLevel('B1');
    cubit.toggleInterest('Travel');
    final profile = cubit.state.toProfile();
    expect(profile.completed, isTrue);
    expect(profile.level, 'B1');
    expect(profile.interests, ['Travel']);
  });
}
