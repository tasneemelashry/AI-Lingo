import 'package:ai_lingo/features/ai/data/ai_failure.dart';
import 'package:ai_lingo/features/ai/data/ai_service.dart';
import 'package:ai_lingo/features/ai/models/quiz_question.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class QuizAnswer {
  final QuizQuestion question;
  final int chosen;

  const QuizAnswer(this.question, this.chosen);

  bool get isCorrect => chosen == question.answerIndex;

  String get chosenText => question.options[chosen];
}

abstract class QuizState {}

class QuizLoading extends QuizState {}

class QuizError extends QuizState {
  final String message;

  QuizError(this.message);
}

class QuizActive extends QuizState {
  final QuizQuestion question;
  final int index;
  final int total;
  final int? selected;
  final bool revealed;

  QuizActive({
    required this.question,
    required this.index,
    required this.total,
    required this.selected,
    required this.revealed,
  });

  bool get isLast => index == total - 1;
}

class QuizDone extends QuizState {
  final List<QuizAnswer> answers;

  QuizDone(this.answers);

  int get correct => answers.where((a) => a.isCorrect).length;
}

class QuizCubit extends Cubit<QuizState> {
  QuizCubit(this.ai, {required this.showFeedback}) : super(QuizLoading());

  final AiService ai;
  final bool showFeedback;

  List<QuizQuestion> questions = [];
  final List<QuizAnswer> answers = [];
  QuestionRequest? lastRequest;
  int index = 0;
  int? selected;
  bool revealed = false;

  Future<void> start(QuestionRequest request) async {
    lastRequest = request;
    emit(QuizLoading());
    try {
      questions = await ai.generateQuestions(request);
      answers.clear();
      index = 0;
      selected = null;
      revealed = false;
      emitActive();
    } on AiException catch (e) {
      emit(QuizError(e.message));
    } catch (e) {
      emit(QuizError('Something went wrong. Please try again.'));
    }
  }

  void retry() {
    final request = lastRequest;
    if (request != null) start(request);
  }

  void emitActive() {
    emit(
      QuizActive(
        question: questions[index],
        index: index,
        total: questions.length,
        selected: selected,
        revealed: revealed,
      ),
    );
  }

  void select(int option) {
    if (revealed) return;
    selected = option;
    emitActive();
  }

  void submit() {
    final choice = selected;
    if (choice == null || revealed) return;
    answers.add(QuizAnswer(questions[index], choice));
    if (showFeedback) {
      revealed = true;
      emitActive();
    } else {
      advance();
    }
  }

  void advance() {
    if (index >= questions.length - 1) {
      emit(QuizDone(List.of(answers)));
      return;
    }
    index++;
    selected = null;
    revealed = false;
    emitActive();
  }
}
