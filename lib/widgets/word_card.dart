import 'package:flutter/material.dart';

class WordCard extends StatefulWidget {
  final String content; // Lo que se muestra inicialmente
  final bool isImpostor;
  final bool showHints;
  final String word;
  final String hint;

  const WordCard({
    super.key,
    required this.content,
    required this.isImpostor,
    required this.showHints,
    required this.word,
    required this.hint,
  });

  @override
  State<WordCard> createState() => _WordCardState();
}

class _WordCardState extends State<WordCard> {
  bool _isFlipped = false;

  @override
  Widget build(BuildContext context) {
    final isImpostor = widget.isImpostor;
    final showHints = widget.showHints;

    // Reverso: lo que se muestra al voltear
    Widget backContent;
    if (isImpostor) {
      if (showHints) {
        backContent = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Image.asset('assets/impostor.png', height: 80, fit: BoxFit.contain),
            const SizedBox(height: 12),
            Text(
              widget.hint,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        );
      } else {
        backContent = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Image.asset('assets/impostor.png', height: 80, fit: BoxFit.contain),
            const SizedBox(height: 12),
          ],
        );
      }
    } else {
      backContent = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'JUGADOR',
            style: TextStyle(fontSize: 18, color: Colors.greenAccent),
          ),
          const SizedBox(height: 12),
          Text(
            widget.word,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      );
    }

    final front = Container(
      key: const ValueKey('front'),
      height: 250,
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.deepPurple.shade400, Colors.deepPurple.shade600],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(
            Icons.lock_outline,
            size: 60,
            color: Colors.white70,
          ),
          SizedBox(height: 20),
          Text(
            'Manten presionado',
            style: TextStyle(
              fontSize: 20,
              color: Colors.white70,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );

    final back = Container(
      key: const ValueKey('back'),
      height: 250,
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.green.shade400, Colors.green.shade600],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Center(child: backContent),
    );

    return GestureDetector(
      onLongPressStart: (_) => setState(() => _isFlipped = true),
      onLongPressEnd: (_) => setState(() => _isFlipped = false),
      child: Card(
        elevation: 10,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: SizedBox(
          height: 250,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Front (oculto) - visible cuando NO está revelado
              AnimatedOpacity(
                opacity: _isFlipped ? 0.0 : 1.0,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: front,
                ),
              ),
              // Back (revelado) - sobrepuesto y visible cuando está revelado
              AnimatedOpacity(
                opacity: _isFlipped ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: back,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
