import 'package:flutter/material.dart';
import 'package:impostor/screens/home_screen.dart';
import 'package:impostor/models/player.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => GameState(),
      child: const ImpostorApp(),
    ),
  );
}

class GameState extends ChangeNotifier {
  List<Player> _players = [];
  String? _selectedCategory;

  List<Player> get players => _players;
  String? get selectedCategory => _selectedCategory;

  void addPlayer(String name) {
    _players.add(Player(id: DateTime.now().toString(), name: name));
    notifyListeners();
  }

  void removePlayer(String id) {
    _players.removeWhere((player) => player.id == id);
    notifyListeners();
  }

  void clearPlayers() {
    _players.clear();
    notifyListeners();
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void resetGame() {
    for (var player in _players) {
      player.isImpostor = false;
      player.votes = 0;
    }
    notifyListeners();
  }
}

class ImpostorApp extends StatelessWidget {
  const ImpostorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'El Impostor',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C5CE7),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
