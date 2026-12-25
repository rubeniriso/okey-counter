/// Lógica de una partida de Okey, sin nada de interfaz.
class Player {
  const Player(this.name, this.color);

  final String name;

  /// Color ARGB.
  final int color;

  Map<String, dynamic> toJson() => {'name': name, 'color': color};

  factory Player.fromJson(Map<String, dynamic> json) =>
      Player(json['name'] as String, json['color'] as int);
}

class Round {
  Round({required this.starter, required this.scores});

  final int starter;
  final List<int> scores;

  Map<String, dynamic> toJson() => {'starter': starter, 'scores': scores};

  factory Round.fromJson(Map<String, dynamic> json) => Round(
    starter: json['starter'] as int,
    scores: (json['scores'] as List).cast<int>(),
  );
}

enum Phase { choosingStarter, playing, finished }

/// Los jugadores están guardados en su orden en la mesa, en el sentido de las
/// agujas del reloj.
class Game {
  Game(this.players)
    : assert(players.length >= minPlayers && players.length <= maxPlayers);

  static const minPlayers = 2;
  static const maxPlayers = 6;

  final List<Player> players;
  final List<Round> rounds = [];
  Phase phase = Phase.choosingStarter;
  int starter = 0;

  /// Turnos ya jugados en la ronda actual.
  int turnsPlayed = 0;

  int get roundNumber => rounds.length + 1;
  int get currentPlayer => (starter + turnsPlayed) % players.length;
  int get nextPlayer => (currentPlayer + 1) % players.length;

  void chooseStarter(int player) {
    if (phase != Phase.choosingStarter) return;
    starter = player;
  }

  void startRound() {
    if (phase != Phase.choosingStarter) return;
    turnsPlayed = 0;
    phase = Phase.playing;
  }

  void nextTurn() {
    if (phase == Phase.playing) turnsPlayed++;
  }

  void undoTurn() {
    if (phase == Phase.playing && turnsPlayed > 0) turnsPlayed--;
  }

  /// Guarda los puntos y propone como siguiente salida al jugador de al lado.
  void endRound(List<int> scores) {
    if (phase != Phase.playing) return;
    _checkScores(scores);
    rounds.add(Round(starter: starter, scores: List.of(scores)));
    starter = (starter + 1) % players.length;
    turnsPlayed = 0;
    phase = Phase.choosingStarter;
  }

  void editRound(int index, List<int> scores) {
    _checkScores(scores);
    rounds[index] = Round(
      starter: rounds[index].starter,
      scores: List.of(scores),
    );
  }

  void finish() {
    if (phase == Phase.choosingStarter && rounds.isNotEmpty) {
      phase = Phase.finished;
    }
  }

  void _checkScores(List<int> scores) {
    if (scores.length != players.length) {
      throw ArgumentError('Falta la puntuación de algún jugador');
    }
  }

  List<int> get totals => [
    for (var i = 0; i < players.length; i++)
      rounds.fold(0, (sum, round) => sum + round.scores[i]),
  ];

  /// Índices de los jugadores, de menos a más puntos.
  List<int> get ranking {
    final t = totals;
    return List.generate(players.length, (i) => i)..sort((a, b) {
      final byScore = t[a].compareTo(t[b]);
      return byScore != 0 ? byScore : a.compareTo(b);
    });
  }

  /// Puesto de un jugador; los empatados comparten puesto.
  int positionOf(int player) {
    final t = totals;
    return 1 + t.where((points) => points < t[player]).length;
  }

  List<int> get winners => [
    for (final i in ranking)
      if (positionOf(i) == 1) i,
  ];

  Map<String, dynamic> toJson() => {
    'players': [for (final p in players) p.toJson()],
    'rounds': [for (final r in rounds) r.toJson()],
    'phase': phase.name,
    'starter': starter,
    'turnsPlayed': turnsPlayed,
  };

  factory Game.fromJson(Map<String, dynamic> json) {
    final game = Game([
      for (final p in json['players'] as List)
        Player.fromJson(p as Map<String, dynamic>),
    ]);
    game.rounds.addAll([
      for (final r in json['rounds'] as List)
        Round.fromJson(r as Map<String, dynamic>),
    ]);
    game.phase = Phase.values.byName(json['phase'] as String);
    game.starter = json['starter'] as int;
    game.turnsPlayed = json['turnsPlayed'] as int;
    return game;
  }
}
