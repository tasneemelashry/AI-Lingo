import 'package:ai_lingo/core/constants/app_spacing.dart';
import 'package:ai_lingo/core/constants/app_assets.dart';
import 'package:ai_lingo/core/routing/routes.dart';
import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/core/utils/validators.dart';
import 'package:ai_lingo/core/widgets/app_snack_bar.dart';
import 'package:ai_lingo/core/widgets/custom_button.dart';
import 'package:ai_lingo/core/widgets/custom_text_field.dart';
import 'package:ai_lingo/features/auth/cubit/auth_cubit.dart';
import 'package:ai_lingo/features/auth/cubit/auth_state.dart';
import 'package:ai_lingo/features/auth/screens/check_email_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void signUp() {
    if (!formKey.currentState!.validate()) return;

    context.read<AuthCubit>().signUp(
      name: nameController.text,
      email: emailController.text,
      password: passwordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is Authenticated) {
          Navigator.of(context).pushNamedAndRemoveUntil(
            Routes.checkEmail,
            (route) => false,
            arguments: CheckEmailArgs(
              email: state.user.email ?? '',
              type: CheckEmailType.verification,
              next: Routes.setup,
            ),
          );
        } else if (state is AuthError) {
          showErrorSnackBar(context, state.message);
        }
      },
      builder: (context, state) {
        return Scaffold(
          resizeToAvoidBottomInset: false,
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.screenH,
                vertical: 24.h,
              ),
              child: Form(
                key: formKey,
                child: Column(
                  spacing: 10.h,
                  crossAxisAlignment: .stretch,
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          spacing: 10.h,
                          crossAxisAlignment: .stretch,
                          children: [
                            Text(
                              'LET’S GET STARTED',
                              style: AppTextStyles.labelStrong12.copyWith(
                                color: AppColors.brandPrimaryDark,
                              ),
                            ),
                            Text(
                              'Create your account',
                              style: AppTextStyles.headingScreenTitle26,
                            ),
                            Text(
                              'It takes under a minute.',
                              style: AppTextStyles.bodyDefault15.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            SizedBox(height: 10.h),
                            Text('Name', style: AppTextStyles.formFieldLabel14),
                            CustomTextField(
                              controller: nameController,
                              validator: Validators.name,
                            ),
                            SizedBox(height: 5.h),
                            Text(
                              'Email',
                              style: AppTextStyles.formFieldLabel14,
                            ),
                            CustomTextField(
                              controller: emailController,
                              validator: Validators.emailValidation,
                              keyboardType: TextInputType.emailAddress,
                            ),
                            SizedBox(height: 5.h),
                            Text(
                              'Password',
                              style: AppTextStyles.formFieldLabel14,
                            ),
                            CustomTextField(
                              controller: passwordController,
                              validator: Validators.newPassword,
                              isPassword: true,
                            ),
                            Text(
                              'Use a mix of letters and numbers.',
                              style: AppTextStyles.bodySmall13.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    CustomButton(
                      onPressed: signUp,
                      isLoading: state is AuthLoading,
                      buttonText: 'Create account',
                      buttonIcon: AppAssets.arrowRightIcon,
                    ),
                    InkWell(
                      onTap: () => Navigator.of(
                        context,
                      ).pushReplacementNamed(Routes.login),
                      child: Text(
                        'Already have an account? Sign in',
                        style: AppTextStyles.labelStrong15.copyWith(
                          color: AppColors.brandPrimaryDark,
                        ),
                        textAlign: .center,
                      ),
                    ),
                    SizedBox(height: 5.h),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
