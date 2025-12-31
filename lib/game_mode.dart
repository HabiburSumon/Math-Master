enum GameMode {
  addition,          // Basic addition
  subtraction,       // Basic subtraction
  multiplication,    // Times tables
  division,          // Division
  mixed,            // Mix of all operations
  quickMath,        // Speed challenge
  sequencePattern,  // Number sequences
  comparison,       // Greater/less than
  counting,         // Count objects
  timesTables,      // Focused multiplication practice
  wordProblems,     // Simple word problems
  missingNumber,    // Fill in the blank
  trueOrFalse,      // Equation verification
  memory,           // Remember and calculate
}

enum DifficultyLevel {
  easy,    // Ages 5-7: Single digit, simple
  medium,  // Ages 8-10: Double digit, moderate
  hard,    // Ages 11+: Larger numbers, complex
}

class GameConfig {
  final GameMode mode;
  final DifficultyLevel difficulty;
  final int questionsCount;
  final int timeLimit; // seconds per question (0 = no limit)

  const GameConfig({
    required this.mode,
    this.difficulty = DifficultyLevel.easy,
    this.questionsCount = 10,
    this.timeLimit = 0,
  });

  String get modeName {
    switch (mode) {
      case GameMode.addition:
        return 'Addition';
      case GameMode.subtraction:
        return 'Subtraction';
      case GameMode.multiplication:
        return 'Multiplication';
      case GameMode.division:
        return 'Division';
      case GameMode.mixed:
        return 'Mixed Operations';
      case GameMode.quickMath:
        return 'Quick Math';
      case GameMode.sequencePattern:
        return 'Number Patterns';
      case GameMode.comparison:
        return 'Compare Numbers';
      case GameMode.counting:
        return 'Counting';
      case GameMode.timesTables:
        return 'Times Tables';
      case GameMode.wordProblems:
        return 'Word Problems';
      case GameMode.missingNumber:
        return 'Missing Number';
      case GameMode.trueOrFalse:
        return 'True or False';
      case GameMode.memory:
        return 'Memory Math';
    }
  }

  String get modeIcon {
    switch (mode) {
      case GameMode.addition:
        return '➕';
      case GameMode.subtraction:
        return '➖';
      case GameMode.multiplication:
        return '✖️';
      case GameMode.division:
        return '➗';
      case GameMode.mixed:
        return '🔢';
      case GameMode.quickMath:
        return '⚡';
      case GameMode.sequencePattern:
        return '🔄';
      case GameMode.comparison:
        return '⚖️';
      case GameMode.counting:
        return '🔢';
      case GameMode.timesTables:
        return '📊';
      case GameMode.wordProblems:
        return '📖';
      case GameMode.missingNumber:
        return '❓';
      case GameMode.trueOrFalse:
        return '✓✗';
      case GameMode.memory:
        return '🧠';
    }
  }
}