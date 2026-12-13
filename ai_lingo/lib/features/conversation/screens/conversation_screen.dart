import 'package:ai_lingo/core/constants/app_spacing.dart';
import 'package:ai_lingo/core/constants/app_assets.dart';
import 'package:ai_lingo/core/routing/routes.dart';
import 'package:ai_lingo/core/theme/app_colors.dart';
import 'package:ai_lingo/core/theme/app_text_styles.dart';
import 'package:ai_lingo/core/services/speech_service.dart';
import 'package:ai_lingo/core/widgets/app_snack_bar.dart';
import 'package:ai_lingo/core/widgets/custom_button.dart';
import 'package:ai_lingo/core/widgets/error_view.dart';
import 'package:ai_lingo/features/ai/models/scenario.dart';
import 'package:ai_lingo/features/conversation/cubit/conversation_cubit.dart';
import 'package:ai_lingo/features/conversation/cubit/conversation_state.dart';
import 'package:ai_lingo/features/conversation/widgets/chat_bubble.dart';
import 'package:ai_lingo/features/conversation/widgets/feedback_chip.dart';
import 'package:ai_lingo/features/conversation/widgets/leave_chat_sheet.dart';
import 'package:ai_lingo/features/conversation/widgets/word_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ConversationScreen extends StatefulWidget {
  const ConversationScreen({super.key});

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final TextEditingController replyController = TextEditingController();
  final ScrollController scrollController = ScrollController();
  final SpeechService speech = SpeechService();

  @override
  void dispose() {
    replyController.dispose();
    scrollController.dispose();
    speech.stop();
    super.dispose();
  }

  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!scrollController.hasClients) return;
      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  void sendReply() {
    final text = replyController.text;
    if (text.trim().isEmpty) return;
    replyController.clear();
    context.read<ConversationCubit>().sendReply(text);
  }

  Future<void> confirmLeave() async {
    final navigator = Navigator.of(context);
    final leave = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: AppColors.neutralWhite,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28.r)),
      ),
      builder: (context) => const LeaveChatSheet(),
    );
    if (leave == true) {
      if (!mounted) return;
      context.read<ConversationCubit>().finish();
      navigator.pushNamedAndRemoveUntil(Routes.home, (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ConversationCubit, ConversationState>(
      listener: (context, state) {
        if (state is ConversationActive) {
          scrollToBottom();
          if (state.error != null) {
            showErrorSnackBar(context, state.error!);
            replyController.text = state.failedReply ?? '';
          }
        }
      },
      builder: (context, state) {
        final Scenario scenario = context.read<ConversationCubit>().scenario;
        return Scaffold(
          backgroundColor: AppColors.surfaceBackground,
          body: SafeArea(
            child: state is ConversationActive
                ? buildChat(context, state, scenario)
                : buildLoading(context, state),
          ),
        );
      },
    );
  }

  Widget buildLoading(BuildContext context, ConversationState state) {
    final goBack = InkWell(
      onTap: () => Navigator.pop(context),
      child: Padding(
        padding: EdgeInsets.all(8.r),
        child: Text(
          'Go back',
          textAlign: TextAlign.center,
          style: AppTextStyles.labelBold14.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
    if (state is ConversationError) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ErrorView(
              message: state.message,
              onRetry: () => context.read<ConversationCubit>().start(
                context.read<ConversationCubit>().scenario,
              ),
            ),
          ),
          goBack,
          SizedBox(height: 8.h),
        ],
      );
    }
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.screenH,
        vertical: 24.h,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 16.h,
              children: [
                const CircularProgressIndicator(color: AppColors.brandPrimary),
                Text(
                  'Preparing your chat...',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyDefault15.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          goBack,
        ],
      ),
    );
  }

  Widget buildChat(
    BuildContext context,
    ConversationActive state,
    Scenario scenario,
  ) {
    return Column(
      children: [
        Container(
          color: AppColors.neutralWhite,
          padding: EdgeInsets.all(16.r),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10.h,
            children: [
              Row(
                spacing: 12.w,
                children: [
                  InkWell(
                    onTap: confirmLeave,
                    borderRadius: BorderRadius.circular(14.r),
                    child: Container(
                      width: 40.w,
                      height: 40.w,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCardTint,
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      child: Center(
                        child: Image.asset(
                          AppAssets.arrowBackIcon,
                          width: 18.w,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          scenario.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.labelStrong15.copyWith(
                            fontSize: 17.sp,
                          ),
                        ),
                        Text(
                          '${scenario.categoryLabel} · ${scenario.level} · Guided',
                          style: AppTextStyles.captionRegular12.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: confirmLeave,
                    borderRadius: BorderRadius.circular(14.r),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 10.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceBrandTint,
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                      child: Text(
                        'Finish',
                        style: AppTextStyles.labelBold14.copyWith(
                          color: AppColors.brandPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Row(
                spacing: 12.w,
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(5.r),
                      child: LinearProgressIndicator(
                        value: state.turn / state.totalTurns,
                        minHeight: 8.h,
                        backgroundColor: AppColors.surfaceBrandTint,
                        color: AppColors.vocabKnownAccent,
                      ),
                    ),
                  ),
                  Text(
                    'Turn ${state.turn} of ${state.totalTurns}',
                    style: AppTextStyles.captionRegular12.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              Row(
                spacing: 8.w,
                children: [
                  Text(
                    'WORDS',
                    style: AppTextStyles.tagOverline11.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.vocabKnownBg,
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Text(
                      '${state.knownSeen} known',
                      style: AppTextStyles.labelBold14.copyWith(
                        fontSize: 12.sp,
                        color: AppColors.vocabKnownText,
                      ),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.vocabNewBg,
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Text(
                      '${state.newSeen} new',
                      style: AppTextStyles.labelBold14.copyWith(
                        fontSize: 12.sp,
                        color: AppColors.vocabNewText,
                      ),
                    ),
                  ),
                  Text(
                    'in this chat',
                    style: AppTextStyles.captionRegular12.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            controller: scrollController,
            padding: EdgeInsets.all(16.r),
            children: [
              for (final message in state.messages) ...[
                ChatBubble(
                  text: message.text,
                  isUser: message.isUser,
                  knownWords: state.knownWords,
                  newWords: state.newWords,
                  onWordTap: (word) {
                    speech.speak(word);
                    context.read<ConversationCubit>().showWord(word);
                  },
                ),
                if (message.feedback != null) ...[
                  SizedBox(height: 8.h),
                  FeedbackChip(feedback: message.feedback!),
                ],
                SizedBox(height: 14.h),
              ],
              if (state.isThinking)
                Padding(
                  padding: EdgeInsets.only(left: 38.w),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: SizedBox(
                      width: 20.w,
                      height: 20.w,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColors.brandPrimary,
                      ),
                    ),
                  ),
                ),
              if (state.wordCard != null)
                WordCard(
                  expression: state.wordCard!,
                  onSpeak: () => speech.speak(state.wordCard!.word),
                  onSave: () => context.read<ConversationCubit>().saveWord(),
                  onDismiss: () =>
                      context.read<ConversationCubit>().dismissWord(),
                ),
            ],
          ),
        ),
        Container(
          color: AppColors.neutralWhite,
          padding: EdgeInsets.all(16.r),
          child: Column(
            spacing: 12.h,
            children: [
              if (state.isFinished)
                CustomButton(
                  onPressed: () => Navigator.pushReplacementNamed(
                    context,
                    Routes.conversationComplete,
                    arguments: context.read<ConversationCubit>().finish(),
                  ),
                  buttonText: 'Finish chat',
                )
              else ...[
                if (state.suggestion.isNotEmpty)
                  Row(
                    spacing: 10.w,
                    children: [
                      Text(
                        'TRY',
                        style: AppTextStyles.tagOverline11.copyWith(
                          color: AppColors.brandPrimary,
                        ),
                      ),
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: InkWell(
                            onTap: () =>
                                replyController.text = state.suggestion,
                            borderRadius: BorderRadius.circular(18.r),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 14.w,
                                vertical: 8.h,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceBrandTint,
                                borderRadius: BorderRadius.circular(18.r),
                              ),
                              child: Text(
                                state.suggestion,
                                style: AppTextStyles.labelBold14.copyWith(
                                  color: AppColors.brandPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                Row(
                  spacing: 10.w,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: replyController,
                        enabled: !state.isThinking,
                        style: AppTextStyles.inputValue16,
                        decoration: InputDecoration(
                          hintText: 'Type your reply in English',
                          hintStyle: AppTextStyles.inputValue16.copyWith(
                            color: AppColors.textPlaceholder,
                          ),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 18.w,
                            vertical: 14.h,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(28.r),
                            borderSide: const BorderSide(
                              color: AppColors.borderStrong,
                              width: 2,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(28.r),
                            borderSide: const BorderSide(
                              color: AppColors.brandPrimary,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: state.isThinking ? null : sendReply,
                      borderRadius: BorderRadius.circular(26.r),
                      child: Container(
                        width: 52.w,
                        height: 52.w,
                        decoration: BoxDecoration(
                          color: state.isThinking
                              ? AppColors.brandPrimary.withValues(alpha: 0.5)
                              : AppColors.brandPrimary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.send_outlined,
                          color: AppColors.neutralWhite,
                        ),
                      ),
                    ),
                  ],
                ),
                if (!state.messages.any((m) => m.isUser))
                  Text(
                    'Don’t know a word? Type it in Arabic and we’ll translate it.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.captionRegular12.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
