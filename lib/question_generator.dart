import 'dart:math';
import 'package:math_game/question.dart';
import 'game_mode.dart';

class QuestionGenerator {
  final Random _random = Random();

  // Generate a question based on game mode and difficulty
  MathQuestion generateQuestion(GameMode mode, DifficultyLevel difficulty) {
    switch (mode) {
      case GameMode.addition:
        return _generateAddition(difficulty);
      case GameMode.subtraction:
        return _generateSubtraction(difficulty);
      case GameMode.multiplication:
        return _generateMultiplication(difficulty);
      case GameMode.division:
        return _generateDivision(difficulty);
      case GameMode.mixed:
        return _generateMixed(difficulty);
      case GameMode.quickMath:
        return _generateQuickMath(difficulty);
      case GameMode.sequencePattern:
        return _generateSequence(difficulty);
      case GameMode.comparison:
        return _generateComparison(difficulty);
      case GameMode.counting:
        return _generateCounting(difficulty);
      case GameMode.timesTables:
        return _generateTimesTable(difficulty);
      case GameMode.wordProblems:
        return _generateWordProblem(difficulty);
      case GameMode.missingNumber:
        return _generateMissingNumber(difficulty);
      case GameMode.trueOrFalse:
        return _generateTrueFalse(difficulty);
      case GameMode.memory:
        return _generateMemory(difficulty);
    }
  }

  // Get number range based on difficulty
  int _getMaxNumber(DifficultyLevel difficulty) {
    switch (difficulty) {
      case DifficultyLevel.easy:
        return 10;
      case DifficultyLevel.medium:
        return 50;
      case DifficultyLevel.hard:
        return 100;
    }
  }

  // Addition questions
  MathQuestion _generateAddition(DifficultyLevel difficulty) {
    final max = _getMaxNumber(difficulty);
    final a = _random.nextInt(max) + 1;
    final b = _random.nextInt(max) + 1;
    final answer = a + b;

    return MathQuestion(
      question: '$a + $b = ?',
      correctAnswer: answer.toString(),
      options: _generateOptions(answer, max * 2),
      mode: GameMode.addition,
      hint: 'Add the two numbers together',
    );
  }

  // Subtraction questions
  MathQuestion _generateSubtraction(DifficultyLevel difficulty) {
    final max = _getMaxNumber(difficulty);
    var a = _random.nextInt(max) + 1;
    var b = _random.nextInt(max) + 1;

    // Ensure a >= b for positive results
    if (a < b) {
      final temp = a;
      a = b;
      b = temp;
    }

    final answer = a - b;

    return MathQuestion(
      question: '$a - $b = ?',
      correctAnswer: answer.toString(),
      options: _generateOptions(answer, max),
      mode: GameMode.subtraction,
      hint: 'Subtract the second number from the first',
    );
  }

  // Multiplication questions
  MathQuestion _generateMultiplication(DifficultyLevel difficulty) {
    int max;
    switch (difficulty) {
      case DifficultyLevel.easy:
        max = 10;
        break;
      case DifficultyLevel.medium:
        max = 12;
        break;
      case DifficultyLevel.hard:
        max = 20;
        break;
    }

    final a = _random.nextInt(max) + 1;
    final b = _random.nextInt(max) + 1;
    final answer = a * b;

    return MathQuestion(
      question: '$a × $b = ?',
      correctAnswer: answer.toString(),
      options: _generateOptions(answer, max * max),
      mode: GameMode.multiplication,
      hint: 'Multiply the two numbers',
    );
  }

  // Division questions
  MathQuestion _generateDivision(DifficultyLevel difficulty) {
    int max;
    switch (difficulty) {
      case DifficultyLevel.easy:
        max = 10;
        break;
      case DifficultyLevel.medium:
        max = 12;
        break;
      case DifficultyLevel.hard:
        max = 15;
        break;
    }

    final divisor = _random.nextInt(max - 1) + 2; // 2 to max
    final quotient = _random.nextInt(max) + 1;
    final dividend = divisor * quotient;

    return MathQuestion(
      question: '$dividend ÷ $divisor = ?',
      correctAnswer: quotient.toString(),
      options: _generateOptions(quotient, max),
      mode: GameMode.division,
      hint: 'How many times does $divisor fit into $dividend?',
    );
  }

  // Mixed operations
  MathQuestion _generateMixed(DifficultyLevel difficulty) {
    final modes = [
      GameMode.addition,
      GameMode.subtraction,
      GameMode.multiplication,
      GameMode.division,
    ];
    final randomMode = modes[_random.nextInt(modes.length)];
    return generateQuestion(randomMode, difficulty);
  }

  // Quick math (simple, fast calculations)
  MathQuestion _generateQuickMath(DifficultyLevel difficulty) {
    return _generateAddition(DifficultyLevel.easy);
  }

  // Number sequence/pattern
  MathQuestion _generateSequence(DifficultyLevel difficulty) {
    final patternType = _random.nextInt(3);

    switch (patternType) {
      case 0: // Addition sequence
        final start = _random.nextInt(10) + 1;
        final step = _random.nextInt(5) + 2;
        final sequence = [start, start + step, start + step * 2, start + step * 3];
        final answer = start + step * 4;

        return MathQuestion(
          question: 'What comes next?\n${sequence.join(", ")}, ?',
          correctAnswer: answer.toString(),
          options: _generateOptions(answer, 50),
          mode: GameMode.sequencePattern,
          hint: 'Look for the pattern: adding $step each time',
        );

      case 1: // Multiplication sequence
        final start = _random.nextInt(3) + 2;
        final multiplier = 2;
        final sequence = [start, start * multiplier, start * multiplier * multiplier];
        final answer = start * multiplier * multiplier * multiplier;

        return MathQuestion(
          question: 'What comes next?\n${sequence.join(", ")}, ?',
          correctAnswer: answer.toString(),
          options: _generateOptions(answer, 100),
          mode: GameMode.sequencePattern,
          hint: 'Each number is multiplied by $multiplier',
        );

      default: // Skip sequence
        final start = _random.nextInt(10) + 1;
        final skip = _random.nextInt(3) + 2;
        final sequence = [start, start + skip, start + skip * 2, start + skip * 3];
        final answer = start + skip * 4;

        return MathQuestion(
          question: 'Complete the pattern:\n${sequence.join(", ")}, ?',
          correctAnswer: answer.toString(),
          options: _generateOptions(answer, 50),
          mode: GameMode.sequencePattern,
          hint: 'Count by ${skip}s',
        );
    }
  }

  // Comparison (greater/less than)
  MathQuestion _generateComparison(DifficultyLevel difficulty) {
    final max = _getMaxNumber(difficulty);
    final a = _random.nextInt(max) + 1;
    final b = _random.nextInt(max) + 1;

    String correctAnswer;
    if (a > b) {
      correctAnswer = '>';
    } else if (a < b) {
      correctAnswer = '<';
    } else {
      correctAnswer = '=';
    }

    return MathQuestion(
      question: '$a ___ $b',
      correctAnswer: correctAnswer,
      options: ['>', '<', '='],
      mode: GameMode.comparison,
      hint: 'Which number is bigger?',
    );
  }

  // Counting objects
  MathQuestion _generateCounting(DifficultyLevel difficulty) {
    final max = _getMaxNumber(difficulty);
    final count = _random.nextInt(max) + 1;
    final emoji = ['🍎', '⭐', '🎈', '🎁', '🌟', '🔷', '🟢', '🔴'][_random.nextInt(8)];

    return MathQuestion(
      question: 'How many objects?\n${emoji * count}',
      correctAnswer: count.toString(),
      options: _generateOptions(count, max + 5),
      type: QuestionType.objectCounting,
      mode: GameMode.counting,
      hint: 'Count each object carefully',
    );
  }

  // Times tables practice
  MathQuestion _generateTimesTable(DifficultyLevel difficulty) {
    int tableNumber;
    switch (difficulty) {
      case DifficultyLevel.easy:
        tableNumber = _random.nextInt(5) + 2; // 2-6
        break;
      case DifficultyLevel.medium:
        tableNumber = _random.nextInt(8) + 2; // 2-9
        break;
      case DifficultyLevel.hard:
        tableNumber = _random.nextInt(10) + 2; // 2-11
        break;
    }

    final multiplier = _random.nextInt(10) + 1;
    final answer = tableNumber * multiplier;

    return MathQuestion(
      question: '$tableNumber × $multiplier = ?',
      correctAnswer: answer.toString(),
      options: _generateOptions(answer, 100),
      mode: GameMode.timesTables,
      hint: 'Count by ${tableNumber}s, $multiplier times',
    );
  }

  // Word problems
  MathQuestion _generateWordProblem(DifficultyLevel difficulty) {
    final problems = _getWordProblems(difficulty);
    return problems[_random.nextInt(problems.length)];
  }

  List<MathQuestion> _getWordProblems(DifficultyLevel difficulty) {
    final max = _getMaxNumber(difficulty);

    final a = _random.nextInt(max) + 1;
    final b = _random.nextInt(max) + 1;

    return [
      MathQuestion(
        question: 'Sarah has $a apples. Her friend gives her $b more apples. How many apples does Sarah have now?',
        correctAnswer: (a + b).toString(),
        options: _generateOptions(a + b, max * 2),
        mode: GameMode.wordProblems,
        hint: 'Add the apples together',
      ),
      MathQuestion(
        question: 'There are $a birds on a tree. ${min(a, b)} birds fly away. How many birds are left?',
        correctAnswer: (a - min(a, b)).toString(),
        options: _generateOptions(a - min(a, b), max),
        mode: GameMode.wordProblems,
        hint: 'Subtract the birds that flew away',
      ),
      MathQuestion(
        question: 'A box has $a cookies. If you have ${min(5, max ~/ 5)} boxes, how many cookies in total?',
        correctAnswer: (a * min(5, max ~/ 5)).toString(),
        options: _generateOptions(a * min(5, max ~/ 5), max * 5),
        mode: GameMode.wordProblems,
        hint: 'Multiply the number of boxes by cookies per box',
      ),
    ];
  }

  // Missing number
  MathQuestion _generateMissingNumber(DifficultyLevel difficulty) {
    final max = _getMaxNumber(difficulty);
    final a = _random.nextInt(max) + 1;
    final b = _random.nextInt(max) + 1;
    final result = a + b;

    final position = _random.nextInt(2); // 0 = first number missing, 1 = second number missing

    if (position == 0) {
      return MathQuestion(
        question: '? + $b = $result',
        correctAnswer: a.toString(),
        options: _generateOptions(a, max),
        mode: GameMode.missingNumber,
        hint: 'What plus $b equals $result?',
      );
    } else {
      return MathQuestion(
        question: '$a + ? = $result',
        correctAnswer: b.toString(),
        options: _generateOptions(b, max),
        mode: GameMode.missingNumber,
        hint: '$a plus what equals $result?',
      );
    }
  }

  // True or False
  MathQuestion _generateTrueFalse(DifficultyLevel difficulty) {
    final max = _getMaxNumber(difficulty);
    final a = _random.nextInt(max) + 1;
    final b = _random.nextInt(max) + 1;
    final operation = ['+', '-', '×'][_random.nextInt(3)];

    int correctResult;
    switch (operation) {
      case '+':
        correctResult = a + b;
        break;
      case '-':
        correctResult = a > b ? a - b : b - a;
        break;
      case '×':
        correctResult = a * b;
        break;
      default:
        correctResult = a + b;
    }

    // 50% chance to show correct or incorrect
    final isCorrect = _random.nextBool();
    final displayedResult = isCorrect ? correctResult : correctResult + _random.nextInt(5) + 1;

    return MathQuestion(
      question: '$a $operation $b = $displayedResult',
      correctAnswer: isCorrect ? 'true' : 'false',
      options: ['True', 'False'],
      type: QuestionType.trueFalse,
      mode: GameMode.trueOrFalse,
      hint: 'Calculate and check if the equation is correct',
    );
  }

  // Memory game
  MathQuestion _generateMemory(DifficultyLevel difficulty) {
    final max = _getMaxNumber(difficulty);
    final numbers = List.generate(
      difficulty == DifficultyLevel.easy ? 3 : difficulty == DifficultyLevel.medium ? 4 : 5,
          (_) => _random.nextInt(max) + 1,
    );

    final sum = numbers.reduce((a, b) => a + b);

    return MathQuestion(
      question: 'Add these numbers:\n${numbers.join(" + ")}',
      correctAnswer: sum.toString(),
      options: _generateOptions(sum, max * numbers.length),
      mode: GameMode.memory,
      hint: 'Take your time to remember and add',
      timeToMemorize: 5, // 5 seconds to memorize
    );
  }

  // Generate multiple choice options
  List<String> _generateOptions(int correctAnswer, int maxRange) {
    final options = <String>[correctAnswer.toString()];

    while (options.length < 4) {
      final offset = _random.nextInt(min(maxRange ~/ 4, 20)) + 1;
      final wrongAnswer = _random.nextBool()
          ? correctAnswer + offset
          : max(0, correctAnswer - offset);

      final wrongStr = wrongAnswer.toString();
      if (!options.contains(wrongStr)) {
        options.add(wrongStr);
      }
    }

    options.shuffle();
    return options;
  }
}