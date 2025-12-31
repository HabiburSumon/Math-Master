
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../game_mode.dart';
import '../../game_provider.dart';
import 'game_setup_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Start menu music
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<GameProvider>(context, listen: false)
          .soundManager
          .playBackgroundMusic('menu');
    });

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.purple.shade400,
              Colors.blue.shade400,
              Colors.teal.shade300,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              _buildHeader(context),

              // Game modes grid
              Expanded(
                child: _buildGameModesGrid(context),
              ),
              _buildCopyright()
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Title (one line)
              const Text(
                '🧮 Math Master',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      color: Colors.black26,
                      offset: Offset(2, 2),
                      blurRadius: 4,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              // Sound controls (below text)
              _buildSoundControls(context),
            ],
          ),

          const SizedBox(height: 8),
          Text(
            'Learn Math Through Fun!',
            style: TextStyle(
              fontSize: 18,
              color: Colors.white.withOpacity(0.9),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSoundControls(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, provider, child) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Sound
            Row(
              children: [
                IconButton(
                  icon: Icon(
                    provider.isSoundEnabled
                        ? Icons.volume_up
                        : Icons.volume_off,
                    color: Colors.white,
                    size: 26,
                  ),
                  onPressed: provider.toggleSound,
                ),
                Text(
                  'Sound',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),

            const SizedBox(width: 20),

            // Music
            Row(
              children: [
                IconButton(
                  icon: Icon(
                    provider.isMusicEnabled
                        ? Icons.music_note
                        : Icons.music_off,
                    color: Colors.white,
                    size: 26,
                  ),
                  onPressed: provider.toggleMusic,
                ),
                Text(
                  'Music',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }


  Widget _buildGameModesGrid(BuildContext context) {
    final modes = [
      GameMode.addition,
      GameMode.subtraction,
      GameMode.multiplication,
      GameMode.division,
      GameMode.mixed,
      GameMode.quickMath,
      GameMode.timesTables,
      GameMode.sequencePattern,
      GameMode.comparison,
      GameMode.counting,
      GameMode.wordProblems,
      GameMode.missingNumber,
      GameMode.trueOrFalse,
      GameMode.memory,
    ];

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(20),
      ),
      child: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.1,
        ),
        itemCount: modes.length,
        itemBuilder: (context, index) {
          return _buildGameModeCard(context, modes[index]);
        },
      ),
    );
  }

  Widget _buildGameModeCard(BuildContext context, GameMode mode) {
    final config = GameConfig(mode: mode);

    return InkWell(
      onTap: () {
        Provider.of<GameProvider>(context, listen: false)
            .soundManager
            .playButtonClick();

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => GameSetupScreen(mode: mode),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _getGradientColors(mode),
          ),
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
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              config.modeIcon,
              style: const TextStyle(fontSize: 40),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                config.modeName,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Color> _getGradientColors(GameMode mode) {
    switch (mode) {
      case GameMode.addition:
        return [Colors.green.shade400, Colors.green.shade600];
      case GameMode.subtraction:
        return [Colors.orange.shade400, Colors.orange.shade600];
      case GameMode.multiplication:
        return [Colors.blue.shade400, Colors.blue.shade600];
      case GameMode.division:
        return [Colors.purple.shade400, Colors.purple.shade600];
      case GameMode.mixed:
        return [Colors.pink.shade400, Colors.pink.shade600];
      case GameMode.quickMath:
        return [Colors.yellow.shade600, Colors.orange.shade600];
      case GameMode.sequencePattern:
        return [Colors.indigo.shade400, Colors.indigo.shade600];
      case GameMode.comparison:
        return [Colors.teal.shade400, Colors.teal.shade600];
      case GameMode.counting:
        return [Colors.cyan.shade400, Colors.cyan.shade600];
      case GameMode.timesTables:
        return [Colors.deepPurple.shade400, Colors.deepPurple.shade600];
      case GameMode.wordProblems:
        return [Colors.brown.shade400, Colors.brown.shade600];
      case GameMode.missingNumber:
        return [Colors.red.shade400, Colors.red.shade600];
      case GameMode.trueOrFalse:
        return [Colors.lime.shade600, Colors.lime.shade800];
      case GameMode.memory:
        return [Colors.deepOrange.shade400, Colors.deepOrange.shade600];
    }
  }
  Widget _buildCopyright() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 6),
      child: Text(
        '© Habibur Sumon',
        style: TextStyle(
          fontSize: 14,
          color: Colors.white.withOpacity(0.8),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}