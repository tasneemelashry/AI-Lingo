import 'package:ai_lingo/core/routing/routes.dart';
import 'package:ai_lingo/features/auth/screens/check_email_screen.dart';
import 'package:ai_lingo/features/auth/screens/forgot_password_screen.dart';
import 'package:ai_lingo/features/auth/screens/login_screen.dart';
import 'package:ai_lingo/features/auth/screens/sign_up_screen.dart';
import 'package:ai_lingo/features/ai/data/ai_service.dart';
import 'package:ai_lingo/features/ai/models/scenario.dart';
import 'package:ai_lingo/features/conversation/cubit/conversation_cubit.dart';
import 'package:ai_lingo/features/conversation/screens/conversation_screen.dart';
import 'package:ai_lingo/features/home/screens/home_screen.dart';
import 'package:ai_lingo/features/onboarding/screens/splash_screen.dart';
import 'package:ai_lingo/features/onboarding/screens/welcome_screen.dart';
import 'package:ai_lingo/features/practice/screens/practice_screen.dart';
import 'package:ai_lingo/features/practice/screens/scenario_intro_screen.dart';
import 'package:ai_lingo/features/setup/screens/plan_ready_screen.dart';
import 'package:ai_lingo/features/setup/screens/setup_screen.dart';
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
          create: (context) => ConversationCubit(context.read<AiService>())
            ..start(settings.arguments as Scenario),
          child: const ConversationScreen(),
        );
      default:
        return const WelcomeScreen();
    }
  }
}
