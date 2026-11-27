import 'package:ai_lingo/core/routing/routes.dart';
import 'package:ai_lingo/features/auth/screens/check_email_screen.dart';
import 'package:ai_lingo/features/auth/screens/forgot_password_screen.dart';
import 'package:ai_lingo/features/auth/screens/login_screen.dart';
import 'package:ai_lingo/features/auth/screens/sign_up_screen.dart';
import 'package:ai_lingo/features/home/screens/home_screen.dart';
import 'package:ai_lingo/features/onboarding/screens/splash_screen.dart';
import 'package:ai_lingo/features/onboarding/screens/welcome_screen.dart';
import 'package:ai_lingo/features/setup/screens/setup_screen.dart';
import 'package:flutter/material.dart';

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
      default:
        return const WelcomeScreen();
    }
  }
}
