import 'package:ai_lingo/features/learning/cubit/learning_state.dart';
import 'package:ai_lingo/features/learning/models/saved_word.dart';
import 'package:ai_lingo/features/learning/models/session_record.dart';
import 'package:ai_lingo/features/learning/models/setup_profile.dart';
import 'package:ai_lingo/features/progress/models/progress_test.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/builders.dart';

void main() {
  group('SavedWord', () {
    test('key is trimmed and lower case', () {
      expect(savedWord('  Menu ').key, 'menu');
    });

    test('status goes new, learning, known', () {
      expect(savedWord('a').statusIndex, 0);
      expect(savedWord('a', reviews: 1).statusIndex, 1);
      expect(savedWord('a', mastery: SavedWord.knownMastery).statusIndex, 2);
    });

    test('isNew is false once the word is reviewed or known', () {
      expect(savedWord('a').isNew, isTrue);
      expect(savedWord('a', reviews: 1).isNew, isFalse);
      expect(savedWord('a', mastery: 3).isNew, isFalse);
    });

    test('JSON round trip keeps every field', () {
      final word = SavedWord(
        word: 'menu',
        definition: 'list of food',
        savedAt: 42,
        partOfSpeech: 'noun',
        example: 'Can I see the menu?',
        scenarioTitle: 'Cafe',
        mastery: 2,
        reviews: 4,
      );
      final copy = SavedWord.fromJSON(word.toJSON());
      expect(copy.toJSON(), word.toJSON());
    });

    test('fromJSON tolerates missing fields', () {
      final word = SavedWord.fromJSON({});
      expect(word.word, '');
      expect(word.mastery, 0);
      expect(word.reviews, 0);
    });
  });

  group('SetupProfile', () {
    test('fromJSON(null) returns the defaults', () {
      final p = SetupProfile.fromJSON(null);
      expect(p.completed, isFalse);
      expect(p.level, 'A2');
      expect(p.dailyMinutes, 10);
    });

    test('JSON round trip keeps lists and flags', () {
      const profile = SetupProfile(
        completed: true,
        level: 'B1',
        interests: ['Travel'],
        goals: ['Work'],
        dailyMinutes: 20,
        helpMode: 'challenge',
      );
      final copy = SetupProfile.fromJSON(profile.toJSON());
      expect(copy.completed, isTrue);
      expect(copy.level, 'B1');
      expect(copy.interests, ['Travel']);
      expect(copy.goals, ['Work']);
      expect(copy.dailyMinutes, 20);
      expect(copy.helpMode, 'challenge');
    });

    test('unknown help mode falls back to guided', () {
      expect(const SetupProfile(helpMode: 'weird').help.name, 'guided');
    });
  });

  group('SessionRecord', () {
    test('JSON round trip', () {
      final record = session(day: DateTime(2026, 12, 1), minutes: 7);
      expect(SessionRecord.fromJSON(record.toJSON()).toJSON(), record.toJSON());
    });
  });

  group('LearningState words', () {
    final state = LearningState(
      words: [
        savedWord('new', savedAt: 3),
        savedWord('learning', reviews: 2, mastery: 1, savedAt: 2),
        savedWord('known', mastery: 3, reviews: 5, savedAt: 1),
        savedWord('newer', savedAt: 4),
      ],
    );

    test('counts words by status', () {
      expect(state.newCount, 2);
      expect(state.learningCount, 1);
      expect(state.knownCount, 1);
    });

    test('review queue excludes known words, lowest mastery first', () {
      expect(state.reviewQueue.map((w) => w.word), [
        'new',
        'newer',
        'learning',
      ]);
    });
  });

  group('LearningState activity', () {
    final today = DateTime.now();
    DateTime ago(int days) =>
        DateTime(today.year, today.month, today.day - days);

    test('sums minutes per day and in total', () {
      final state = LearningState(
        sessions: [
          session(day: ago(0), minutes: 5),
          session(day: ago(0), minutes: 3),
          session(day: ago(2), minutes: 10),
        ],
      );
      expect(state.todayMinutes, 8);
      expect(state.totalMinutes, 18);
      expect(state.last7Minutes, hasLength(7));
      expect(state.last7Minutes.last, 8);
      expect(state.last7Minutes[4], 10);
      expect(state.activeDays7, 2);
    });

    test('streak counts consecutive days including today', () {
      final state = LearningState(
        sessions: [
          session(day: ago(0)),
          session(day: ago(1)),
          session(day: ago(2)),
          session(day: ago(4)),
        ],
      );
      expect(state.streak, 3);
    });

    test('streak survives when today has no session yet', () {
      final state = LearningState(
        sessions: [
          session(day: ago(1)),
          session(day: ago(2)),
        ],
      );
      expect(state.streak, 2);
    });

    test('streak is zero after a gap of two days', () {
      final state = LearningState(sessions: [session(day: ago(2))]);
      expect(state.streak, 0);
    });

    test('labels end with Today and have seven entries', () {
      const state = LearningState();
      expect(state.last7Labels, hasLength(7));
      expect(state.last7Labels.last, 'Today');
    });
  });

  group('LearningState progress test schedule', () {
    TestRecord test0({required int daysAgo}) {
      final now = DateTime.now();
      final day = DateTime(now.year, now.month, now.day - daysAgo, 12);
      return TestRecord(
        at: day.millisecondsSinceEpoch,
        level: 'A2',
        newLevel: 'A2',
        currentPercent: 70,
        nextPercent: 30,
        outcome: 'stay',
      );
    }

    test('first test becomes due after three sessions', () {
      final now = DateTime.now();
      final two = LearningState(
        sessions: [
          session(day: now),
          session(day: now),
        ],
      );
      final three = LearningState(
        sessions: [
          session(day: now),
          session(day: now),
          session(day: now),
        ],
      );
      expect(two.testDue, isFalse);
      expect(three.testDue, isTrue);
    });

    test('next test needs seven days and two new sessions', () {
      final now = DateTime.now();
      final sessions = [session(day: now), session(day: now)];

      expect(
        LearningState(tests: [test0(daysAgo: 3)], sessions: sessions).testDue,
        isFalse,
      );
      expect(
        LearningState(tests: [test0(daysAgo: 8)], sessions: const []).testDue,
        isFalse,
      );
      expect(
        LearningState(tests: [test0(daysAgo: 8)], sessions: sessions).testDue,
        isTrue,
      );
    });

    test('daysUntilTest never goes below zero', () {
      expect(LearningState(tests: [test0(daysAgo: 30)]).daysUntilTest, 0);
      expect(LearningState(tests: [test0(daysAgo: 2)]).daysUntilTest, 5);
    });
  });
}
