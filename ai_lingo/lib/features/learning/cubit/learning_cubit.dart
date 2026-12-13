import 'dart:async';
import 'package:ai_lingo/core/routing/routes.dart';
import 'package:ai_lingo/core/storage/local_store.dart';
import 'package:ai_lingo/features/ai/models/dialogue.dart';
import 'package:ai_lingo/features/grammar/models/grammar_lesson.dart';
import 'package:ai_lingo/features/grammar/models/grammar_topic.dart';
import 'package:ai_lingo/features/auth/cubit/auth_cubit.dart';
import 'package:ai_lingo/features/auth/cubit/auth_state.dart';
import 'package:ai_lingo/features/learning/cubit/learning_state.dart';
import 'package:ai_lingo/features/learning/data/profile_remote_source.dart';
import 'package:ai_lingo/features/learning/models/saved_word.dart';
import 'package:ai_lingo/features/progress/models/progress_test.dart';
import 'package:ai_lingo/features/learning/models/session_record.dart';
import 'package:ai_lingo/features/learning/models/setup_profile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LearningCubit extends Cubit<LearningState> {
  final LocalStore store;
  final AuthCubit auth;
  final ProfileRemoteSource remote = ProfileRemoteSource();
  StreamSubscription<AuthState>? subscription;

  LearningCubit(this.store, this.auth) : super(const LearningState()) {
    load();
    subscription = auth.stream.listen(onAuthChanged);
  }

  String? get uid => auth.currentUser?.uid;

  String keyFor(String id, String part) => 'u:$id:$part';

  Future<String> resolveRoute() async {
    load();
    final id = uid;
    if (!state.profile.completed && id != null) {
      final saved = await remote.fetch(id);
      if (saved != null && saved.completed) {
        emit(state.copyWith(profile: saved));
        await store.write(keyFor(id, 'profile'), saved.toJSON());
      }
    } else if (id != null) {
      unawaited(remote.save(id, state.profile));
    }
    return state.profile.completed ? Routes.home : Routes.setup;
  }

  void onAuthChanged(AuthState authState) => load();

  void load() {
    final id = uid;
    if (id == null) {
      if (state.uid != null) emit(const LearningState());
      return;
    }
    if (id == state.uid) return;
    emit(
      LearningState(
        uid: id,
        profile: SetupProfile.fromJSON(store.readMap(keyFor(id, 'profile'))),
        words: store
            .readList(keyFor(id, 'words'))
            .map(SavedWord.fromJSON)
            .toList(),
        sessions: store
            .readList(keyFor(id, 'sessions'))
            .map(SessionRecord.fromJSON)
            .toList(),
        tests: store
            .readList(keyFor(id, 'tests'))
            .map(TestRecord.fromJSON)
            .toList(),
        grammar: {
          for (final entry
              in (store.readMap(keyFor(id, 'grammar')) ?? {}).entries)
            entry.key: (entry.value as num?)?.toInt() ?? 0,
        },
      ),
    );
  }

  Future<void> saveProfile(SetupProfile profile) async {
    final id = uid;
    if (id == null) return;
    emit(state.copyWith(profile: profile));
    await store.write(keyFor(id, 'profile'), profile.toJSON());
    unawaited(remote.save(id, profile));
  }

  bool isSaved(String word) {
    final key = word.trim().toLowerCase();
    return state.words.any((w) => w.key == key);
  }

  Future<void> saveWord(NewExpression expression, String scenarioTitle) async {
    final id = uid;
    if (id == null || isSaved(expression.word)) return;
    final word = SavedWord(
      word: expression.word,
      definition: expression.definition,
      savedAt: DateTime.now().millisecondsSinceEpoch,
      partOfSpeech: expression.partOfSpeech,
      example: expression.example,
      scenarioTitle: scenarioTitle,
    );
    await updateWords([...state.words, word]);
  }

  Future<void> updateWords(List<SavedWord> words) async {
    final id = uid;
    if (id == null) return;
    emit(state.copyWith(words: words));
    await store.write(
      keyFor(id, 'words'),
      words.map((w) => w.toJSON()).toList(),
    );
  }

  Future<void> savePhrase(
    String phrase,
    String meaning,
    String scenarioTitle,
  ) async {
    if (uid == null || isSaved(phrase)) return;
    final word = SavedWord(
      word: phrase,
      definition: meaning,
      savedAt: DateTime.now().millisecondsSinceEpoch,
      scenarioTitle: scenarioTitle,
    );
    await updateWords([...state.words, word]);
  }

  Future<void> removeWord(String word) async {
    final key = word.trim().toLowerCase();
    await updateWords(state.words.where((w) => w.key != key).toList());
  }

  List<GrammarTopic> cachedTopics() {
    final id = uid;
    if (id == null) return [];
    final prefix = keyFor(id, 'lesson:');
    final topics = <GrammarTopic>[];
    for (final key in store.keys.where((k) => k.startsWith(prefix))) {
      final topic = GrammarTopic.byId(key.split(':').last);
      if (topic != null) topics.add(topic);
    }
    return topics;
  }

  Future<void> reviewResult(String word, bool correct) async {
    final key = word.trim().toLowerCase();
    final words = state.words.map((w) {
      if (w.key != key) return w;
      final mastery = correct
          ? w.mastery + 1
          : (w.mastery > 0 ? w.mastery - 1 : 0);
      return w.copyWith(mastery: mastery, reviews: w.reviews + 1);
    }).toList();
    await updateWords(words);
  }

  Future<void> markKnown(String word) async {
    final key = word.trim().toLowerCase();
    final words = state.words.map((w) {
      if (w.key != key) return w;
      return w.copyWith(
        mastery: SavedWord.knownMastery,
        reviews: w.reviews + 1,
      );
    }).toList();
    await updateWords(words);
  }

  GrammarLesson? cachedLesson(String topicId, String level) {
    final id = uid;
    if (id == null) return null;
    return GrammarLesson.fromJSON(
      store.readMap(keyFor(id, 'lesson:$level:$topicId')),
    );
  }

  Future<void> cacheLesson(
    String topicId,
    String level,
    GrammarLesson lesson,
  ) async {
    final id = uid;
    if (id == null) return;
    await store.write(keyFor(id, 'lesson:$level:$topicId'), lesson.toJSON());
  }

  Future<void> recordGrammar(String topicId, int percent) async {
    final id = uid;
    if (id == null) return;
    final best = state.grammar[topicId] ?? 0;
    final grammar = {
      ...state.grammar,
      topicId: percent > best ? percent : best,
    };
    emit(state.copyWith(grammar: grammar));
    await store.write(keyFor(id, 'grammar'), grammar);
  }

  Future<void> recordTest(TestRecord record) async {
    final id = uid;
    if (id == null) return;
    final tests = [...state.tests, record];
    emit(state.copyWith(tests: tests));
    await store.write(
      keyFor(id, 'tests'),
      tests.map((t) => t.toJSON()).toList(),
    );
  }

  Future<void> changeLevel(String level) {
    return saveProfile(state.profile.copyWith(level: level, levelSummary: ''));
  }

  Future<void> recordSession(SessionRecord record) async {
    final id = uid;
    if (id == null) return;
    final sessions = [...state.sessions, record];
    emit(state.copyWith(sessions: sessions));
    await store.write(
      keyFor(id, 'sessions'),
      sessions.map((s) => s.toJSON()).toList(),
    );
  }

  @override
  Future<void> close() {
    subscription?.cancel();
    return super.close();
  }
}
