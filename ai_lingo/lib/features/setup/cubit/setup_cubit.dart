import 'package:ai_lingo/features/learning/models/setup_profile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SetupDraft {
  final String level;
  final String levelSummary;
  final List<String> interests;
  final List<String> goals;
  final int dailyMinutes;
  final String helpMode;

  const SetupDraft({
    this.level = 'A2',
    this.levelSummary = '',
    this.interests = const [],
    this.goals = const [],
    this.dailyMinutes = 10,
    this.helpMode = 'guided',
  });

  SetupDraft copyWith({
    String? level,
    String? levelSummary,
    List<String>? interests,
    List<String>? goals,
    int? dailyMinutes,
    String? helpMode,
  }) {
    return SetupDraft(
      level: level ?? this.level,
      levelSummary: levelSummary ?? this.levelSummary,
      interests: interests ?? this.interests,
      goals: goals ?? this.goals,
      dailyMinutes: dailyMinutes ?? this.dailyMinutes,
      helpMode: helpMode ?? this.helpMode,
    );
  }

  SetupProfile toProfile() {
    return SetupProfile(
      completed: true,
      level: level,
      levelSummary: levelSummary,
      interests: interests,
      goals: goals,
      dailyMinutes: dailyMinutes,
      helpMode: helpMode,
    );
  }
}

class SetupCubit extends Cubit<SetupDraft> {
  SetupCubit() : super(const SetupDraft());

  void begin(SetupProfile profile) {
    emit(
      SetupDraft(
        level: profile.level,
        levelSummary: profile.levelSummary,
        interests: profile.interests,
        goals: profile.goals,
        dailyMinutes: profile.dailyMinutes,
        helpMode: profile.helpMode,
      ),
    );
  }

  void setLevel(String level, {String summary = ''}) {
    emit(state.copyWith(level: level, levelSummary: summary));
  }

  void toggleInterest(String interest) {
    emit(state.copyWith(interests: toggle(state.interests, interest)));
  }

  void toggleGoal(String goal) {
    emit(state.copyWith(goals: toggle(state.goals, goal)));
  }

  void setMinutes(int minutes) => emit(state.copyWith(dailyMinutes: minutes));

  void setHelpMode(String mode) => emit(state.copyWith(helpMode: mode));

  List<String> toggle(List<String> list, String item) {
    return list.contains(item)
        ? list.where((e) => e != item).toList()
        : [...list, item];
  }
}
