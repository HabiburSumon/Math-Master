import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../game_provider.dart';


class GameResultsScreen extends StatelessWidget {
  const GameResultsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<GameProvider>(
        builder: (context, provider, child) {
          final stats = provider.stats;
          final highScore = provider.getHighScore();
          final isNewHighScore = stats.score > highScore;

          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.purple.shade300, Colors.blue.shade200],
              ),
            ),
            child: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Trophy
                      const Text('🏆', style: TextStyle(fontSize: 80)),
                      const SizedBox(height: 20),

                      // Title
                      Text(
                        stats.accuracy >= 80 ? 'Excellent!' : 'Good Job!',
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),

                      const SizedBox(height: 40),

                      // Stats card
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          children: [
                            if (isNewHighScore) ...[
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.amber,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text(
                                  '🎉 NEW HIGH SCORE! 🎉',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                            ],

                            _buildStatRow('Score', '${stats.score}', Colors.purple),
                            _buildStatRow('Correct', '${stats.correctAnswers}/${stats.totalQuestions}', Colors.green),
                            _buildStatRow('Accuracy', '${stats.accuracy.toStringAsFixed(1)}%', Colors.blue),
                            _buildStatRow('Grade', stats.grade, Colors.orange),

                            const Divider(height: 32),

                            Text(
                              'High Score: $highScore',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 40),

                      // Buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () {
                              // Restart game (this will stop music and start gameplay music)
                              provider.restartGame();
                              Navigator.pop(context);
                            },
                            icon: const Icon(Icons.refresh),
                            label: const Text('Play Again'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 16,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          ElevatedButton.icon(
                            onPressed: () {
                              // Play button click
                              provider.soundManager.playButtonClick();

                              // Stop results music
                              provider.soundManager.stopBackgroundMusic();

                              // Navigate to home
                              Navigator.popUntil(context, (route) => route.isFirst);

                              // Start menu music after navigation
                              Future.delayed(const Duration(milliseconds: 300), () {
                                provider.soundManager.playBackgroundMusic('menu');
                              });
                            },
                            icon: const Icon(Icons.home),
                            label: const Text('Home'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}