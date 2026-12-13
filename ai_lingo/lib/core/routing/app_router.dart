import 'package:ai_lingo/core/routing/routes.dart';
import 'package:ai_lingo/core/routing/tab_navigation.dart';
import 'package:ai_lingo/features/auth/screens/check_email_screen.dart';
import 'package:ai_lingo/features/auth/screens/forgot_password_screen.dart';
import 'package:ai_lingo/features/auth/screens/login_screen.dart';
import 'package:ai_lingo/features/auth/screens/sign_up_screen.dart';
import 'package:ai_lingo/features/ai/data/ai_service.dart';
import 'package:ai_lingo/features/ai/models/scenario.dart';
import 'package:ai_lingo/features/conversation/cubit/conversation_cubit.dart';
import 'package:ai_lingo/features/conversation/models/chat_summary.dart';
import 'package:ai_lingo/features/conversation/screens/conversation_complete_screen.dart';
import 'package:ai_lingo/features/conversation/screens/conversation_screen.dart';
import 'package:ai_lingo/features/conversation/screens/feedback_screen.dart';
import 'package:ai_lingo/features/home/screens/home_screen.dart';
import 'package:ai_lingo/features/onboarding/screens/splash_screen.dart';
import 'package:ai_lingo/features/onboarding/screens/welcome_screen.dart';
import 'package:ai_lingo/features/offline/screens/saved_offline_screen.dart';
import 'package:ai_lingo/features/practice/screens/no_connection_screen.dart';
import 'package:ai_lingo/features/profile/screens/profile_screen.dart';
import 'package:ai_lingo/features/progress/screens/progress_screen.dart';
import 'package:ai_lingo/features/practice/screens/practice_screen.dart';
import 'package:ai_lingo/features/practice/screens/scenario_intro_screen.dart';
import 'package:ai_lingo/features/setup/screens/plan_ready_screen.dart';
import 'package:ai_lingo/features/review/screens/review_words_screen.dart';
import 'package:ai_lingo/features/learning/cubit/learning_cubit.dart';
import 'package:ai_lingo/features/learning/models/saved_word.dart';
import 'package:ai_lingo/features/ai/models/quiz_question.dart';
import 'package:ai_lingo/features/grammar/models/grammar_topic.dart';
import 'package:ai_lingo/features/grammar/screens/grammar_lesson_screen.dart';
import 'package:ai_lingo/features/grammar/screens/grammar_screen.dart';
import 'package:ai_lingo/features/progress/models/progress_test.dart';
import 'package:ai_lingo/features/progress/screens/progress_result_screen.dart';
import 'package:ai_lingo/features/progress/screens/progress_test_screen.dart';
import 'package:ai_lingo/features/quiz/cubit/quiz_cubit.dart';
import 'package:ai_lingo/features/quiz/screens/quiz_screen.dart';
import 'package:ai_lingo/features/setup/cubit/setup_cubit.dart';
import 'package:ai_lingo/features/setup/screens/goals_screen.dart';
import 'package:ai_lingo/features/setup/screens/interests_screen.dart';
import 'package:ai_lingo/features/setup/screens/level_check_screen.dart';
import 'package:ai_lingo/features/setup/screens/level_result_screen.dart';
import 'package:ai_lingo/features/setup/screens/preferences_screen.dart';
import 'package:ai_lingo/features/setup/screens/setup_screen.dart';
import 'package:ai_lingo/features/vocabulary/screens/vocabulary_screen.dart';
import 'package:ai_lingo/features/vocabulary/screens/word_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

abstract final class AppRouter {
  static Route<void> onGenerateRoute(RouteSettings settings) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (context) => screenFor(settings),
    );
  }

  static Widget screenFor(RouteSettings settings) {
    switch (settings.name) {
      case Routes.splash:
        return const SplashScreen();
      case Routes.welcome:
        return const WelcomeScreen();
      case Routes.login:
        return const LoginScreen();
      case Routes.signUp:
        return const SignUpScreen();
      case Routes.forgotPassword:
        return const ForgotPasswordScreen();
      case Routes.checkEmail:
        return CheckEmailScreen(args: settings.arguments as CheckEmailArgs);
      case Routes.setup:
        return const SetupScreen();
      case Routes.levelCheck:
        return BlocProvider(
          create: (context) =>
              QuizCubit(context.read<AiService>(), showFeedback: false)..start(
                QuestionRequest(
                  mode: QuizMode.placement,
                  level: context.read<SetupCubit>().state.level,
                  count: 15,
                  interests: context.read<SetupCubit>().state.interests,
                ),
              ),
          child: const LevelCheckScreen(),
        );
      case Routes.levelResult:
        return LevelResultScreen(args: settings.arguments as LevelResultArgs);
      case Routes.interests:
        return const InterestsScreen();
      case Routes.goals:
        return const GoalsScreen();
      case Routes.preferences:
        return const PreferencesScreen();
      case Routes.quiz:
        final words = settings.arguments as List<SavedWord>;
        return BlocProvider(
          create: (context) =>
              QuizCubit(context.read<AiService>(), showFeedback: true)..start(
                QuestionRequest(
                  mode: QuizMode.review,
                  level: context.read<LearningCubit>().state.profile.level,
                  count: words.length,
                  words: [
                    for (final w in words) QuizWord(w.word, w.definition),
                  ],
                  interests: context
                      .read<LearningCubit>()
                      .state
                      .profile
                      .interests,
                ),
              ),
          child: const QuizScreen(),
        );
      case Routes.progressTest:
        return BlocProvider(
          create: (context) {
            final learning = context.read<LearningCubit>().state;
            final level = learning.profile.level;
            final index = QuestionRequest.levels.indexOf(level);
            final studied = learning.words
                .where((w) => w.reviews > 0 || w.isKnown)
                .toList();
            final words = (studied.isEmpty ? learning.words : studied)
                .take(6)
                .map((w) => QuizWord(w.word, w.definition))
                .toList();
            final topics = [
              for (final id in learning.grammar.keys)
                if (GrammarTopic.byId(id) != null) GrammarTopic.byId(id)!.title,
            ].take(6).toList();
            return QuizCubit(context.read<AiService>(), showFeedback: false)
              ..start(
                QuestionRequest(
                  mode: QuizMode.progress,
                  level: level,
                  nextLevel:
                      index >= 0 && index < QuestionRequest.levels.length - 1
                      ? QuestionRequest.levels[index + 1]
                      : null,
                  count: 16,
                  words: words,
                  topics: topics,
                  interests: learning.profile.interests,
                ),
              );
          },
          child: const ProgressTestScreen(),
        );
      case Routes.progressResult:
        return ProgressResultScreen(
          result: settings.arguments as ProgressTestResult,
        );
      case Routes.grammar:
        return const GrammarScreen();
      case Routes.grammarLesson:
        return GrammarLessonScreen(topic: settings.arguments as GrammarTopic);
      case Routes.grammarPractice:
        final topic = settings.arguments as GrammarTopic;
        return BlocProvider(
          create: (context) =>
              QuizCubit(context.read<AiService>(), showFeedback: true)..start(
                QuestionRequest(
                  mode: QuizMode.grammar,
                  level: topic.level,
                  count: 5,
                  topic: topic.title,
                  interests: context
                      .read<LearningCubit>()
                      .state
                      .profile
                      .interests,
                ),
              ),
          child: QuizScreen(title: topic.title, grammarTopicId: topic.id),
        );
      case Routes.home:
        return const HomeScreen();
      case Routes.planReady:
        return const PlanReadyScreen();
      case Routes.practice:
        return const PracticeScreen();
      case Routes.scenarioIntro:
        return ScenarioIntroScreen(scenario: settings.arguments as Scenario);
      case Routes.conversation:
        return BlocProvider(
          create: (context) => ConversationCubit(
            context.read<AiService>(),
            context.read<LearningCubit>(),
          )..start(settings.arguments as Scenario),
          child: const ConversationScreen(),
        );
      case Routes.conversationComplete:
        final summary = settings.arguments as ChatSummary?;
        return summary == null
            ? const ConversationCompleteScreen()
            : ConversationCompleteScreen(
                summary: summary,
                turns: summary.record.turns,
                knownWords: summary.record.knownWords,
                newWords: summary.record.newWords,
                badgeTitle: summary.record.scenarioTitle,
                badgeSubtitle: 'Your ${summary.record.category} chat is done.',
              );
      case Routes.feedback:
        return FeedbackScreen(summary: settings.arguments as ChatSummary?);
      case Routes.vocabulary:
        return Builder(
          builder: (context) {
            final learning = context.watch<LearningCubit>().state;
            return VocabularyScreen(
              words: [
                for (final w in learning.words.reversed) VocabWord.fromSaved(w),
              ],
              totalWords: learning.words.length,
              reviewCount: learning.reviewQueue.length,
              offlineWords: learning.words.length,
              offlineLessons: context
                  .read<LearningCubit>()
                  .cachedTopics()
                  .length,
              onReview: () => Navigator.pushNamed(context, Routes.reviewWords),
              onOpenOffline: () =>
                  Navigator.pushNamed(context, Routes.savedOffline),
              onWordTap: (word) => Navigator.pushNamed(
                context,
                Routes.wordDetail,
                arguments: word,
              ),
              onNavTap: (index) => TabNavigation.go(context, index, current: 2),
            );
          },
        );
      case Routes.reviewWords:
        return const ReviewWordsScreen();
      case Routes.savedOffline:
        return Builder(
          builder: (context) {
            final learning = context.watch<LearningCubit>();
            final words = learning.state.words.reversed.toList();
            final topics = learning.cachedTopics();
            return SavedOfflineScreen(
              onBack: () => Navigator.pop(context),
              onNavTap: (index) => TabNavigation.go(context, index, current: 2),
              words: [for (final w in words) OfflineWord(w.word, w.definition)],
              lessons: [
                for (final topic in topics)
                  OfflineLesson(
                    topic.title,
                    '${topic.level} grammar lesson',
                    icon: Icons.spellcheck_rounded,
                    topic: topic,
                  ),
              ],
              onWordTap: (word) {
                final saved = words.firstWhere((w) => w.word == word.word);
                Navigator.pushNamed(
                  context,
                  Routes.wordDetail,
                  arguments: VocabWord.fromSaved(saved),
                );
              },
              onLessonTap: (lesson) {
                final topic = lesson.topic;
                if (topic != null) {
                  Navigator.pushNamed(
                    context,
                    Routes.grammarLesson,
                    arguments: topic,
                  );
                }
              },
            );
          },
        );
      case Routes.wordDetail:
        final word = settings.arguments as VocabWord;
        return Builder(
          builder: (context) {
            final known = context
                .read<LearningCubit>()
                .state
                .words
                .where((w) => w.isKnown && w.key != word.word.toLowerCase())
                .map((w) => w.word)
                .take(4)
                .toList();
            return WordDetailScreen(
              onBack: () => Navigator.pop(context),
              onUseInChat: () =>
                  Navigator.pushReplacementNamed(context, Routes.practice),
              word: word.word,
              partOfSpeech: word.partOfSpeech,
              meaning: word.meaning,
              examples: word.example.isEmpty ? const [] : [word.example],
              foundInTitle: word.scenarioTitle.isEmpty
                  ? 'Your chats'
                  : word.scenarioTitle,
              foundInSubtitle: word.savedAt == 0
                  ? ''
                  : '${DateTime.fromMillisecondsSinceEpoch(word.savedAt).day}/${DateTime.fromMillisecondsSinceEpoch(word.savedAt).month}',
              nearbyWords: known,
              nearbyNote: known.isEmpty
                  ? 'Words you master will appear here.'
                  : 'Your next chats will mix these in so “${word.word}” has company.',
            );
          },
        );
      case Routes.progress:
        return const ProgressScreen();
      case Routes.profile:
        return const ProfileScreen();
      case Routes.noConnection:
        return const NoConnectionScreen();
      default:
        return const WelcomeScreen();
    }
  }
}
