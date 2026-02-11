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
      setState(() {
        _gameFinished = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final gameState = Provider.of<GameState>(context);
    final players = gameState.players;

    if (players.isEmpty || _currentPlayerIndex >= players.length) {
      return Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: const Center(
            child: Text(
              'Error: No hay jugadores',
              style: TextStyle(color: Colors.white, fontSize: 24),
            ),
          ),
        ),
      );
    }

    final currentPlayer = players[_currentPlayerIndex];
    final isImpostor = currentPlayer.isImpostor;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Instrucciones'),
                  content: Text(
                    isImpostor
                        ? 'Eres el IMPOSTOR \n\nSolo ves una pista. Intenta adivinar la palabra sin que te descubran.'
                        : 'Eres un JUGADOR \n\nVes la palabra completa. Habla sobre ella sin mencionarla directamente.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Entendido'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // SOLO NOMBRE DEL JUGADOR ARRIBA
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
                '👇 Mantenga presionado para revelar',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white70,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 10),

              // Tarjeta con la palabra/pista
              WordCard(
                // Si es impostor y hay pistas activadas, muestra pista
                // Si no, muestra palabra completa
                content: isImpostor && widget.showHints
                    ? widget.word.hint
                    : widget.word.text,
                isImpostor: isImpostor,
                showHints: widget.showHints,
                word: widget.word.text,
                hint: widget.word.hint,
              ),
              const SizedBox(height: 30),

              // Instrucción

              const SizedBox(height: 30),

              if (!_gameFinished)
                Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: ElevatedButton(
                        onPressed: _nextPlayer,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple.shade600,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.navigate_next, size: 30),
                            const SizedBox(width: 10),
                            Text(
                              _currentPlayerIndex < players.length - 1
                                  ? 'Pasar a ${players[_currentPlayerIndex + 1].name}'
                                  : 'Finalizar ronda',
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
                    const SizedBox(height: 10),
                    Text(
                      'Jugador ${_currentPlayerIndex + 1} de ${players.length}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),

              if (_gameFinished)
                Column(
                  children: [
                    const Text(
                      '¡Todos han visto!',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Ahora comienza la discusión',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.white70,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: double.infinity,
                      height: 60,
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
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        child: const Text(
                          'INICIAR DISCUSIÓN Y VOTACIÓN',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
