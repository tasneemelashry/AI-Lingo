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

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  void sendLink() {
    if (!formKey.currentState!.validate()) return;

    context.read<AuthCubit>().forgotPassword(emailController.text);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is ResetLinkSent) {
          Navigator.of(context).pushReplacementNamed(
            Routes.checkEmail,
            arguments: CheckEmailArgs(
              email: state.email,
              type: CheckEmailType.passwordReset,
              next: Routes.login,
            ),
          );
        } else if (state is AuthError) {
          showErrorSnackBar(context, state.message);
        }
      },
      builder: (context, state) {
        return Scaffold(
          resizeToAvoidBottomInset: false,
          appBar: AppBar(
            leading: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Icon(Icons.arrow_back_ios_new),
            ),
          ),
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.screenH,
                vertical: 15.h,
              ),
              child: Form(
                key: formKey,
                child: Column(
                  spacing: 10.h,
                  crossAxisAlignment: .start,
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          spacing: 10.h,
                          crossAxisAlignment: .start,
                          children: [
                            Container(
                              padding: EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceBrandTint,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Icon(
                                Icons.email_outlined,
                                color: AppColors.brandPrimaryDark,
                                size: 32,
                              ),
                            ),
                            SizedBox(height: 5.h),
                            Text(
                              'RESET PASSWORD',
                              style: AppTextStyles.labelStrong12.copyWith(
                                color: AppColors.brandPrimaryDark,
                              ),
                            ),
                            Text(
                              'Forgot your password?',
                              style: AppTextStyles.headingScreenTitle26,
                            ),
                            Text(
                              'Enter your email and we’ll send you a link to choose a new one.',
                              style: AppTextStyles.bodyDefault15.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            SizedBox(height: 10.h),
                            Text(
                              'Email',
                              style: AppTextStyles.formFieldLabel14,
                            ),
                            CustomTextField(
                              controller: emailController,
                              validator: Validators.emailValidation,
                              keyboardType: TextInputType.emailAddress,
                            ),
                          ],
                        ),
                      ),
                    ),
                    CustomButton(
                      onPressed: sendLink,
                      isLoading: state is AuthLoading,
                      buttonText: 'Send reset link',
                      buttonIcon: AppAssets.arrowRightIcon,
                    ),
                    GestureDetector(
                      onTap: () => Navigator.of(
                        context,
                      ).pushReplacementNamed(Routes.login),
                      child: Align(
                        alignment: .center,
                        child: Text(
                          'Back to sign in',
                          style: AppTextStyles.labelStrong15.copyWith(
                            color: AppColors.brandPrimaryDark,
                          ),
                        ),
                      ),
                    ),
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
