import 'package:ai_lingo/core/constants/app_colors.dart';
import 'package:ai_lingo/core/constants/app_text_styles.dart';
import 'package:ai_lingo/core/widgets/app_card.dart';
import 'package:ai_lingo/core/widgets/app_tag.dart';
import 'package:ai_lingo/core/widgets/word_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class NewWord {
  const NewWord({
    required this.word,
    required this.meaning,
    this.saved = false,
  });

  final String word;
  final String meaning;
  final bool saved;

  NewWord copyWith({bool? saved}) => NewWord(
        word: word,
        meaning: meaning,
        saved: saved ?? this.saved,
      );
}

/// كارت 4: New words from this chat.
/// الضغط على Save يحوّلها لـ Saved، والضغط على Saved يرجّعها Save.
class NewWordsCard extends StatefulWidget {
  const NewWordsCard({super.key, required this.words, this.onChanged});

  final List<NewWord> words;

  /// بيتنادى كل ما حالة كلمة تتغير.
  final void Function(NewWord word)? onChanged;

  @override
  State<NewWordsCard> createState() => _NewWordsCardState();
}

class _NewWordsCardState extends State<NewWordsCard> {
  late List<NewWord> _words;

  @override
  void initState() {
    super.initState();
    _words = List.of(widget.words);
  }

  @override
  void didUpdateWidget(covariant NewWordsCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.words != widget.words) {
      _words = List.of(widget.words);
    }
  }

  void _toggle(int index) {
    setState(() {
      _words[index] = _words[index].copyWith(saved: !_words[index].saved);
    });
    widget.onChanged?.call(_words[index]);
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('New words from this chat',
              style: AppTextStyles().labelStrong13),
          SizedBox(height: 12.h),
          for (int i = 0; i < _words.length; i++) ...[
            if (i > 0) Divider(height: 20.h, color: AppColors.borderDefault),
            WordRow(
              word: _words[i].word,
              meaning: _words[i].meaning,
              trailing: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: _words[i].saved
                    ? _SavedTag(
                        key: ValueKey('saved-${_words[i].word}'),
                        onTap: () => _toggle(i),
                      )
                    : _SaveButton(
                        key: ValueKey('save-${_words[i].word}'),
                        onPressed: () => _toggle(i),
                      ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SavedTag extends StatelessWidget {
  const _SavedTag({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20.r),
      child: const AppTag(
        label: 'Saved',
        icon: Icons.check_rounded,
        bg: AppColors.vocabKnownBg,
        fg: AppColors.vocabKnownText,
      ),
    );
  }
}

class _SaveButton extends StatelessWidget {
  const _SaveButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 34.h,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.brandPrimary,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
        ),
        child: Text(
          'Save',
          style: AppTextStyles(textColor: AppColors.neutralWhite).labelBold14,
        ),
      ),
    );
  }
}