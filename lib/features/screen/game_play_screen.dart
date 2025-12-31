import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../game_provider.dart';
import 'game_result_screen.dart';


class GamePlayScreen extends StatefulWidget {
  const GamePlayScreen({Key? key}) : super(key: key);

  @override
  State<GamePlayScreen> createState() => _GamePlayScreenState();
}

class _GamePlayScreenState extends State<GamePlayScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<GameProvider>(context, listen: false).startGame();
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        final result = await _showQuitDialog();
        return result ?? false;
      },
      child: Scaffold(
        body: Consumer<GameProvider>(
          builder: (context, provider, child) {
            if (provider.gameState == GameState.completed) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const GameResultsScreen(),
                  ),
                );
              });
            }

            return Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.blue.shade300, Colors.purple.shade200],
                ),
              ),
              child: SafeArea(
                child: Column(
                  children: [
                    _buildHeader(provider),
                    Expanded(
                      child: _buildQuestionArea(provider),
                    ),
                    _buildAnswerButtons(provider),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(GameProvider provider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Question progress
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.blue,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${provider.currentQuestionIndex + 1}/${provider.questions.length}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),

          // Score
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.amber,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(Icons.star, color: Colors.white, size: 20),
                const SizedBox(width: 4),
                Text(
                  '${provider.stats.score}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),

          // Quit button
          IconButton(
            icon: const Icon(Icons.close, color: Colors.red),
            onPressed: () => _showQuitDialog(),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionArea(GameProvider provider) {
    final question = provider.currentQuestion;
    if (question == null) return const SizedBox();

    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Question text
          Text(
            question.question,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.purple,
            ),
          ),

          // Hint button
          if (question.hint != null) ...[
            const SizedBox(height: 20),
            TextButton.icon(
              onPressed: () => provider.toggleHint(),
              icon: Icon(provider.showHint ? Icons.lightbulb : Icons.lightbulb_outline),
              label: Text(provider.showHint ? 'Hide Hint' : 'Show Hint'),
            ),
          ],

          // Hint text
          if (provider.showHint && question.hint != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.yellow.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '💡 ${question.hint}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ],

          // Feedback (correct/wrong)
          if (provider.isCorrect != null) ...[
            const SizedBox(height: 20),
            _buildFeedback(provider.isCorrect!),
          ],
        ],
      ),
    );
  }

  Widget _buildFeedback(bool isCorrect) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isCorrect ? Colors.green.shade100 : Colors.red.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isCorrect ? Icons.check_circle : Icons.cancel,
            color: isCorrect ? Colors.green : Colors.red,
            size: 32,
          ),
          const SizedBox(width: 12),
          Text(
            isCorrect ? 'Correct! 🎉' : 'Try again! 💪',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isCorrect ? Colors.green.shade800 : Colors.red.shade800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnswerButtons(GameProvider provider) {
    final question = provider.currentQuestion;
    if (question == null) return const SizedBox();

    return Container(
      padding: const EdgeInsets.all(20),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 2.5,
        ),
        itemCount: question.options.length,
        itemBuilder: (context, index) {
          return _buildAnswerButton(
            provider,
            question.options[index],
          );
        },
      ),
    );
  }

  Widget _buildAnswerButton(GameProvider provider, String answer) {
    final isSelected = provider.selectedAnswer == answer;
    final isCorrect = provider.isCorrect;

    Color backgroundColor;
    if (isSelected && isCorrect != null) {
      backgroundColor = isCorrect ? Colors.green : Colors.red;
    } else {
      backgroundColor = Colors.white;
    }

    return ElevatedButton(
      onPressed: provider.gameState == GameState.playing
          ? () => provider.submitAnswer(answer)
          : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: isSelected && isCorrect != null ? Colors.white : Colors.purple,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        elevation: 4,
      ),
      child: Text(
        answer,
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Future<bool?> _showQuitDialog() {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Quit Game?'),
        content: const Text('Your progress will be lost. Are you sure?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Continue Playing'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context, true);
              Navigator.pop(context);
            },
            child: const Text('Quit'),
          ),
        ],
      ),
    );
  }
}


