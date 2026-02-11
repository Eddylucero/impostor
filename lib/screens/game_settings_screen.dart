import 'dart:math';

import 'package:flutter/material.dart';
import 'package:impostor/main.dart';
import 'package:impostor/models/category.dart';
import 'package:impostor/screens/game_play_screen.dart';
import 'package:provider/provider.dart';

class GameSettingsScreen extends StatefulWidget {
  final Category category;

  const GameSettingsScreen({
    super.key,
    required this.category,
  });

  @override
  State<GameSettingsScreen> createState() => _GameSettingsScreenState();
}

class _GameSettingsScreenState extends State<GameSettingsScreen> {
  bool _showHints = true;
  int _gameTime = 120;

  @override
  Widget build(BuildContext context) {
    final gameState = Provider.of<GameState>(context);
    final players = gameState.players;
    final hasEnoughPlayers = players.length >= 3;
    final hasWords = widget.category.words.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración del Juego'),
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Ajustes del juego',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Jugadores: ${players.length}',
                style: TextStyle(
                  fontSize: 16,
                  color: players.length >= 3 ? Colors.green : Colors.red,
                ),
              ),
              const SizedBox(height: 20),
              Card(
                color: Colors.white.withOpacity(0.1),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Activar pistas',
                            style: TextStyle(fontSize: 18, color: Colors.white),
                          ),
                          Switch(
                            value: _showHints,
                            onChanged: (value) {
                              setState(() {
                                _showHints = value;
                              });
                            },
                            activeColor: Colors.green,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _showHints
                            ? '✅ El impostor verá una pista para ayudarle a adivinar'
                            : '❌ El impostor no verá pista',
                        style: const TextStyle(
                            fontSize: 14, color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Card(
                color: Colors.white.withOpacity(0.1),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tiempo de discusión',
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
                      const SizedBox(height: 10),
                      Slider(
                        value: _gameTime.toDouble(),
                        min: 60,
                        max: 300,
                        divisions: 4,
                        label: '${_gameTime ~/ 60} min ${_gameTime % 60} seg',
                        onChanged: (value) {
                          setState(() {
                            _gameTime = value.toInt();
                          });
                        },
                        activeColor: Colors.green,
                        inactiveColor: Colors.deepPurple,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('1 min',
                              style: TextStyle(color: Colors.white70)),
                          Text('2 min',
                              style: TextStyle(color: Colors.white70)),
                          Text('3 min',
                              style: TextStyle(color: Colors.white70)),
                          Text('4 min',
                              style: TextStyle(color: Colors.white70)),
                          Text('5 min',
                              style: TextStyle(color: Colors.white70)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              if (!hasEnoughPlayers)
                Card(
                  color: Colors.red.withOpacity(0.2),
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Row(
                      children: [
                        const Icon(Icons.warning, color: Colors.red),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'Se necesitan al menos 3 jugadores',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (!hasWords)
                Card(
                  color: Colors.orange.withOpacity(0.2),
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Row(
                      children: [
                        const Icon(Icons.warning, color: Colors.orange),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'La categoría no tiene palabras',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: hasEnoughPlayers && hasWords
                      ? () {
                          final random = Random();

                          // Elegir al impostor al azar
                          final impostorIndex = random.nextInt(players.length);
                          final impostor = players[impostorIndex];

                          // Marcar al impostor
                          for (var player in players) {
                            player.isImpostor = (player.id == impostor.id);
                          }

                          // Elegir palabra al azar
                          final wordIndex =
                              random.nextInt(widget.category.words.length);
                          final selectedWord = widget.category.words[wordIndex];

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => GamePlayScreen(
                                category: widget.category,
                                word: selectedWord,
                                showHints: _showHints,
                                gameTime: _gameTime,
                              ),
                            ),
                          );
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: hasEnoughPlayers && hasWords
                        ? Colors.green.shade600
                        : Colors.grey.shade700,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: Text(
                    hasEnoughPlayers && hasWords
                        ? 'COMENZAR JUEGO'
                        : !hasEnoughPlayers
                            ? 'MÍNIMO 3 JUGADORES'
                            : 'CATEGORÍA SIN PALABRAS',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
