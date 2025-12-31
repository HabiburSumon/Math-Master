import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../game_mode.dart';
import '../../game_provider.dart';
import 'game_play_screen.dart';

class GameSetupScreen extends StatefulWidget {
  final GameMode mode;

  const GameSetupScreen({Key? key, required this.mode}) : super(key: key);

  @override
  State<GameSetupScreen> createState() => _GameSetupScreenState();
}

class _GameSetupScreenState extends State<GameSetupScreen> {
  DifficultyLevel _selectedDifficulty = DifficultyLevel.easy;
  int _questionsCount = 10;

  @override
  Widget build(BuildContext context) {
    final config = GameConfig(mode: widget.mode);

    return Scaffold(
      appBar: AppBar(
        title: Text('${config.modeIcon} ${config.modeName}'),
        backgroundColor: Colors.purple,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.purple.shade100, Colors.blue.shade50],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Difficulty selection
                _buildSection(
                  'Select Difficulty',
                  Column(
                    children: [
                      _buildDifficultyButton(DifficultyLevel.easy, '🟢 Easy', 'Ages 5-7'),
                      const SizedBox(height: 12),
                      _buildDifficultyButton(DifficultyLevel.medium, '🟡 Medium', 'Ages 8-10'),
                      const SizedBox(height: 12),
                      _buildDifficultyButton(DifficultyLevel.hard, '🔴 Hard', 'Ages 11+'),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Questions count
                _buildSection(
                  'Number of Questions',
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildCountButton(5),
                      const SizedBox(width: 12),
                      _buildCountButton(10),
                      const SizedBox(width: 12),
                      _buildCountButton(15),
                      const SizedBox(width: 12),
                      _buildCountButton(20),
                    ],
                  ),
                ),

                const Spacer(),

                // Start button
                ElevatedButton(
                  onPressed: _startGame,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 8,
                  ),
                  child: const Text(
                    'START GAME',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, Widget child) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.purple,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildDifficultyButton(DifficultyLevel level, String label, String subtitle) {
    final isSelected = _selectedDifficulty == level;

    return InkWell(
      onTap: () {
        Provider.of<GameProvider>(context, listen: false)
            .soundManager
            .playButtonClick();
        setState(() => _selectedDifficulty = level);
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? Colors.purple.shade100 : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.purple : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
              color: Colors.purple,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCountButton(int count) {
    final isSelected = _questionsCount == count;

    return InkWell(
      onTap: () {
        Provider.of<GameProvider>(context, listen: false)
            .soundManager
            .playButtonClick();
        setState(() => _questionsCount = count);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.purple : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          count.toString(),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }

  void _startGame() async {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);

    // Play button click
    gameProvider.soundManager.playButtonClick();

    final config = GameConfig(
      mode: widget.mode,
      difficulty: _selectedDifficulty,
      questionsCount: _questionsCount,
    );

    await gameProvider.initGame(config);

    if (mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const GamePlayScreen(),
        ),
      );
    }
  }
}