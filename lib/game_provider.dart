import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:math_game/question.dart';
import 'package:math_game/question_generator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/sound/sound_manager.dart';
import 'game_mode.dart';

enum GameState {
  initial,
  playing,
  answering,
  showingResult,
  completed,
}

class GameProvider extends ChangeNotifier {
  GameState _gameState = GameState.initial;
  GameConfig? _config;
  QuestionStats _stats = const QuestionStats();

  final QuestionGenerator _generator = QuestionGenerator();
  final SoundManager soundManager = SoundManager();

  List<MathQuestion> _questions = [];
  int _currentQuestionIndex = 0;

  Timer? _questionTimer;
  int _timeRemaining = 0;
  int _questionStartTime = 0;

  bool _showHint = false;
  String? _selectedAnswer;
  bool? _isCorrect;
  int _correctStreak = 0;

  // High scores by mode and difficulty
  Map<String, int> _highScores = {};
  Map<String, int> _totalPlayed = {};

  // Getters
  GameState get gameState => _gameState;
  GameConfig? get config => _config;
  QuestionStats get stats => _stats;
  List<MathQuestion> get questions => _questions;
  int get currentQuestionIndex => _currentQuestionIndex;
  MathQuestion? get currentQuestion =>
      _currentQuestionIndex < _questions.length
          ? _questions[_currentQuestionIndex]
          : null;
  int get timeRemaining => _timeRemaining;
  bool get showHint => _showHint;
  String? get selectedAnswer => _selectedAnswer;
  bool? get isCorrect => _isCorrect;
  int get questionsRemaining => _questions.length - _currentQuestionIndex - 1;
  bool get isSoundEnabled => soundManager.isSoundEnabled;
  bool get isMusicEnabled => soundManager.isMusicEnabled;

  // Initialize game
  Future<void> initGame(GameConfig config) async {
    _config = config;
    _gameState = GameState.initial;
    _stats = const QuestionStats();
    _currentQuestionIndex = 0;
    _questions.clear();
    _showHint = false;
    _selectedAnswer = null;
    _isCorrect = null;

    // Generate questions
    for (int i = 0; i < config.questionsCount; i++) {
      _questions.add(_generator.generateQuestion(config.mode, config.difficulty));
    }

    await _loadHighScores();
    notifyListeners();
  }

  // Start game
  void startGame() {
    _gameState = GameState.playing;
    _questionStartTime = DateTime.now().millisecondsSinceEpoch;
    _correctStreak = 0;

    // Play gameplay music
    soundManager.playBackgroundMusic('gameplay');

    if (_config!.timeLimit > 0) {
      _startQuestionTimer();
    }

    notifyListeners();
  }

  // Start question timer
  void _startQuestionTimer() {
    _timeRemaining = _config!.timeLimit;
    _questionTimer?.cancel();

    _questionTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _timeRemaining--;

      if (_timeRemaining <= 0) {
        timer.cancel();
        // Time's up - mark as wrong
        submitAnswer('');
      }

      notifyListeners();
    });
  }

  // Submit answer
  void submitAnswer(String answer) {
    if (_gameState != GameState.playing) return;

    _selectedAnswer = answer;
    _gameState = GameState.answering;
    _questionTimer?.cancel();

    // Calculate time taken
    final timeEnded = DateTime.now().millisecondsSinceEpoch;
    final timeTaken = ((timeEnded - _questionStartTime) / 1000).round();

    // Check if correct
    _isCorrect = currentQuestion!.checkAnswer(answer);

    // Play sound based on result
    if (_isCorrect!) {
      _correctStreak++;
      soundManager.playCorrectSound(streak: _correctStreak);
    } else {
      _correctStreak = 0;
      soundManager.playWrongSound();
    }

    // Update stats
    _stats = _stats.copyWith(
      totalQuestions: _stats.totalQuestions + 1,
      correctAnswers: _stats.correctAnswers + (_isCorrect! ? 1 : 0),
      wrongAnswers: _stats.wrongAnswers + (_isCorrect! ? 0 : 1),
      totalTime: _stats.totalTime + timeTaken,
      results: [..._stats.results, _isCorrect!],
    );

    notifyListeners();

    // Show result briefly
    Future.delayed(const Duration(milliseconds: 1500), () {
      nextQuestion();
    });
  }

  // Next question
  void nextQuestion() {
    _currentQuestionIndex++;
    _showHint = false;
    _selectedAnswer = null;
    _isCorrect = null;

    if (_currentQuestionIndex >= _questions.length) {
      _completeGame();
    } else {
      _gameState = GameState.playing;
      _questionStartTime = DateTime.now().millisecondsSinceEpoch;

      if (_config!.timeLimit > 0) {
        _startQuestionTimer();
      }

      notifyListeners();
    }
  }

  // Toggle hint
  void toggleHint() {
    _showHint = !_showHint;
    if (_showHint) {
      soundManager.playHintReveal();
    }
    notifyListeners();
  }

  // Complete game
  void _completeGame() {
    _gameState = GameState.completed;
    _questionTimer?.cancel();

    // Play completion sound
    soundManager.playLevelComplete();

    // Check if new high score
    final currentHigh = getHighScore();
    if (_stats.score > currentHigh) {
      soundManager.playNewHighScore();
    }

    // Play grade sound
    soundManager.playGradeSound(_stats.grade);

    // Switch to results music
    Future.delayed(const Duration(milliseconds: 500), () {
      soundManager.playBackgroundMusic('results');
    });

    _saveHighScore();
    notifyListeners();
  }

  // Restart game
  void restartGame() {
    if (_config != null) {
      // Play button click
      soundManager.playButtonClick();

      // Stop current music
      soundManager.stopBackgroundMusic();

      initGame(_config!);
      startGame();
    }
  }

  // Load high scores
  Future<void> _loadHighScores() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _highScores = {};
      _totalPlayed = {};

      for (var mode in GameMode.values) {
        for (var difficulty in DifficultyLevel.values) {
          final key = '${mode.name}_${difficulty.name}';
          _highScores[key] = prefs.getInt('highscore_$key') ?? 0;
          _totalPlayed[key] = prefs.getInt('played_$key') ?? 0;
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error loading high scores: $e');
      }
    }
  }

  // Save high score
  Future<void> _saveHighScore() async {
    if (_config == null) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final key = '${_config!.mode.name}_${_config!.difficulty.name}';

      final currentHigh = _highScores[key] ?? 0;
      if (_stats.score > currentHigh) {
        await prefs.setInt('highscore_$key', _stats.score);
        _highScores[key] = _stats.score;
      }

      final played = (_totalPlayed[key] ?? 0) + 1;
      await prefs.setInt('played_$key', played);
      _totalPlayed[key] = played;
    } catch (e) {
      if (kDebugMode) {
        print('Error saving high score: $e');
      }
    }
  }

  // Get high score for current config
  int getHighScore() {
    if (_config == null) return 0;
    final key = '${_config!.mode.name}_${_config!.difficulty.name}';
    return _highScores[key] ?? 0;
  }

  // Get times played for current config
  int getTimesPlayed() {
    if (_config == null) return 0;
    final key = '${_config!.mode.name}_${_config!.difficulty.name}';
    return _totalPlayed[key] ?? 0;
  }

  // Toggle sound
  void toggleSound() {
    soundManager.toggleSound();
    notifyListeners();
  }

  // Toggle music
  void toggleMusic() {
    soundManager.toggleMusic();
    notifyListeners();
  }

  // Reset all progress
  Future<void> resetAllProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      _highScores.clear();
      _totalPlayed.clear();
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('Error resetting progress: $e');
      }
    }
  }

  // Cleanup
  @override
  void dispose() {
    _questionTimer?.cancel();
    soundManager.dispose();
    super.dispose();
  }
}