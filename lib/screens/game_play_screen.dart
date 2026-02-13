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

class _GamePlayScreenState extends State<GamePlayScreen>
    with SingleTickerProviderStateMixin {
  int _currentPlayerIndex = 0;
  bool _gameFinished = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.2, 0.0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOutCubic,
      ),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _nextPlayer() {
    final gameState = Provider.of<GameState>(context, listen: false);
    final players = gameState.players;

    if (_currentPlayerIndex == players.length - 1) {
      // Para el último jugador, primero hacemos la animación de salida
      _animationController.reverse().then((_) {
        // UNA VEZ que termina la animación, cambiamos el estado
        setState(() {
          _gameFinished = true;
        });
        // Y luego hacemos la animación de entrada para la pantalla final
        _animationController.forward();
      });
    } else {
      _animationController.reverse().then((_) {
        setState(() {
          _currentPlayerIndex++;
        });
        _animationController.forward();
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
            transitionBuilder: (Widget child, Animation<double> animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.1, 0.0),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  )),
                  child: child,
                ),
              );
            },
            child: _gameFinished ? _buildFinishedUI() : _buildPlayerUI(players),
          ),
        ),
      ),
    );
  }

  Widget _buildPlayerUI(List players) {
    final currentPlayer = players[_currentPlayerIndex];
    final isImpostor = currentPlayer.isImpostor;

    return FadeTransition(
      key: const ValueKey('playerUI'),
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animación del nombre con efecto de rebote
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.8, end: 1.0),
              duration: const Duration(milliseconds: 400),
              curve: Curves.elasticOut,
              builder: (context, scale, child) {
                return Transform.scale(
                  scale: scale,
                  child: child,
                );
              },
              child: Text(
                currentPlayer.name,
                style: const TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),

            const SizedBox(height: 10),

            // Texto con fade
            const AnimatedOpacity(
              opacity: 1.0,
              duration: Duration(milliseconds: 500),
              child: Text(
                '👇 Mantén presionado para revelar',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white70,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),

            const SizedBox(height: 30),

            // WordCard con animación de escala
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.9, end: 1.0),
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOutBack,
              builder: (context, scale, child) {
                return Transform.scale(
                  scale: scale,
                  child: child,
                );
              },
              child: WordCard(
                content: isImpostor && widget.showHints
                    ? widget.word.hint
                    : widget.word.text,
                isImpostor: isImpostor,
                showHints: widget.showHints,
                word: widget.word.text,
                hint: widget.word.hint,
              ),
            ),

            const SizedBox(height: 50),

            // Botón con efecto de brillo
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 800),
              builder: (context, value, child) {
                return Container(
                  width: double.infinity,
                  height: 65,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.deepPurple.withOpacity(0.3 * value),
                        blurRadius: 20 * value,
                        spreadRadius: 5 * value,
                      ),
                    ],
                  ),
                  child: child,
                );
              },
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

            // Contador con animación
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Jugador ${_currentPlayerIndex + 1} de ${players.length}',
                style: const TextStyle(color: Colors.white54),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFinishedUI() {
    return FadeTransition(
      key: const ValueKey('finishedUI'),
      opacity: _fadeAnimation,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icono estático (sin animación de rotación)
          const Icon(
            Icons.people_alt,
            size: 100,
            color: Colors.greenAccent,
          ),

          const SizedBox(height: 20),

          // Texto principal con fade
          const AnimatedOpacity(
            opacity: 1.0,
            duration: Duration(milliseconds: 800),
            child: Text(
              'Todos han visto la palabra',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ),

          const SizedBox(height: 15),

          // Texto secundario con fade (solo opacidad, sin delay complicado)
          const AnimatedOpacity(
            opacity: 1.0,
            duration: Duration(milliseconds: 800),
            child: Text(
              'Nadie más debe ver la pantalla.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                color: Colors.white70,
              ),
            ),
          ),

          const SizedBox(height: 50),

          // Botón con efecto de escala simple
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.9, end: 1.0),
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutBack,
            builder: (context, scale, child) {
              return Transform.scale(
                scale: scale,
                child: Container(
                  width: double.infinity,
                  height: 70,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.green.withOpacity(0.3),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: child,
                ),
              );
            },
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
      ),
    );
  }
}
