class Player {
  final String id;
  final String name;
  bool isImpostor;
  int votes;

  Player({
    required this.id,
    required this.name,
    this.isImpostor = false,
    this.votes = 0,
  });
}
