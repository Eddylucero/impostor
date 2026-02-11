import 'package:flutter/material.dart';
import 'package:impostor/models/category.dart';
import 'package:impostor/widgets/player_card.dart';
import 'package:impostor/screens/game_settings_screen.dart';
import 'package:provider/provider.dart';

import '../main.dart';

class PlayersScreen extends StatefulWidget {
  final Category category;

  const PlayersScreen({super.key, required this.category});

  @override
  State<PlayersScreen> createState() => _PlayersScreenState();
}

class _PlayersScreenState extends State<PlayersScreen> {
  final TextEditingController _playerController = TextEditingController();

  void _addPlayer(BuildContext context) {
    final name = _playerController.text.trim();
    if (name.isNotEmpty) {
      final gameState = Provider.of<GameState>(context, listen: false);

      // Verificar si ya existe
      final exists = gameState.players.any((player) => player.name == name);
      if (!exists) {
        gameState.addPlayer(name);
        _playerController.clear();
      }
    }
  }

  // Función para manejar el reordenamiento
  void _onReorder(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }
      final gameState = Provider.of<GameState>(context, listen: false);
      final item = gameState.players.removeAt(oldIndex);
      gameState.players.insert(newIndex, item);
    });
  }

  @override
  Widget build(BuildContext context) {
    final gameState = Provider.of<GameState>(context);
    final players = gameState.players;
    final colors = [
      Colors.deepPurple,
      Colors.purple,
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.pink,
      Colors.teal,
      Colors.indigo,
    ];

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          'JUGADORES',
          style:
              const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (players.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep,
                  color: Colors.redAccent, size: 28),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    backgroundColor: const Color(0xFF1A1A2E),
                    title: const Text('Eliminar todos',
                        style: TextStyle(color: Colors.white)),
                    content: const Text('¿Borrar todos los jugadores?',
                        style: TextStyle(color: Colors.white70)),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancelar'),
                      ),
                      TextButton(
                        onPressed: () {
                          gameState.clearPlayers();
                          Navigator.pop(context);
                        },
                        child: const Text('Eliminar',
                            style: TextStyle(color: Colors.red)),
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
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: kToolbarHeight + 30),

              // Input para añadir jugadores
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _playerController,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        hintText: 'Nombre del jugador...',
                        hintStyle: const TextStyle(color: Colors.white38),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.05),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide(color: Colors.white12),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: BorderSide(color: Colors.white12),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 18),
                      ),
                      style: const TextStyle(color: Colors.white, fontSize: 18),
                      onSubmitted: (_) => _addPlayer(context),
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () => _addPlayer(context),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                            colors: [Colors.green, Colors.teal]),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                              color: Colors.green.withOpacity(0.3),
                              blurRadius: 8)
                        ],
                      ),
                      child: const Icon(Icons.person_add_alt_1,
                          color: Colors.white),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              if (players.isNotEmpty)
                const Padding(
                  padding: EdgeInsets.only(bottom: 10),
                  child: Text(
                    '↕ Mantén presionado para reordenar',
                    style: TextStyle(
                        color: Colors.white38,
                        fontSize: 12,
                        fontStyle: FontStyle.italic),
                  ),
                ),

              // LISTA REORDENABLE
              Expanded(
                child: players.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.group_add,
                                size: 80, color: Colors.white24),
                            SizedBox(height: 10),
                            Text(
                              '¡Agrega a tus amigos!',
                              style: TextStyle(
                                  fontSize: 18, color: Colors.white38),
                            ),
                          ],
                        ),
                      )
                    : ReorderableListView.builder(
                        proxyDecorator: (child, index, animation) {
                          return Material(
                            color: Colors.transparent,
                            child: child, // Mantiene el estilo al arrastrar
                          );
                        },
                        itemCount: players.length,
                        onReorder: _onReorder,
                        itemBuilder: (context, index) {
                          final player = players[index];
                          return Padding(
                            key: ValueKey(
                                player.id), // Key única necesaria para reorder
                            padding: const EdgeInsets.only(bottom: 12),
                            child: PlayerCard(
                              player: player,
                              color: colors[index % colors.length],
                              onRemove: () => gameState.removePlayer(player.id),
                            ),
                          );
                        },
                      ),
              ),

              // BOTÓN CONTINUAR
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 25),
                child: SizedBox(
                  width: double.infinity,
                  height: 65,
                  child: ElevatedButton(
                    onPressed: players.length >= 3
                        ? () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => GameSettingsScreen(
                                  category: widget.category,
                                ),
                              ),
                            );
                          }
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: players.length >= 3
                          ? Colors.deepPurpleAccent
                          : Colors.white10,
                      disabledBackgroundColor: Colors.white10,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      elevation: 8,
                    ),
                    child: Text(
                      players.length >= 3
                          ? 'CONTINUAR (${players.length})'
                          : 'FALTAN JUGADORES (MÍN. 3)',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color:
                            players.length >= 3 ? Colors.white : Colors.white24,
                      ),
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
