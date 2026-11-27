import 'package:ai_lingo/core/routing/routes.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/core/widgets/custom_button.dart';
import 'package:ai_lingo/features/auth/cubit/auth_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> signOut(BuildContext context) async {
    final navigator = Navigator.of(context);
    await context.read<AuthCubit>().signOut();
    navigator.pushNamedAndRemoveUntil(Routes.welcome, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final name = context.read<AuthCubit>().currentUser?.name;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(12.r),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12.h,
            children: [
              Text(
                name == null || name.isEmpty ? 'Hi!' : 'Hi, $name',
                style: AppTextStyles.headingScreenTitle26,
                textAlign: TextAlign.center,
              ),
              Text(
                'Home is coming soon.',
                style: AppTextStyles.bodyDefault15,
                textAlign: TextAlign.center,
              ),
              CustomButton(
                onPressed: () => signOut(context),
                buttonText: 'Sign out',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
