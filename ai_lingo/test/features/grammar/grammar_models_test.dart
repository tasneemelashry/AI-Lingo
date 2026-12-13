import 'package:ai_lingo/features/grammar/models/grammar_lesson.dart';
import 'package:ai_lingo/features/grammar/models/grammar_topic.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GrammarTopic', () {
    test('ids are unique', () {
      final ids = GrammarTopic.all.map((t) => t.id).toList();
      expect(ids.toSet(), hasLength(ids.length));
    });

    test('every level has at least one topic and ids start with the level', () {
      for (final level in GrammarTopic.levels) {
        final topics = GrammarTopic.forLevel(level);
        expect(topics, isNotEmpty, reason: level);
        for (final topic in topics) {
          expect(
            topic.id.startsWith(level.toLowerCase()),
            isTrue,
            reason: topic.id,
          );
        }
      }
    });

    test('byId finds a topic or returns null', () {
      expect(GrammarTopic.byId('a1-be')?.title, 'Verb to be');
      expect(GrammarTopic.byId('nope'), isNull);
    });
  });

  group('GrammarLesson.fromJSON', () {
    final valid = {
      'rule': 'Use is with he, she, it.',
      'form': 'subject + is',
      'points': ['Short form: she is -> she is', ' '],
      'examples': [
        {'sentence': 'She is happy.', 'note': 'singular'},
        {'sentence': '  ', 'note': 'dropped'},
      ],
      'mistakes': [
        {
          'wrong': 'She are happy.',
          'right': 'She is happy.',
          'why': 'agreement',
        },
        {'wrong': '', 'right': 'x'},
      ],
    };

    test('returns null for null, missing rule or no examples', () {
      expect(GrammarLesson.fromJSON(null), isNull);
      expect(GrammarLesson.fromJSON({...valid, 'rule': ' '}), isNull);
      expect(GrammarLesson.fromJSON({...valid, 'examples': []}), isNull);
    });

    test('drops blank points, examples and incomplete mistakes', () {
      final lesson = GrammarLesson.fromJSON(valid)!;
      expect(lesson.points, hasLength(1));
      expect(lesson.examples.map((e) => e.sentence), ['She is happy.']);
      expect(lesson.mistakes, hasLength(1));
    });

    test('JSON round trip keeps the lesson', () {
      final lesson = GrammarLesson.fromJSON(valid)!;
      final copy = GrammarLesson.fromJSON(lesson.toJSON())!;
      expect(copy.toJSON(), lesson.toJSON());
    });
  });
}
