import 'package:ai_lingo/features/learning/models/saved_word.dart';
import 'package:ai_lingo/features/learning/models/session_record.dart';
import 'package:ai_lingo/features/learning/models/setup_profile.dart';
import 'package:ai_lingo/features/progress/models/progress_test.dart';

class LearningState {
  final String? uid;
  final SetupProfile profile;
  final List<SavedWord> words;
  final List<SessionRecord> sessions;
  final Map<String, int> grammar;
  final List<TestRecord> tests;

  const LearningState({
    this.uid,
    this.profile = const SetupProfile(),
    this.words = const [],
    this.sessions = const [],
    this.grammar = const {},
    this.tests = const [],
  });

  LearningState copyWith({
    SetupProfile? profile,
    List<SavedWord>? words,
    List<SessionRecord>? sessions,
    Map<String, int>? grammar,
    List<TestRecord>? tests,
  }) {
    return LearningState(
      uid: uid,
      profile: profile ?? this.profile,
      words: words ?? this.words,
      sessions: sessions ?? this.sessions,
      grammar: grammar ?? this.grammar,
      tests: tests ?? this.tests,
    );
  }

  int get knownCount => words.where((w) => w.statusIndex == 2).length;

  int get learningCount => words.where((w) => w.statusIndex == 1).length;

  int get newCount => words.where((w) => w.statusIndex == 0).length;

  List<SavedWord> get reviewQueue {
    final list = words.where((w) => !w.isKnown).toList();
    list.sort((a, b) {
      final byMastery = a.mastery.compareTo(b.mastery);
      return byMastery != 0 ? byMastery : a.savedAt.compareTo(b.savedAt);
    });
    return list;
  }

  static DateTime dayOf(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  static DateTime daysAgo(int days) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day - days);
  }

  int minutesOn(DateTime day) {
    final target = dayOf(day);
    var total = 0;
    for (final session in sessions) {
      if (dayOf(session.date) == target) total += session.minutes;
    }
    return total;
  }

  int get todayMinutes => minutesOn(DateTime.now());

  List<double> get last7Minutes => [
    for (var i = 6; i >= 0; i--) minutesOn(daysAgo(i)).toDouble(),
  ];

  List<String> get last7Labels {
    const names = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return [
      for (var i = 6; i >= 1; i--) names[daysAgo(i).weekday - 1],
      'Today',
    ];
  }

  int get activeDays7 => last7Minutes.where((m) => m > 0).length;

  int get streak {
    var back = minutesOn(daysAgo(0)) > 0 ? 0 : 1;
    var count = 0;
    while (minutesOn(daysAgo(back)) > 0) {
      count++;
      back++;
    }
    return count;
  }

  int get totalMinutes => sessions.fold(0, (sum, s) => sum + s.minutes);

  static const int testIntervalDays = 7;

  int get daysSinceTest {
    if (tests.isEmpty) return 999;
    final last = dayOf(tests.last.date);
    return dayOf(DateTime.now()).difference(last).inDays;
  }

  int get sessionsSinceTest {
    if (tests.isEmpty) return sessions.length;
    final last = tests.last.at;
    return sessions.where((s) => s.at > last).length;
  }

  bool get testDue {
    if (tests.isEmpty) return sessions.length >= 3;
    return daysSinceTest >= testIntervalDays && sessionsSinceTest >= 2;
  }

  int get daysUntilTest {
    if (tests.isEmpty) return 0;
    final left = testIntervalDays - daysSinceTest;
    return left < 0 ? 0 : left;
  }
}
