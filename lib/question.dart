import 'game_mode.dart';

enum QuestionType {
  multipleChoice,
  trueFalse,
  fillInBlank,
  objectCounting,
}

class MathQuestion {
  final String question;
  final String correctAnswer;
  final List<String> options; // For multiple choice
  final QuestionType type;
  final GameMode mode;
  final String? explanation;
  final String? hint;
  final int? timeToMemorize; // For memory game

  MathQuestion({
    required this.question,
    required this.correctAnswer,
    this.options = const [],
    this.type = QuestionType.multipleChoice,
    required this.mode,
    this.explanation,
    this.hint,
    this.timeToMemorize,
  });

  bool checkAnswer(String answer) {
    return answer.trim().toLowerCase() == correctAnswer.toLowerCase();
  }
}

class QuestionStats {
  final int totalQuestions;
  final int correctAnswers;
  final int wrongAnswers;
  final int totalTime; // seconds
  final List<bool> results; // true = correct, false = wrong

  const QuestionStats({
    this.totalQuestions = 0,
    this.correctAnswers = 0,
    this.wrongAnswers = 0,
    this.totalTime = 0,
    this.results = const [],
  });

  double get accuracy {
    if (totalQuestions == 0) return 0;
    return (correctAnswers / totalQuestions) * 100;
  }

  double get averageTime {
    if (totalQuestions == 0) return 0;
    return totalTime / totalQuestions;
  }

  int get score {
    return correctAnswers * 10;
  }

  String get grade {
    if (accuracy >= 90) return 'A+';
    if (accuracy >= 80) return 'A';
    if (accuracy >= 70) return 'B';
    if (accuracy >= 60) return 'C';
    return 'Keep Practicing!';
  }

  QuestionStats copyWith({
    int? totalQuestions,
    int? correctAnswers,
    int? wrongAnswers,
    int? totalTime,
    List<bool>? results,
  }) {
    return QuestionStats(
      totalQuestions: totalQuestions ?? this.totalQuestions,
      correctAnswers: correctAnswers ?? this.correctAnswers,
      wrongAnswers: wrongAnswers ?? this.wrongAnswers,
      totalTime: totalTime ?? this.totalTime,
      results: results ?? this.results,
    );
  }
}