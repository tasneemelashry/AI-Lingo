import 'dart:async';
import 'package:ai_lingo/features/ai/data/ai_failure.dart';
import 'package:ai_lingo/features/ai/data/ai_service.dart';
import 'package:ai_lingo/features/ai/models/scenario.dart';
import 'package:ai_lingo/features/learning/cubit/learning_cubit.dart';
import 'package:ai_lingo/features/learning/cubit/learning_state.dart';
import 'package:ai_lingo/features/practice/cubit/scenarios_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ScenariosCubit extends Cubit<ScenariosState> {
  final AiService ai;
  final LearningCubit learning;

  /// Suggestions older than this are replaced with fresh ones.
  static const Duration refreshAfter = Duration(hours: 6);

  /// How many finished chats are sent to the AI so it does not repeat them.
  static const int avoidLimit = 20;

  DateTime? loadedAt;
  int seenSessions = 0;
  String? uid;
  StreamSubscription? subscription;

  ScenariosCubit(this.ai, this.learning) : super(ScenariosInitial()) {
    uid = learning.state.uid;
    seenSessions = learning.state.sessions.length;
    subscription = learning.stream.listen(onLearningChanged);
  }

  void onLearningChanged(LearningState learningState) {
    if (learningState.uid != uid) {
      uid = learningState.uid;
      loadedAt = null;
      seenSessions = learningState.sessions.length;
      emit(ScenariosInitial());
      return;
    }
    refreshWhenFinished();
  }

  static String normalize(String text) =>
      text.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

  Set<String> doneTitles() => {
    for (final s in learning.state.sessions) normalize(s.scenarioTitle),
  };

  bool isDone(Scenario scenario) {
    final done = doneTitles();
    return done.contains(normalize(scenario.title)) ||
        (scenario.id.isNotEmpty && done.contains(normalize(scenario.id)));
  }

  /// The suggested chat: the first one the learner has not done yet.
  Scenario? pick(List<Scenario> scenarios) {
    if (scenarios.isEmpty) return null;
    for (final scenario in scenarios) {
      if (!isDone(scenario)) return scenario;
    }
    return scenarios.first;
  }

  bool get isStale =>
      loadedAt != null && DateTime.now().difference(loadedAt!) > refreshAfter;

  void loadIfNeeded() {
    if (state is ScenariosInitial || state is ScenariosError || isStale) {
      loadScenarios();
    }
  }

  // After a chat is finished, ask for new situations once every suggestion
  // has been done, so the same topic is not offered again.
  void refreshWhenFinished() {
    final count = learning.state.sessions.length;
    if (count == seenSessions) return;
    seenSessions = count;
    final current = state;
    if (current is ScenariosLoaded &&
        current.scenarios.every((s) => isDone(s))) {
      loadScenarios();
    }
  }

  Future<void> loadScenarios() async {
    final profile = learning.state.profile;
    final avoid = [
      for (final s in learning.state.sessions.reversed.take(avoidLimit))
        s.scenarioTitle,
    ];
    final requestUid = uid;
    emit(ScenariosLoading());
    try {
      final scenarios = await ai.generateScenarios(
        ScenarioRequest(
          level: profile.level,
          interests: profile.interests.isEmpty
              ? const ['Travel', 'Daily life']
              : profile.interests,
          goals: profile.goals.isEmpty
              ? const ['Conversation', 'Vocabulary']
              : profile.goals,
          avoidTitles: avoid,
        ),
      );
      if (requestUid != uid) return;
      // Drop situations the learner already did, unless nothing else is left.
      final fresh = scenarios.where((s) => !isDone(s)).toList();
      loadedAt = DateTime.now();
      emit(ScenariosLoaded(fresh.isEmpty ? scenarios : fresh));
    } on AiException catch (e) {
      if (requestUid != uid) return;
      emit(ScenariosError(e.message));
    } catch (e) {
      if (requestUid != uid) return;
      emit(ScenariosError('Something went wrong. Please try again.'));
    }
  }

  @override
  Future<void> close() {
    subscription?.cancel();
    return super.close();
  }
}
