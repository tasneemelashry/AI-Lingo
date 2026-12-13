import 'package:ai_lingo/core/constants/app_spacing.dart';
import 'package:ai_lingo/core/routing/routes.dart';
import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/core/widgets/app_snack_bar.dart';
import 'package:ai_lingo/core/widgets/custom_button.dart';
import 'package:ai_lingo/features/auth/cubit/auth_cubit.dart';
import 'package:ai_lingo/features/auth/cubit/auth_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum CheckEmailType { verification, passwordReset }

class CheckEmailArgs {
  const CheckEmailArgs({
    required this.email,
    required this.type,
    required this.next,
  });

  final String email;
  final CheckEmailType type;
  final String next;
}

class CheckEmailScreen extends StatelessWidget {
  const CheckEmailScreen({super.key, required this.args});
  final CheckEmailArgs args;

  bool get isVerification => args.type == CheckEmailType.verification;

  Future<void> checkVerified(BuildContext context) async {
    final cubit = context.read<AuthCubit>();
    final verified = await cubit.checkEmailVerified();

    if (!context.mounted) return;
    if (verified) {
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(args.next, (route) => false);
    } else if (cubit.state is! AuthError) {
      showErrorSnackBar(context, 'Your email is not verified yet.');
    }
  }

  Future<void> backToSignIn(BuildContext context) async {
    if (isVerification) await context.read<AuthCubit>().signOut();

    if (!context.mounted) return;
    Navigator.of(context).pushReplacementNamed(Routes.login);
  }

  Future<void> resend(BuildContext context) async {
    final cubit = context.read<AuthCubit>();
    if (isVerification) {
      await cubit.sendEmailVerification();
    } else {
      await cubit.forgotPassword(args.email);
    }

    if (!context.mounted) return;
    if (cubit.state is! AuthError) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('We sent the link again.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthError) {
          showErrorSnackBar(context, state.message);
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthLoading;
        return Scaffold(
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(
                vertical: 20.h,
                horizontal: AppSpacing.screenH,
              ),
              child: Column(
                spacing: 5.h,
                children: [
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        child: Column(
                          spacing: 14.h,
                          mainAxisSize: .min,
                          children: [
                            Container(
                              padding: EdgeInsets.all(20.r),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceBrandTint,
                                borderRadius: BorderRadius.circular(50.r),
                              ),
                              child: Icon(
                                Icons.email_outlined,
                                color: AppColors.brandPrimaryDark,
                                size: 52.r,
                              ),
                            ),
                            Text(
                              'Check your email',
                              style: AppTextStyles.headingHeroTitle26,
                            ),
                            Text(
                              'We sent a ${isVerification ? 'verification' : 'reset'} link to ${args.email}. \nIt works for 30 minutes.',
                              style: AppTextStyles.bodyDefault15.copyWith(
                                color: AppColors.textSecondary,
                              ),
                              textAlign: .center,
                            ),
                            Container(
                              padding: EdgeInsets.all(20.r),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceBrandTint,
                                borderRadius: BorderRadius.circular(50.r),
                              ),
                              child: Row(
                                spacing: 10.w,
                                mainAxisSize: .min,
                                children: [
                                  Icon(
                                    Icons.info_outline_rounded,
                                    size: 20.r,
                                    color: AppColors.brandPrimaryDark,
                                  ),
                                  Flexible(
                                    child: Text(
                                      'Can’t find it? Check your spam folder.',
                                      style: AppTextStyles.bodyHint14.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (isVerification)
                    CustomButton(
                      onPressed: () => checkVerified(context),
                      isLoading: isLoading,
                      buttonText: 'I’ve verified my email',
                    ),
                  if (args.type.name == 'passwordReset')
                    CustomButton(
                      onPressed: () => backToSignIn(context),
                      buttonText: 'Back to sign in',
                    ),
                  GestureDetector(
                    onTap: isLoading ? null : () => resend(context),
                    child: Padding(
                      padding: EdgeInsets.all(8.r),
                      child: Text(
                        'Resend the link',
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
        );
      },
    );
  }
}
