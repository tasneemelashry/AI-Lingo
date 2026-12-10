import 'package:ai_lingo/features/ai/models/dialogue.dart';

class SetupProfile {
  final bool completed;
  final String level;
  final String levelSummary;
  final List<String> interests;
  final List<String> goals;
  final int dailyMinutes;
  final String helpMode;

  const SetupProfile({
    this.completed = false,
    this.level = 'A2',
    this.levelSummary = '',
    this.interests = const [],
    this.goals = const [],
    this.dailyMinutes = 10,
    this.helpMode = 'guided',
  });

  HelpMode get help {
    return HelpMode.values.firstWhere(
      (mode) => mode.name == helpMode,
      orElse: () => HelpMode.guided,
    );
  }

  SetupProfile copyWith({
    bool? completed,
    String? level,
    String? levelSummary,
    List<String>? interests,
    List<String>? goals,
    int? dailyMinutes,
    String? helpMode,
  }) {
    return SetupProfile(
      completed: completed ?? this.completed,
      level: level ?? this.level,
      levelSummary: levelSummary ?? this.levelSummary,
      interests: interests ?? this.interests,
      goals: goals ?? this.goals,
      dailyMinutes: dailyMinutes ?? this.dailyMinutes,
      helpMode: helpMode ?? this.helpMode,
    );
  }

  Map<String, dynamic> toJSON() => {
    'completed': completed,
    'level': level,
    'levelSummary': levelSummary,
    'interests': interests,
    'goals': goals,
    'dailyMinutes': dailyMinutes,
    'helpMode': helpMode,
  };

  factory SetupProfile.fromJSON(Map<String, dynamic>? json) {
    if (json == null) return const SetupProfile();
    List<String> strings(Object? value) {
      if (value is! List) return const [];
      return value.map((item) => item.toString()).toList();
    }

    return SetupProfile(
      completed: json['completed'] == true,
      level: (json['level'] ?? 'A2').toString(),
      levelSummary: (json['levelSummary'] ?? '').toString(),
      interests: strings(json['interests']),
      goals: strings(json['goals']),
      dailyMinutes: (json['dailyMinutes'] as num?)?.toInt() ?? 10,
      helpMode: (json['helpMode'] ?? 'guided').toString(),
    );
  }
}
