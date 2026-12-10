import 'package:ai_lingo/core/routing/app_router.dart';
import 'package:ai_lingo/core/routing/routes.dart';
import 'package:ai_lingo/core/theme/app_theme.dart';
import 'package:ai_lingo/features/ai/data/ai_service.dart';
import 'package:ai_lingo/features/ai/data/gemini_ai_service.dart';
import 'package:ai_lingo/features/auth/cubit/auth_cubit.dart';
import 'package:ai_lingo/features/auth/data/auth_repository.dart';
import 'package:ai_lingo/core/storage/local_store.dart';
import 'package:ai_lingo/features/learning/cubit/learning_cubit.dart';
import 'package:ai_lingo/features/practice/cubit/scenarios_cubit.dart';
import 'package:ai_lingo/features/setup/cubit/setup_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class App extends StatelessWidget {
  const App({super.key, required this.store});

  final LocalStore store;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<AiService>(
      create: (_) => GeminiAiService(),
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => AuthCubit(AuthRepository())),
          BlocProvider(
            lazy: false,
            create: (context) =>
                LearningCubit(store, context.read<AuthCubit>()),
          ),
          BlocProvider(create: (_) => SetupCubit()),
          BlocProvider(
            create: (context) => ScenariosCubit(
              context.read<AiService>(),
              context.read<LearningCubit>(),
            ),
          ),
        ],
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (context, child) => MaterialApp(
            builder: (context, page) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: MediaQuery.textScalerOf(
                  context,
                ).clamp(minScaleFactor: 0.9, maxScaleFactor: 1.15),
              ),
              child: page!,
            ),
            debugShowCheckedModeBanner: false,
            title: 'AI-Lingo',
            theme: AppTheme.light,
            initialRoute: Routes.splash,
            onGenerateRoute: AppRouter.onGenerateRoute,
          ),
        ),
      ),
    );
  }
}
