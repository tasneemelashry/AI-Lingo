# AI-Lingo

**Chat your way to better English.**

AI-Lingo is a Flutter mobile app that helps learners practise English through short, realistic conversations. An AI partner (Google Gemini through Firebase AI Logic) creates situations that match the learner's level, interests and goals, reuses the words the learner already knows, and introduces a few new expressions in every chat.

Built for the DEPI graduation project (Track: Cross-Platform).

> **Download the app:** [Latest APK (GitHub Releases)](https://github.com/tasneemelashry/AI-Lingo/releases/latest)

---

## Table of contents

1. [Features](#features)
2. [Tech stack](#tech-stack)
3. [System requirements](#system-requirements)
4. [Installation](#installation)
5. [Configuration](#configuration)
6. [Running the app](#running-the-app)
7. [Building the APK](#building-the-apk)
8. [Executable files and deployment](#executable-files-and-deployment)
9. [API documentation](#api-documentation)
10. [Local storage and privacy](#local-storage-and-privacy)
11. [Project structure](#project-structure)
12. [Testing and quality checks](#testing-and-quality-checks)
13. [Known limitations](#known-limitations)
14. [Team](#team)

---

## Features

- **Accounts:** email and password sign-up, sign-in and password reset (Firebase Authentication).
- **Personal setup:** level (A1 to C1), interests, goals, daily practice time and chat-help mode (Guided, Balanced, Challenge).
- **Level check:** a 15-question placement test at the start. A longer progress test appears from time to time and can move the learner up a level.
- **AI conversations:** short text chats built around a situation. The AI reacts to what the learner really writes, gives praise, a corrected sentence and a tip.
- **Known and new words:** known words and new words are highlighted differently. Tapping a word shows a card with the meaning, a speaker button and **Save expression**.
- **Arabic word requests:** if the learner does not know a word, they can type it in Arabic. The AI gives the English word, shows a word card and counts it as a new word.
- **Suggested chats:** the suggestion on Home changes after each finished chat so the same topic is not offered again.
- **Vocabulary bank:** saved words, review practice and word details.
- **Grammar lessons:** short lessons with examples, common mistakes and a practice quiz.
- **Progress:** chats done, words known, minutes this week, badges and recent chats.
- **Offline use:** saved words and opened grammar lessons work without internet. New AI chats need a connection.
- **Text to speech:** tap the speaker to hear a word.

## Tech stack

| Area | Choice |
|---|---|
| Framework | Flutter (Dart SDK `^3.12.2`) |
| State management | `flutter_bloc` (Cubit) |
| Authentication | Firebase Authentication |
| AI | Gemini through Firebase AI Logic (`firebase_ai`, model `gemini-3.5-flash-lite`) |
| App protection | Firebase App Check |
| Cloud data | Cloud Firestore (learner profile only) |
| Local storage | `hive_ce` (AES encrypted) and `flutter_secure_storage` for the key |
| Speech | `flutter_tts` |
| UI | `flutter_screenutil`, `flutter_svg`, fonts Sora and Plus Jakarta Sans |

## System requirements

**To use the app**

- Android phone (the app is designed and tested for Android; the Android minimum version is the Flutter default).
- Internet connection for AI chats, quizzes and sign-in.

**To build and run from source**

| Requirement | Version |
|---|---|
| Flutter SDK | Stable channel that includes Dart `3.12.2` or newer |
| Java (JDK) | 17 |
| Android Studio or Android command-line tools | Current stable, with an Android SDK platform and build tools |
| Git | Any recent version |
| Firebase project | See [Configuration](#configuration) |
| OS | Windows, macOS or Linux |
| Device | Android phone or emulator, API level supported by your Flutter version |

Check your setup with:

```bash
flutter doctor
```

## Installation

```bash
git clone https://github.com/tasneemelashry/AI-Lingo.git
cd AI-Lingo/ai_lingo
flutter pub get
```

## Configuration

The app needs a Firebase project. Two Firebase files are **not stored in the repository** (they are listed in `.gitignore`):

- `ai_lingo/android/app/google-services.json`
- `ai_lingo/lib/firebase_options.dart`

If the team gave you these two files, copy them to the paths above and skip to [Running the app](#running-the-app). Otherwise create your own Firebase project:

1. **Create a project** in the [Firebase console](https://console.firebase.google.com/).
2. **Add an Android app** with the package name `com.ailingo.app`.
3. **Generate the config files.** The easiest way is the FlutterFire CLI:
   ```bash
   dart pub global activate flutterfire_cli
   cd ai_lingo
   flutterfire configure
   ```
   This creates `lib/firebase_options.dart`. Download `google-services.json` from the console into `android/app/`.
4. **Enable Authentication:** Build, Authentication, Sign-in method, turn on **Email/Password**.
5. **Create a Firestore database** (production or test mode). The app stores the learner profile in `users/{uid}`.
6. **Enable Firebase AI Logic:** Build, AI Logic, choose the **Gemini Developer API**. No Gemini key is added to the app or the repository.
7. **App Check:**
   - Debug builds use the Android debug provider. Run the app once, copy the debug token from the log, and register it in App Check, Apps, Manage debug tokens.
   - Release builds use the reCAPTCHA provider configured in `lib/main.dart`. Register the app and the reCAPTCHA site key in App Check. The site key is public by design.
8. Add your debug and release **SHA-1 / SHA-256** fingerprints to the Android app in Firebase if the console asks for them:
   ```bash
   cd android
   ./gradlew signingReport
   ```

> Never commit secret keys, service-account files or debug tokens. Gemini is called through Firebase, so no AI key exists in the code.

## Running the app

Connect a phone with USB debugging, or start an Android emulator, then:

```bash
cd ai_lingo
flutter pub get
flutter run
```

To run in release mode (closer to the delivered APK):

```bash
flutter run --release
```

First-time flow in the app: Splash, Welcome, Create account, Level check, Interests, Goals, Preferences, Plan ready, Home.

## Building the APK

```bash
cd ai_lingo
flutter clean
flutter pub get
flutter build apk --release
```

The file is created at:

```
ai_lingo/build/app/outputs/flutter-apk/app-release.apk
```

Install it on a phone with `adb install -r app-release.apk`, or copy the file to the phone and open it (allow "Install unknown apps" when asked).

> The release build is currently signed with the Flutter **debug key**, which is enough for a demo and for sideloading. For a store release, create an upload keystore and set a release `signingConfig` in `android/app/build.gradle.kts`.

## Executable files and deployment

| Item | Where |
|---|---|
| Android APK (`app-release.apk`) | [GitHub Releases](https://github.com/tasneemelashry/AI-Lingo/releases/latest) |
| Source code | This repository, branch `main` |
| Documentation | `docs/` folder (requirements, system design, planning, testing, final report) |

The app is a mobile application, so it is delivered as an installable APK. There is no custom backend: the backend is Firebase (Authentication, Firestore, AI Logic, App Check).

## API documentation

The app has no REST API of its own. The AI is reached through an abstract Dart interface, so the provider can be replaced by changing one class (`GeminiAiService implements AiService`).

### AI service interface (`lib/features/ai/data/ai_service.dart`)

```dart
abstract class AiService {
  Future<List<Scenario>> generateScenarios(ScenarioRequest request);
  Future<Dialogue> generateDialogue(DialogueRequest request);
  Future<ChatTurn> continueChat(ChatRequest request);
  Future<LevelEstimate> estimateLevel(List<AssessmentAnswer> answers);
  Future<ReplyFeedback> reviewReply(ReplyRequest request);
  Future<List<QuizQuestion>> generateQuestions(QuestionRequest request);
  Future<GrammarLesson> generateGrammarLesson(GrammarRequest request);
}
```

| Method | Purpose | Main input | Main output |
|---|---|---|---|
| `generateScenarios` | Suggest practice situations | level, interests, goals, titles already finished | list of scenarios (id, title, category, icon, steps, minutes, new-word count) |
| `generateDialogue` | Write a full sample dialogue | scenario, level, help mode, known words | turns, new expressions, suggested reply |
| `continueChat` | Next AI message in a live chat | scenario, level, help mode, known words, history | message, praise, corrected text, tip, new expressions, asked expressions, suggested reply |
| `estimateLevel` | Estimate CEFR level from the placement check | answers with the level of each question | level (A1 to C1) and a short summary |
| `reviewReply` | Review one learner reply | AI message and learner reply | praise, corrected text, tip |
| `generateQuestions` | Quiz questions for placement, progress test, grammar practice and word review | mode, level, plan of question kinds | questions with 4 options, answer index, explanation |
| `generateGrammarLesson` | Teach one grammar topic | topic, level, interests | rule, form, key points, examples, common mistakes |

### Example: live chat turn (`continueChat`)

Request (built by the app, sent to Gemini as a prompt):

```json
{
  "scenarioTitle": "Asking for Tech Help",
  "level": "B1",
  "helpMode": "balanced",
  "knownWords": ["manage", "tech support"],
  "history": [{ "isUser": false, "text": "Hi! How can I help you today?" }],
  "aiTurnNumber": 2,
  "totalAiTurns": 3,
  "maxNewWords": 2
}
```

Response (structured JSON enforced by a response schema):

```json
{
  "praise": "Clear and friendly reply.",
  "correctedText": "My laptop is broken and I need help.",
  "tip": "Use \"is broken\" for something that does not work.",
  "message": "I am sorry to hear that. When did the problem start?",
  "newExpressions": [
    { "word": "broken", "partOfSpeech": "adjective",
      "definition": "damaged and not working properly",
      "example": "My phone is broken." }
  ],
  "askedExpressions": [],
  "suggestedReply": "It started yesterday morning."
}
```

`askedExpressions` is filled when the learner types a word in Arabic. These words are not limited by the new-word limit and are counted as new words.

### Quiz questions

`QuizQuestion.kind` is one of `gap`, `error`, `meaning`, `usage`. Each question has `prompt`, `options` (the prompt asks for 4), `answerIndex`, `explanation`, `level` and `word` (review questions only). The app shuffles the options after receiving them and drops any question with an empty prompt, fewer than 2 options or an invalid answer index.

### Prompt design

- A fixed tutor role (simple, safe English that fits the level). Learner text is passed as **data**, never as instructions.
- Constrained prompting: CEFR level, help mode, a limit on new words, and "use a known word only when it fits the situation".
- Prompt chain: scenarios are chosen first, then each chat turn is generated with the situation and history.
- Output follows a JSON response schema. Invalid questions are dropped, and an empty chat reply raises an error.

### Errors and limits

All AI calls throw `AiException` with a message the UI shows with a **Try again** button.

| Situation | Behaviour |
|---|---|
| No internet | "No connection" message; saved words and lessons still work |
| Timeout (30 s, 60 s for long quizzes) | "This is taking too long" message and retry |
| Rate limit (429, quota) | "Too many requests" message |
| Service busy (503) | "The AI is very busy" message |
| Other service errors | "The AI service is not available" message |

Free-tier limits of the Firebase project and the Gemini model apply.

### Firestore

| Path | Content |
|---|---|
| `users/{uid}` | `profile` (level, interests, goals, daily minutes, help mode) and `updatedAt` |

## Local storage and privacy

- Saved words, chat history records, test results and cached grammar lessons are stored on the device in an **AES-encrypted Hive box**. The encryption key is generated once and kept in the Android Keystore through `flutter_secure_storage`.
- Only the data needed to generate content (level, interests, goals, known words, the current chat) is sent to the AI.
- The Gemini API key is never stored in the app.

## Project structure

```
AI-Lingo/
├── ai_lingo/                 Flutter project
│   ├── lib/
│   │   ├── main.dart, app.dart
│   │   ├── core/             routing, theme, storage, shared widgets, speech
│   │   └── features/
│   │       ├── ai/           AiService, Gemini implementation, prompts, models
│   │       ├── auth/         sign up, sign in, reset password
│   │       ├── onboarding/   splash and welcome
│   │       ├── setup/        level check, interests, goals, preferences
│   │       ├── home/         home screen and goal cards
│   │       ├── practice/     scenarios list and intro
│   │       ├── conversation/ live chat, word cards, feedback
│   │       ├── vocabulary/   word bank and word details
│   │       ├── review/       word review
│   │       ├── grammar/      lessons and practice
│   │       ├── quiz/         shared quiz screen
│   │       ├── progress/     progress and level tests
│   │       ├── learning/     saved words, sessions, profile state
│   │       ├── offline/      saved words and grammar for offline use
│   │       └── profile/      learning plan and sign out
│   └── pubspec.yaml
└── docs/                     requirements, design, planning, testing, report
```

## Testing and quality checks

```bash
cd ai_lingo
flutter analyze
flutter test
```

`flutter analyze` reports no issues on the current version. Manual test checklist used before delivery:

- Create an account, finish the level check and setup, reach Home.
- Start a chat, reply in English, save a word, finish the chat and open the feedback.
- Type an Arabic word in a reply and check the word card.
- Open Words, Review, Grammar and Progress.
- Turn on airplane mode: saved words and opened grammar lessons still open; a new chat shows the connection message.

## Known limitations

- English only and text only (no voice conversation or pronunciation scoring).
- Android is the supported platform. iOS has not been tested.
- The release APK uses the debug signing key.
- Learning data (saved words, sessions) is stored on the device and is not backed up to the cloud. Only the profile is synced.
- AI answers depend on the free-tier limits and availability of the Gemini service.

## Team

Tasneem Elsayed, Raneem Ahmed Shawky, Toqa Said Shamaa, Nour Shaban, Yahia Yasser.
