import 'dart:async';

import 'package:ai_lingo/features/ai/models/dialogue.dart';
import 'package:ai_lingo/features/auth/data/auth_repository.dart';
import 'package:ai_lingo/features/auth/models/auth_user.dart';
import 'package:ai_lingo/features/learning/cubit/learning_cubit.dart';
import 'package:ai_lingo/features/learning/cubit/learning_state.dart';
import 'package:ai_lingo/features/learning/models/saved_word.dart';
import 'package:ai_lingo/features/learning/models/session_record.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeAuthRepository extends Fake implements AuthRepository {
  AuthUser? user;
  AuthUser? signedInUser;
  AuthUser? reloadedUser;
  Object? error;
  int resetCalls = 0;
  int verificationCalls = 0;
  int signOutCalls = 0;

  void failIfNeeded() {
    final e = error;
    if (e != null) throw e;
  }

  @override
  AuthUser? get currentUser => user;

  @override
  Future<AuthUser> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    failIfNeeded();
    return signedInUser!;
  }

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    failIfNeeded();
    return signedInUser!;
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    failIfNeeded();
    resetCalls++;
  }

  @override
  Future<void> sendEmailVerification() async {
    failIfNeeded();
    verificationCalls++;
  }

  @override
  Future<AuthUser?> reloadUser() async {
    failIfNeeded();
    return reloadedUser;
  }

  @override
  Future<void> signOut() async {
    failIfNeeded();
    signOutCalls++;
  }
}

class FakeLearning extends Fake implements LearningCubit {
  FakeLearning({LearningState initial = const LearningState()})
    : current = initial;

  LearningState current;
  final StreamController<LearningState> controller =
      StreamController<LearningState>.broadcast();
  final List<String> savedWordKeys = [];
  final List<SessionRecord> recordedSessions = [];

  @override
  LearningState get state => current;

  @override
  Stream<LearningState> get stream => controller.stream;

  void push(LearningState next) {
    current = next;
    controller.add(next);
  }

  @override
  bool isSaved(String word) {
    final key = word.trim().toLowerCase();
    return current.words.any((w) => w.key == key);
  }

  @override
  Future<void> saveWord(NewExpression expression, String scenarioTitle) async {
    if (isSaved(expression.word)) return;
    savedWordKeys.add(expression.word.toLowerCase());
    current = current.copyWith(
      words: [
        ...current.words,
        SavedWord(
          word: expression.word,
          definition: expression.definition,
          savedAt: 0,
        ),
      ],
    );
  }

  @override
  Future<void> recordSession(SessionRecord record) async {
    recordedSessions.add(record);
    push(current.copyWith(sessions: [...current.sessions, record]));
  }
}
