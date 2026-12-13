# AI-Lingo — Automated Testing

## 1. Result of the last run

| Item | Value |
|---|---|
| Command | `flutter test --reporter expanded` (from `ai_lingo/`) |
| Date | 13 December 2026 |
| Platform | Windows, Flutter stable |
| Tests passed | **154** |
| Tests failed | **0** |
| Tests skipped | **1** (`known_issues_test.dart`, BUG-03, skipped on purpose until the bug was fixed) |
| Output | `All tests passed!` |
| `flutter analyze` | 1 info-level lint (`curly_braces_in_flow_control_structures`, `gemini_ai_service.dart:134`), no warnings or errors |

The run was made before the fixes of BUG-02 to BUG-05. After BUG-03 is fixed the `skip` is removed, so the expected result is 155 passed and 0 skipped. Update this table after the next run.

## 2. Test files

### 3.1 Automated test cases (summary)
155 tests in 12 files (parameterised cases such as the e-mail list run once per value). All use a fake AI service and fake repositories, so no network or Firebase is needed.

| File | What it checks | Requirement |
|---|---|---|
| `core/validators_test.dart` | Name, e-mail, new password (8+ characters, letters and digits) and existing password rules | FR-01 |
| `auth/auth_failure_test.dart` | Firebase error code to message mapping; no account enumeration | FR-16 |
| `auth/auth_cubit_test.dart` | Sign in, sign up, reset, verify, sign out: loading, success and error states | FR-01 |
| `ai/models_test.dart` | Parsing of AI JSON (`ChatTurn`, `Dialogue`, `Scenario`, `QuizQuestion`, `ReplyFeedback`); limits on new words; invalid data rejected; question plans per mode | FR-02, FR-04, FR-05, FR-06, FR-09 |
| `conversation/conversation_cubit_test.dart` | Chat start, reply, error recovery, turn limit, new and asked words, word cards, save word, finish and session record | FR-05, FR-08, FR-09, FR-10, FR-11, FR-16 |
| `practice/scenarios_cubit_test.dart` | Request built from profile, defaults, avoid list (20), filtering finished chats, refresh after 6 h and after the last chat | FR-03 |
| `quiz/quiz_cubit_test.dart` | Quiz flow with and without feedback, answer lock, retry, errors, score | FR-12 |
| `progress/progress_result_test.dart` | Promote / stay / review rules, weak areas, top level, empty answers | FR-13 |
| `learning/learning_models_test.dart` | Word status, review queue order, JSON round trips, minutes per day, streak, progress-test schedule | FR-11, FR-12, FR-13 |
| `setup/setup_cubit_test.dart` | Draft handling: toggles, level, minutes, help mode, `toProfile` | FR-01 |
| `grammar/grammar_models_test.dart` | Topic list integrity, lesson parsing and cleaning | FR-14 |
| `known_issues_test.dart` | BUG-03 (skipped until fixed) | NFR-06 |


### 2.1 Setup
The tests are in `ai_lingo/test/`. The `dev_dependencies` in `pubspec.yaml` include `flutter_test` and `bloc_test`. Run `flutter pub get` once, then the commands in section 3.

### 2.2 Design of the tests
- `FakeAiService` replaces Gemini, so tests run offline and instantly; each test sets the exact answer or error the AI returns.
- `FakeAuthRepository` and `FakeLearning` replace Firebase Auth and the learning store.
- `builders.dart` creates valid chat turns, scenarios, questions and sessions, so each test shows only what matters to it.
- Tests are written in the style of the project: no comments, short names that state the rule.

### 2.3 What is covered
Validators, authentication states, every JSON model that receives AI output, the whole conversation cubit, scenario selection, the quiz flow, the promotion rules of the progress test, streak and schedule calculations, and the setup draft.

### 2.4 What is not covered, and why
| Area | Reason | Suggested change |
|---|---|---|
| `LearningCubit`, `LocalStore` | `LocalStore` has a private constructor and needs Hive and secure storage; `LearningCubit` creates `ProfileRemoteSource` (Firestore) in a field | Pass `ProfileRemoteSource` into the constructor and give `LocalStore` an interface; then add the tests for save, load per user, remove and review |
| `GeminiAiService` | Creates `FirebaseAI` in a field, and `askGemini` builds the model inline | Inject the model or a small `generate(prompt, schema)` function |
| `AiPrompts` | Not reviewed in this pass | Add tests that the level, known words and limits appear in the prompt |
| Screens | Need `ScreenUtil` and Cubit providers | Add widget tests for Sign in, Sign up and Conversation (validation messages, disabled send button) |
| `SpeechService` | Platform plugin | Manual only |

### 2.5 Continuous integration (proposed)
GitHub Actions on every pull request: `flutter pub get`, `flutter analyze`, `flutter test`. 

---

## 3. How to run
```
cd ai_lingo
flutter pub get
flutter analyze
flutter test --reporter expanded
flutter test --coverage
```
