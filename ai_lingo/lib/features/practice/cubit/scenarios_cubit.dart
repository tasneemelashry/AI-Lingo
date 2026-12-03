import 'package:ai_lingo/features/ai/data/ai_failure.dart';
import 'package:ai_lingo/features/ai/data/ai_service.dart';
import 'package:ai_lingo/features/ai/models/scenario.dart';
import 'package:ai_lingo/features/practice/cubit/scenarios_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ScenariosCubit extends Cubit<ScenariosState> {
  final AiService ai;

  ScenariosCubit(this.ai) : super(ScenariosInitial());

  void loadIfNeeded() {
    if (state is ScenariosInitial || state is ScenariosError) {
      loadScenarios();
    }
  }

  Future<void> loadScenarios({
    String level = 'A2',
    List<String> interests = const ['Travel', 'Daily life'],
    List<String> goals = const ['Conversation', 'Vocabulary'],
  }) async {
    emit(ScenariosLoading());
    try {
      final scenarios = await ai.generateScenarios(
        ScenarioRequest(level: level, interests: interests, goals: goals),
      );
      emit(ScenariosLoaded(scenarios));
    } on AiException catch (e) {
      emit(ScenariosError(e.message));
    } catch (e) {
      emit(ScenariosError('Something went wrong. Please try again.'));
    }
  }
}
