import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:ai_lingo/features/ai/data/ai_failure.dart';
import 'package:ai_lingo/features/ai/data/ai_prompts.dart';
import 'package:ai_lingo/features/grammar/models/grammar_lesson.dart';
import 'package:ai_lingo/features/ai/data/ai_service.dart';
import 'package:ai_lingo/features/ai/models/chat_turn.dart';
import 'package:ai_lingo/features/ai/models/dialogue.dart';
import 'package:ai_lingo/features/ai/models/level_estimate.dart';
import 'package:ai_lingo/features/ai/models/quiz_question.dart';
import 'package:ai_lingo/features/ai/models/reply_feedback.dart';
import 'package:ai_lingo/features/ai/models/scenario.dart';
import 'package:ai_lingo/features/ai/models/scenario_icon.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart';

class GeminiAiService implements AiService {
  final FirebaseAI firebaseAI = FirebaseAI.googleAI();
  final String modelName = 'gemini-3.5-flash-lite';

  @override
  Future<List<Scenario>> generateScenarios(ScenarioRequest request) async {
    final schema = Schema.object(
      properties: {
        'scenarios': Schema.array(
          items: Schema.object(
            properties: {
              'id': Schema.string(),
              'title': Schema.string(),
              'category': Schema.string(),
              'icon': Schema.enumString(enumValues: ScenarioIcon.keys),
              'description': Schema.string(),
              'steps': Schema.array(items: Schema.string()),
              'estimatedMinutes': Schema.integer(),
              'newWordsCount': Schema.integer(),
            },
          ),
        ),
      },
    );

    try {
      final json = await askGemini(AiPrompts.scenarios(request), schema);
      final scenarios = (json['scenarios'] as List)
          .map((item) => Scenario.fromJSON(item, request.level))
          .toList();

      if (scenarios.isEmpty) throw AiException('No scenarios came back.');
      return scenarios;
    } catch (e) {
      throw AiException(errorMessage(e));
    }
  }

  @override
  Future<Dialogue> generateDialogue(DialogueRequest request) async {
    final schema = Schema.object(
      properties: {
        'turns': Schema.array(
          items: Schema.object(
            properties: {
              'speaker': Schema.enumString(enumValues: ['ai', 'user']),
              'text': Schema.string(),
            },
          ),
        ),
        'newExpressions': Schema.array(
          items: Schema.object(
            properties: {
              'word': Schema.string(),
              'partOfSpeech': Schema.string(),
              'definition': Schema.string(),
              'example': Schema.string(),
            },
          ),
        ),
        'suggestedReply': Schema.string(),
      },
    );

    try {
      final json = await askGemini(AiPrompts.dialogue(request), schema);
      return Dialogue.fromJSON(json, request.maxNewWords);
    } catch (e) {
      throw AiException(errorMessage(e));
    }
  }

  @override
  Future<ChatTurn> continueChat(ChatRequest request) async {
    final schema = Schema.object(
      properties: {
        'praise': Schema.string(),
        'correctedText': Schema.string(),
        'tip': Schema.string(),
        'message': Schema.string(),
        'newExpressions': Schema.array(
          items: Schema.object(
            properties: {
              'word': Schema.string(),
              'partOfSpeech': Schema.string(),
              'definition': Schema.string(),
              'example': Schema.string(),
            },
          ),
        ),
        'askedExpressions': Schema.array(
          items: Schema.object(
            properties: {
              'word': Schema.string(),
              'partOfSpeech': Schema.string(),
              'definition': Schema.string(),
              'example': Schema.string(),
            },
          ),
        ),
        'suggestedReply': Schema.string(),
      },
      optionalProperties: [
        'praise',
        'correctedText',
        'tip',
        'newExpressions',
        'askedExpressions',
        'suggestedReply',
      ],
    );

    try {
      final json = await askGemini(AiPrompts.chat(request), schema);
      final turn = ChatTurn.fromJSON(json, request);
      if (turn.message.isEmpty) throw AiException('The AI sent an empty reply.');
      return turn;
    } catch (e) {
      throw AiException(errorMessage(e));
    }
  }

  @override
  Future<LevelEstimate> estimateLevel(List<AssessmentAnswer> answers) async {
    final schema = Schema.object(
      properties: {
        'level': Schema.enumString(enumValues: ['A1', 'A2', 'B1', 'B2', 'C1']),
        'summary': Schema.string(),
      },
    );

    try {
      final json = await askGemini(AiPrompts.level(answers), schema);
      return LevelEstimate.fromJSON(json);
    } catch (e) {
      throw AiException(errorMessage(e));
    }
  }

  @override
  Future<ReplyFeedback> reviewReply(ReplyRequest request) async {
    final schema = Schema.object(
      properties: {
        'praise': Schema.string(),
        'correctedText': Schema.string(),
        'tip': Schema.string(),
      },
      optionalProperties: ['correctedText', 'tip'],
    );

    try {
      final json = await askGemini(AiPrompts.reply(request), schema);
      return ReplyFeedback.fromJSON(json);
    } catch (e) {
      throw AiException(errorMessage(e));
    }
  }

  @override
  Future<List<QuizQuestion>> generateQuestions(QuestionRequest request) async {
    final schema = Schema.object(
      properties: {
        'questions': Schema.array(
          items: Schema.object(
            properties: {
              'kind': Schema.enumString(enumValues: ['gap', 'meaning', 'usage', 'error']),
              'level': Schema.string(),
              'prompt': Schema.string(),
              'options': Schema.array(items: Schema.string()),
              'answerIndex': Schema.integer(),
              'explanation': Schema.string(),
              'word': Schema.string(),
            },
            optionalProperties: ['word', 'explanation'],
          ),
        ),
      },
    );

    try {
      final json = await askGemini(
        AiPrompts.questions(request),
        schema,
        maxTokens: request.total > 10 ? 6000 : 3000,
        timeout: request.total > 10
            ? const Duration(seconds: 60)
            : const Duration(seconds: 30),
      );
      final questions = ((json['questions'] ?? []) as List)
          .whereType<Map<String, dynamic>>()
          .map(QuizQuestion.fromJSON)
          .whereType<QuizQuestion>()
          .toList();
      if (questions.isEmpty) throw AiException('No questions came back.');
      return questions;
    } catch (e) {
      throw AiException(errorMessage(e));
    }
  }

  @override
  Future<GrammarLesson> generateGrammarLesson(GrammarRequest request) async {
    final schema = Schema.object(
      properties: {
        'rule': Schema.string(),
        'form': Schema.string(),
        'points': Schema.array(items: Schema.string()),
        'examples': Schema.array(
          items: Schema.object(
            properties: {
              'sentence': Schema.string(),
              'note': Schema.string(),
            },
          ),
        ),
        'mistakes': Schema.array(
          items: Schema.object(
            properties: {
              'wrong': Schema.string(),
              'right': Schema.string(),
              'why': Schema.string(),
            },
          ),
        ),
      },
    );
    try {
      final json = await askGemini(
        AiPrompts.grammarLesson(request),
        schema,
        maxTokens: 2000,
      );
      final lesson = GrammarLesson.fromJSON(json);
      if (lesson == null) throw AiException('The lesson came back empty.');
      return lesson;
    } catch (e) {
      throw AiException(errorMessage(e));
    }
  }

  Future<Map<String, dynamic>> askGemini(
    String prompt,
    Schema schema, {
    int maxTokens = 1200,
    Duration timeout = const Duration(seconds: 30),
  }) async {
    final model = firebaseAI.generativeModel(
      model: modelName,
      systemInstruction: Content.system(AiPrompts.tutorRole),
      generationConfig: GenerationConfig(
        maxOutputTokens: maxTokens,
        responseMimeType: 'application/json',
        responseSchema: schema,
      ),
    );

    final response = await model
        .generateContent([Content.text(prompt)])
        .timeout(timeout);

    return jsonDecode(response.text ?? '');
  }

  String errorMessage(Object e) {
    if (e is AiException) return e.message;
    debugPrint('AI error: ${e.runtimeType}: $e');

    if (e is TimeoutException) {
      return 'This is taking too long. Please try again.';
    }
    if (e is SocketException) {
      return 'No connection. Your saved words and lessons still work.';
    }
    if (e is FirebaseAIException) {
      final text = e.message.toLowerCase();
      if (text.contains('429') || text.contains('quota')) {
        return 'Too many requests for now. Please try again soon.';
      }
      if (text.contains('503') || text.contains('overloaded')) {
        return 'The AI is very busy right now. Please try again in a minute.';
      }
      return 'The AI service is not available right now. Try again later.';
    }
    return 'We could not prepare this chat. Please try again.';
  }
}
