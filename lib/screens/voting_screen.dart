import 'package:flutter/material.dart';
import 'package:impostor/models/category.dart';
import 'package:impostor/models/word.dart';
import 'package:impostor/widgets/timer_widget.dart';
import 'package:impostor/screens/result_screen.dart';
import 'package:provider/provider.dart';

import '../main.dart';

class VotingScreen extends StatefulWidget {
  final Category category;
  final Word word;
  final int gameTime;

  const VotingScreen({
    super.key,
    required this.category,
    required this.word,
    required this.gameTime,
  });

  @override
  State<VotingScreen> createState() => _VotingScreenState();
}

class _VotingScreenState extends State<VotingScreen> {
  final Map<String, int> _votes = {};
  bool _votingFinished = false;
  int _totalVotesCast = 0;
  bool _noVotesSnackbarShown = false;

  void _voteForPlayer(String playerId) {
    final gameState = Provider.of<GameState>(context, listen: false);
    final maxVotes = gameState.players.length;
    if (_totalVotesCast >= maxVotes) {
      if (!_noVotesSnackbarShown) {
        _noVotesSnackbarShown = true;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('No quedan votos disponibles'),
          duration: Duration(milliseconds: 1000),
        ));
        // reset flag after a short delay so message can appear again later
        Future.delayed(const Duration(seconds: 2), () {
          _noVotesSnackbarShown = false;
        });
      }
      return;
    }

    setState(() {
      _votes[playerId] = (_votes[playerId] ?? 0) + 1;
      _totalVotesCast++;
    });
  }

  void _finishVoting() {
    // Validar que al menos se haya votado a alguien
    if (_totalVotesCast == 0) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Votos insuficientes'),
          content: const Text('Debes votar al menos a un jugador antes de finalizar.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Entendido'),
            ),
          ],
        ),
      );
      return;
    }

    setState(() {
      _votingFinished = true;
    });

    // Actualizar votos en el estado global
    final gameState = Provider.of<GameState>(context, listen: false);
    for (var player in gameState.players) {
      player.votes = _votes[player.id] ?? 0;
    }

    // Encontrar al jugador más votado
    String mostVotedId = '';
    int maxVotes = 0;

    for (final entry in _votes.entries) {
      if (entry.value > maxVotes) {
        maxVotes = entry.value;
        mostVotedId = entry.key;
      }
    }

    // Navegar a resultados después de 2 segundos
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => ResultScreen(
            category: widget.category,
            word: widget.word,
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final gameState = Provider.of<GameState>(context);
    final players = gameState.players;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Discusión y Votación'),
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
            children: [
              const Text(
                '¿Quién es el impostor?',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Discutan y luego voten',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 20),
              TimerWidget(
                initialSeconds: widget.gameTime,
                onTimerEnd: _finishVoting,
              ),
              const SizedBox(height: 30),
              Expanded(
                child: players.isEmpty
                    ? const Center(
                        child: Text(
                          'No hay jugadores',
                          style: TextStyle(color: Colors.white, fontSize: 20),
                        ),
                      )
                    : GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 15,
                          mainAxisSpacing: 15,
                          childAspectRatio: 1.5,
                        ),
                        itemCount: players.length,
                        itemBuilder: (context, index) {
                          final player = players[index];
                          final votes = _votes[player.id] ?? 0;

                          return Material(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(15),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(15),
                              onTap: () => _voteForPlayer(player.id),
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: votes > 0
                                        ? [Colors.red.shade600, Colors.red.shade800]
                                        : [Colors.deepPurple.shade600, Colors.purple.shade600],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: Stack(
                                  children: [
                                    Center(
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            player.name,
                                            style: const TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                          if (votes > 0)
                                            Text(
                                              '$votes',
                                              style: const TextStyle(
                                                fontSize: 18,
                                                color: Colors.yellow,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    if (votes > 0)
                                      Positioned(
                                        top: 10,
                                        right: 10,
                                        child: Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: const BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Colors.red,
                                          ),
                                          child: Text(
                                            votes.toString(),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: _finishVoting,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade600,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text(
                    'FINALIZAR VOTACIÓN',
                    style: TextStyle(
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
