class GrammarTopic {
  final String id;
  final String level;
  final String title;
  final String summary;

  const GrammarTopic(this.id, this.level, this.title, this.summary);

  static const List<String> levels = ['A1', 'A2', 'B1', 'B2', 'C1'];

  static const List<GrammarTopic> all = [
    GrammarTopic('a1-be', 'A1', 'Verb to be', 'am, is, are'),
    GrammarTopic(
      'a1-present-simple',
      'A1',
      'Present simple',
      'Daily habits and facts',
    ),
    GrammarTopic('a1-articles', 'A1', 'Articles', 'a, an and the'),
    GrammarTopic('a1-plurals', 'A1', 'Plural nouns', 'One book, two books'),
    GrammarTopic(
      'a1-demonstratives',
      'A1',
      'This, that, these, those',
      'Pointing at things',
    ),
    GrammarTopic(
      'a1-there-is',
      'A1',
      'There is and there are',
      'Saying what exists',
    ),
    GrammarTopic('a2-past-simple', 'A2', 'Past simple', 'Finished actions'),
    GrammarTopic(
      'a2-present-continuous',
      'A2',
      'Present continuous',
      'Happening now',
    ),
    GrammarTopic(
      'a2-comparatives',
      'A2',
      'Comparatives and superlatives',
      'bigger, the biggest',
    ),
    GrammarTopic(
      'a2-quantifiers',
      'A2',
      'Countable and uncountable',
      'some, any, much, many',
    ),
    GrammarTopic(
      'a2-going-to',
      'A2',
      'Future with going to',
      'Plans and predictions',
    ),
    GrammarTopic(
      'a2-can',
      'A2',
      'Can, can’t and could',
      'Ability and permission',
    ),
    GrammarTopic(
      'b1-present-perfect',
      'B1',
      'Present perfect',
      'Experience and results',
    ),
    GrammarTopic(
      'b1-past-continuous',
      'B1',
      'Past continuous and past simple',
      'Background and events',
    ),
    GrammarTopic(
      'b1-first-conditional',
      'B1',
      'First conditional',
      'Real future possibilities',
    ),
    GrammarTopic(
      'b1-modals',
      'B1',
      'Must, have to and should',
      'Obligation and advice',
    ),
    GrammarTopic(
      'b1-gerunds',
      'B1',
      'Gerunds and infinitives',
      'enjoy doing, want to do',
    ),
    GrammarTopic('b1-passive', 'B1', 'Passive voice', 'Focus on the action'),
    GrammarTopic(
      'b2-conditionals',
      'B2',
      'Second and third conditionals',
      'Unreal situations',
    ),
    GrammarTopic(
      'b2-reported',
      'B2',
      'Reported speech',
      'Telling what someone said',
    ),
    GrammarTopic(
      'b2-relative',
      'B2',
      'Relative clauses',
      'who, which, that, whose',
    ),
    GrammarTopic(
      'b2-past-perfect',
      'B2',
      'Past perfect',
      'Before another past event',
    ),
    GrammarTopic('b2-used-to', 'B2', 'Used to and would', 'Past habits'),
    GrammarTopic('b2-wish', 'B2', 'Wish and if only', 'Regrets and wishes'),
    GrammarTopic(
      'c1-mixed',
      'C1',
      'Mixed conditionals',
      'Past causes, present results',
    ),
    GrammarTopic(
      'c1-inversion',
      'C1',
      'Inversion for emphasis',
      'Never have I seen',
    ),
    GrammarTopic(
      'c1-causative',
      'C1',
      'Causatives and advanced passives',
      'have it done',
    ),
    GrammarTopic('c1-cleft', 'C1', 'Cleft sentences', 'What I need is…'),
    GrammarTopic(
      'c1-participle',
      'C1',
      'Participle clauses',
      'Having finished, he left',
    ),
    GrammarTopic(
      'c1-subjunctive',
      'C1',
      'Formal structures',
      'It is essential that he be',
    ),
  ];

  static List<GrammarTopic> forLevel(String level) {
    return all.where((topic) => topic.level == level).toList();
  }

  static GrammarTopic? byId(String id) {
    for (final topic in all) {
      if (topic.id == id) return topic;
    }
    return null;
  }
}
