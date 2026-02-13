import 'dart:math';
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
  String? _selectedPlayerId;
  bool _votingFinished = false;

  // Variables para el sorteo de inicio
  String? _startingPlayerName;
  bool _isRightSide = true;

  @override
  void initState() {
    super.initState();
    _determineStartOrder();
  }

  void _determineStartOrder() {
    final gameState = Provider.of<GameState>(context, listen: false);
    if (gameState.players.isNotEmpty) {
      final random = Random();
      final randomIndex = random.nextInt(gameState.players.length);
      final randomDirection = random.nextBool();

      setState(() {
        _startingPlayerName = gameState.players[randomIndex].name;
        _isRightSide = randomDirection;
      });
    }
  }

  void _selectPlayer(String playerId) {
    if (_votingFinished) return;
    setState(() {
      _selectedPlayerId = (_selectedPlayerId == playerId) ? null : playerId;
    });
  }

  void _finishVoting() {
    if (_votingFinished) return;
    if (_selectedPlayerId == null) {
      _showNoSelectionAlert();
      return;
    }

    setState(() => _votingFinished = true);

    final gameState = Provider.of<GameState>(context, listen: false);
    for (var player in gameState.players) {
      player.votes = (player.id == _selectedPlayerId) ? 1 : 0;
    }

    Future.delayed(const Duration(milliseconds: 800), () {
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

    // --- USAMOS POPSCOPE PARA CONTROLAR EL BOTÓN FÍSICO DE ATRÁS ---
    return PopScope(
      canPop: false, // Bloquea el retroceso normal
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        // Al intentar regresar, lo mandamos a la raíz (Home)
        Navigator.of(context).popUntil((route) => route.isFirst);
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          title: const Text('VOTACIÓN',
              style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2)),
          centerTitle: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
          // Quitamos el botón de atrás automático de la AppBar
          automaticallyImplyLeading: false,
          actions: [
            // Botón opcional para salir al Home manualmente
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white54),
              onPressed: () =>
                  Navigator.of(context).popUntil((route) => route.isFirst),
            )
          ],
        ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1A1A2E), Color(0xFF16213E), Color(0xFF0F3460)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  _buildTurnOrderCard(),
                  const SizedBox(height: 20),
                  const Text(
                    '¿QUIÉN ES EL IMPOSTOR?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1),
                  ),
                  const SizedBox(height: 15),
                  TimerWidget(
                    initialSeconds: widget.gameTime,
                    onTimerEnd: _finishVoting,
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 15,
                        mainAxisSpacing: 15,
                        childAspectRatio: 1.4,
                      ),
                      itemCount: players.length,
                      itemBuilder: (context, index) {
                        final player = players[index];
                        final isSelected = _selectedPlayerId == player.id;
                        return _buildPlayerItem(player, isSelected);
                      },
                    ),
                  ),
                  _buildActionButton(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTurnOrderCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.07),
        borderRadius: BorderRadius.circular(25),
        border:
            Border.all(color: Colors.cyanAccent.withOpacity(0.2), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.stars_rounded,
                  color: Colors.amberAccent, size: 24),
              const SizedBox(width: 10),
              Text(
                'EMPIEZA: ${_startingPlayerName?.toUpperCase() ?? '...'}',
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: _isRightSide
                  ? Colors.blue.withOpacity(0.2)
                  : Colors.orange.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _isRightSide
                      ? Icons.arrow_forward_rounded
                      : Icons.arrow_back_rounded,
                  color: _isRightSide ? Colors.blueAccent : Colors.orangeAccent,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'TURNO HACIA LA: ${_isRightSide ? "DERECHA" : "IZQUIERDA"}',
                  style: TextStyle(
                      color: _isRightSide
                          ? Colors.blueAccent
                          : Colors.orangeAccent,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerItem(player, isSelected) {
    return GestureDetector(
      onTap: () => _selectPlayer(player.id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.redAccent : Colors.white10,
            width: 2.5,
          ),
          gradient: LinearGradient(
            colors: isSelected
                ? [
                    Colors.red.shade900.withOpacity(0.6),
                    Colors.red.shade700.withOpacity(0.6)
                  ]
                : [
                    Colors.white.withOpacity(0.05),
                    Colors.white.withOpacity(0.08)
                  ],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isSelected ? Icons.gavel_rounded : Icons.person_search_rounded,
              color: isSelected ? Colors.white : Colors.white24,
              size: 28,
            ),
            const SizedBox(height: 8),
            Text(
              player.name.toUpperCase(),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : Colors.white60,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton() {
    return SizedBox(
      width: double.infinity,
      height: 65,
      child: ElevatedButton(
        onPressed: _finishVoting,
        style: ElevatedButton.styleFrom(
          backgroundColor: _selectedPlayerId != null
              ? Colors.redAccent.shade700
              : Colors.white10,
          foregroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: _selectedPlayerId != null ? 10 : 0,
        ),
        child: const Text(
          'EXPULSAR SOSPECHOSO',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  void _showNoSelectionAlert() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('¿QUIÉN ES?',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: const Text(
            'Deben ponerse de acuerdo y elegir a un sospechoso.',
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child:
                const Text('VALE', style: TextStyle(color: Colors.cyanAccent)),
          ),
        ],
      ),
    );
  }
}
