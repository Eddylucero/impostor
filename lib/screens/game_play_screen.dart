import 'package:flutter/material.dart';
import 'package:impostor/models/category.dart';
import 'package:impostor/models/word.dart';
import 'package:impostor/screens/voting_screen.dart';
import 'package:impostor/widgets/word_card.dart';
import 'package:provider/provider.dart';

import '../main.dart';

class GamePlayScreen extends StatefulWidget {
  final Category category;
  final Word word;
  final bool showHints;
  final int gameTime;

  const GamePlayScreen({
    super.key,
    required this.category,
    required this.word,
    required this.showHints,
    required this.gameTime,
  });

  @override
  State<GamePlayScreen> createState() => _GamePlayScreenState();
}

class _GamePlayScreenState extends State<GamePlayScreen> {
  int _currentPlayerIndex = 0;
  bool _gameFinished = false;

  void _nextPlayer() {
    final gameState = Provider.of<GameState>(context, listen: false);
    final players = gameState.players;

    if (_currentPlayerIndex < players.length - 1) {
      setState(() {
        _currentPlayerIndex++;
      });
    } else {
      // Aquí activamos el estado final y limpiamos la interfaz
      setState(() {
        _gameFinished = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final gameState = Provider.of<GameState>(context);
    final players = gameState.players;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 500),
            child: _gameFinished
                ? _buildFinishedUI() // Si terminó, muestra solo el mensaje final
                : _buildPlayerUI(
                    players), // Si no, muestra la tarjeta del jugador
          ),
        ),
      ),
    );
  }

  // Interfaz que se muestra mientras los jugadores pasan el cel
  Widget _buildPlayerUI(List players) {
    final currentPlayer = players[_currentPlayerIndex];
    final isImpostor = currentPlayer.isImpostor;

    return Column(
      key: const ValueKey('playerUI'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          currentPlayer.name,
          style: const TextStyle(
            fontSize: 42,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          '👇 Mantén presionado para revelar',
          style: TextStyle(
            fontSize: 16,
            color: Colors.white70,
            fontStyle: FontStyle.italic,
          ),
        ),
        const SizedBox(height: 30),
        WordCard(
          content: isImpostor && widget.showHints
              ? widget.word.hint
              : widget.word.text,
          isImpostor: isImpostor,
          showHints: widget.showHints,
          word: widget.word.text,
          hint: widget.word.hint,
        ),
        const SizedBox(height: 50),
        SizedBox(
          width: double.infinity,
          height: 65,
          child: ElevatedButton(
            onPressed: _nextPlayer,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepPurple.shade600,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 10,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                    _currentPlayerIndex < players.length - 1
                        ? Icons.navigate_next
                        : Icons.check_circle_outline,
                    size: 30),
                const SizedBox(width: 10),
                Text(
                  _currentPlayerIndex < players.length - 1
                      ? 'PASAR A ${players[_currentPlayerIndex + 1].name.toUpperCase()}'
                      : 'FINALIZAR RONDA',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 15),
        Text(
          'Jugador ${_currentPlayerIndex + 1} de ${players.length}',
          style: const TextStyle(color: Colors.white54),
        ),
      ],
    );
  }

  // Interfaz limpia cuando todos terminaron de ver la palabra
  Widget _buildFinishedUI() {
    return Column(
      key: const ValueKey('finishedUI'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.people_alt, size: 100, color: Colors.greenAccent),
        const SizedBox(height: 20),
        const Text(
          'Todos han visto',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 15),
        const Text(
          'Nadie más debe ver la pantalla.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 18,
            color: Colors.white70,
          ),
        ),
        const SizedBox(height: 50),
        SizedBox(
          width: double.infinity,
          height: 70,
          child: ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => VotingScreen(
                    category: widget.category,
                    word: widget.word,
                    gameTime: widget.gameTime,
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade600,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 12,
            ),
            child: const Text(
              'EMPEZAR JUEGO',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
