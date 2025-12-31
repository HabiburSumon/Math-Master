import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class SoundManager {
  // Audio players
  final AudioPlayer _effectPlayer = AudioPlayer();
  final AudioPlayer _voicePlayer = AudioPlayer();
  final AudioPlayer _backgroundPlayer = AudioPlayer();

  bool _soundEnabled = true;
  bool _musicEnabled = true;

  // Getters
  bool get isSoundEnabled => _soundEnabled;
  bool get isMusicEnabled => _musicEnabled;

  // Sound effects mapping
  final Map<String, String> _soundEffects = {
    // Correct answers
    'correct': 'sounds/effects/correct.mp3',
    'excellent': 'sounds/effects/excellent.mp3',
    'great_job': 'sounds/effects/great_job.mp3',
    'perfect': 'sounds/effects/perfect.mp3',

    // Wrong answers
    'wrong': 'sounds/effects/wrong.mp3',
    'try_again': 'sounds/effects/try_again.mp3',

    // Game events
    'button_click': 'sounds/effects/button_click.mp3',
    'level_complete': 'sounds/effects/level_complete.mp3',
    'new_high_score': 'sounds/effects/new_high_score.mp3',
    'countdown': 'sounds/effects/countdown.mp3',
    'hint_reveal': 'sounds/effects/hint_reveal.mp3',

    // Grade sounds
    'grade_a_plus': 'sounds/effects/grade_a_plus.mp3',
    'grade_a': 'sounds/effects/grade_a.mp3',
    'grade_b': 'sounds/effects/grade_b.mp3',
    'grade_c': 'sounds/effects/grade_c.mp3',

    // Mode specific
    'addition': 'sounds/effects/addition.mp3',
    'subtraction': 'sounds/effects/subtraction.mp3',
    'multiplication': 'sounds/effects/multiplication.mp3',
    'division': 'sounds/effects/division.mp3',
  };

  // Background music tracks
  final Map<String, String> _musicTracks = {
    'menu': 'sounds/music/menu_music.mp3',
    'gameplay': 'sounds/music/gameplay_music.mp3',
    'results': 'sounds/music/results_music.mp3',
  };

  // Current music track
  String? _currentTrack;

  // Toggle sounds on/off
  void toggleSound() {
    _soundEnabled = !_soundEnabled;
    if (!_soundEnabled) {
      _effectPlayer.stop();
      _voicePlayer.stop();
    }
  }

  // Toggle music on/off
  void toggleMusic() {
    _musicEnabled = !_musicEnabled;
    if (_musicEnabled && _currentTrack != null) {
      playBackgroundMusic(_currentTrack!);
    } else {
      stopBackgroundMusic();
    }
  }

  // Play correct answer sounds
  Future<void> playCorrectSound({int? streak}) async {
    if (!_soundEnabled) return;

    try {
      String soundKey;

      // Different sounds based on streak
      if (streak != null) {
        if (streak >= 5) {
          soundKey = 'perfect';
        } else if (streak >= 3) {
          soundKey = 'excellent';
        } else if (streak >= 2) {
          soundKey = 'great_job';
        } else {
          soundKey = 'correct';
        }
      } else {
        soundKey = 'correct';
      }

      await _effectPlayer.stop();
      await _effectPlayer.play(AssetSource(_soundEffects[soundKey]!));

      if (kDebugMode) {
        print('Playing correct sounds: $soundKey');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error playing correct sounds: $e');
      }
    }
  }

  // Play wrong answer sounds
  Future<void> playWrongSound() async {
    if (!_soundEnabled) return;

    try {
      await _effectPlayer.stop();
      await _effectPlayer.play(AssetSource(_soundEffects['wrong']!));
    } catch (e) {
      if (kDebugMode) {
        print('Error playing wrong sounds: $e');
      }
    }
  }

  // Play button click sounds
  Future<void> playButtonClick() async {
    if (!_soundEnabled) return;

    try {
      await _effectPlayer.play(AssetSource(_soundEffects['button_click']!));
    } catch (e) {
      if (kDebugMode) {
        print('Error playing button click: $e');
      }
    }
  }

  // Play level complete sounds
  Future<void> playLevelComplete() async {
    if (!_soundEnabled) return;

    try {
      await _effectPlayer.stop();
      await _effectPlayer.play(AssetSource(_soundEffects['level_complete']!));
    } catch (e) {
      if (kDebugMode) {
        print('Error playing level complete: $e');
      }
    }
  }

  // Play new high score sounds
  Future<void> playNewHighScore() async {
    if (!_soundEnabled) return;

    try {
      await _effectPlayer.stop();
      await _effectPlayer.play(AssetSource(_soundEffects['new_high_score']!));
    } catch (e) {
      if (kDebugMode) {
        print('Error playing high score sounds: $e');
      }
    }
  }

  // Play hint reveal sounds
  Future<void> playHintReveal() async {
    if (!_soundEnabled) return;

    try {
      await _effectPlayer.play(AssetSource(_soundEffects['hint_reveal']!));
    } catch (e) {
      if (kDebugMode) {
        print('Error playing hint sounds: $e');
      }
    }
  }

  // Play grade sounds
  Future<void> playGradeSound(String grade) async {
    if (!_soundEnabled) return;

    try {
      String soundKey;
      if (grade == 'A+') {
        soundKey = 'grade_a_plus';
      } else if (grade == 'A') {
        soundKey = 'grade_a';
      } else if (grade == 'B') {
        soundKey = 'grade_b';
      } else {
        soundKey = 'grade_c';
      }

      if (_soundEffects.containsKey(soundKey)) {
        await _effectPlayer.stop();
        await _effectPlayer.play(AssetSource(_soundEffects[soundKey]!));
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error playing grade sounds: $e');
      }
    }
  }

  // Play mode-specific sounds
  Future<void> playModeSound(String mode) async {
    if (!_soundEnabled) return;

    try {
      final modeKey = mode.toLowerCase();
      if (_soundEffects.containsKey(modeKey)) {
        await _effectPlayer.play(AssetSource(_soundEffects[modeKey]!));
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error playing mode sounds: $e');
      }
    }
  }

  // Play background music
  Future<void> playBackgroundMusic(String trackName) async {
    if (!_musicEnabled) return;

    try {
      // Stop current track if different
      if (_currentTrack != trackName) {
        await _backgroundPlayer.stop();
      }

      _currentTrack = trackName;

      if (_musicTracks.containsKey(trackName)) {
        await _backgroundPlayer.setReleaseMode(ReleaseMode.loop);
        await _backgroundPlayer.setVolume(0.3); // Lower volume for background
        await _backgroundPlayer.play(AssetSource(_musicTracks[trackName]!));

        if (kDebugMode) {
          print('Playing background music: $trackName');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error playing background music: $e');
      }
    }
  }

  // Stop background music
  Future<void> stopBackgroundMusic() async {
    await _backgroundPlayer.stop();
    _currentTrack = null;
  }

  // Fade out music
  Future<void> fadeOutMusic({int durationMs = 1000}) async {
    try {
      const steps = 10;
      const stepDuration = 100; // ms per step

      for (int i = steps; i >= 0; i--) {
        await _backgroundPlayer.setVolume(0.3 * (i / steps));
        await Future.delayed(const Duration(milliseconds: stepDuration));
      }

      await _backgroundPlayer.stop();
    } catch (e) {
      if (kDebugMode) {
        print('Error fading out music: $e');
      }
    }
  }

  // Fade in music
  Future<void> fadeInMusic(String trackName, {int durationMs = 1000}) async {
    try {
      await playBackgroundMusic(trackName);
      await _backgroundPlayer.setVolume(0);

      const steps = 10;
      const stepDuration = 100; // ms per step

      for (int i = 0; i <= steps; i++) {
        await _backgroundPlayer.setVolume(0.3 * (i / steps));
        await Future.delayed(const Duration(milliseconds: stepDuration));
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error fading in music: $e');
      }
    }
  }

  // Play encouragement based on accuracy
  Future<void> playEncouragement(double accuracy) async {
    if (!_soundEnabled) return;

    if (accuracy >= 90) {
      await playCorrectSound(streak: 5);
    } else if (accuracy >= 80) {
      await playCorrectSound(streak: 3);
    } else if (accuracy >= 70) {
      await playCorrectSound(streak: 2);
    }
  }

  // Stop all sounds
  Future<void> stopAll() async {
    await _effectPlayer.stop();
    await _voicePlayer.stop();
    await _backgroundPlayer.stop();
  }

  // Pause all sounds
  Future<void> pauseAll() async {
    await _effectPlayer.pause();
    await _voicePlayer.pause();
    await _backgroundPlayer.pause();
  }

  // Resume all sounds
  Future<void> resumeAll() async {
    if (_musicEnabled && _currentTrack != null) {
      await _backgroundPlayer.resume();
    }
  }

  // Dispose audio players
  void dispose() {
    _effectPlayer.dispose();
    _voicePlayer.dispose();
    _backgroundPlayer.dispose();
  }
}