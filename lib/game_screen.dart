import 'package:material_ui/material_ui.dart';

import 'game.dart';
import 'score_screen.dart';
import 'storage.dart';
import 'table_view.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.game});

  final Game game;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  Game get game => widget.game;

  void _update(VoidCallback change) {
    setState(change);
    GameStorage.save(game);
  }

  Future<void> _endRound() async {
    final scores = await Navigator.of(context).push(
      MaterialPageRoute<List<int>>(
        builder: (_) => ScoreScreen(
          players: game.players,
          title: 'Puntos de la ronda ${game.roundNumber}',
        ),
      ),
    );
    if (scores != null && mounted) _update(() => game.endRound(scores));
  }

  Future<void> _editRound(int index) async {
    final scores = await Navigator.of(context).push(
      MaterialPageRoute<List<int>>(
        builder: (_) => ScoreScreen(
          players: game.players,
          title: 'Corregir ronda ${index + 1}',
          initial: game.rounds[index].scores,
        ),
      ),
    );
    if (scores != null && mounted) {
      _update(() => game.editRound(index, scores));
    }
  }

  Future<void> _finish() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Acabar el juego?'),
        content: const Text('Se mostrará el resultado final.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Seguir jugando'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Acabar'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) _update(game.finish);
  }

  @override
  Widget build(BuildContext context) {
    final finished = game.phase == Phase.finished;
    return Scaffold(
      appBar: AppBar(
        title: Text(finished ? 'Resultado final' : 'Ronda ${game.roundNumber}'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                children: switch (game.phase) {
                  Phase.choosingStarter => _choosing(),
                  Phase.playing => _playing(),
                  Phase.finished => _finished(),
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: Column(children: _actions()),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _choosing() {
    final text = Theme.of(context).textTheme;
    return [
      if (game.rounds.isNotEmpty) ...[
        Standings(game: game),
        const SizedBox(height: 24),
      ],
      Text('¿Quién empieza?', style: text.titleLarge),
      const Text('Quien empieza coge una pieza más.'),
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (var i = 0; i < game.players.length; i++)
            ChoiceChip(
              avatar: game.starter == i
                  ? null
                  : Icon(Icons.circle, color: Color(game.players[i].color)),
              label: Text(game.players[i].name),
              selected: game.starter == i,
              onSelected: (_) => _update(() => game.chooseStarter(i)),
            ),
        ],
      ),
      ..._history(),
    ];
  }

  List<Widget> _playing() {
    final text = Theme.of(context).textTheme;
    final current = game.players[game.currentPlayer];
    return [
      Semantics(
        liveRegion: true,
        child: Column(
          children: [
            Text('Le toca a', style: text.titleMedium),
            Text(
              current.name,
              key: const ValueKey('current'),
              textAlign: TextAlign.center,
              style: text.displaySmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            Text(
              game.turnsPlayed == 0
                  ? 'Empieza con una pieza más'
                  : 'Después, ${game.players[game.nextPlayer].name}',
              style: text.bodyLarge,
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      TableView(game: game),
    ];
  }

  List<Widget> _finished() {
    final text = Theme.of(context).textTheme;
    final names = [for (final i in game.winners) game.players[i].name];
    return [
      Icon(
        Icons.emoji_events,
        size: 72,
        color: Theme.of(context).colorScheme.primary,
      ),
      Text(
        names.length == 1 ? '¡Gana ${names.single}!' : '¡Empate!',
        textAlign: TextAlign.center,
        style: text.displaySmall?.copyWith(fontWeight: FontWeight.w700),
      ),
      if (names.length > 1)
        Text(
          'Ganan ${names.take(names.length - 1).join(', ')} y ${names.last}',
          textAlign: TextAlign.center,
          style: text.titleMedium,
        ),
      const SizedBox(height: 24),
      Standings(game: game),
      ..._history(),
    ];
  }

  List<Widget> _history() {
    if (game.rounds.isEmpty) return const [];
    return [
      const SizedBox(height: 24),
      Text('Rondas', style: Theme.of(context).textTheme.titleLarge),
      const Text('Toca una ronda para corregirla.'),
      for (var r = game.rounds.length - 1; r >= 0; r--)
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('Ronda ${r + 1}'),
          subtitle: Text(
            [
              for (var i = 0; i < game.players.length; i++)
                '${game.players[i].name} ${game.rounds[r].scores[i]}',
            ].join(' · '),
          ),
          trailing: const Icon(Icons.edit_outlined),
          onTap: () => _editRound(r),
        ),
    ];
  }

  List<Widget> _actions() => switch (game.phase) {
    Phase.choosingStarter => [
      FilledButton(
        onPressed: () => _update(game.startRound),
        child: Text('Empezar ronda ${game.roundNumber}'),
      ),
      if (game.rounds.isNotEmpty) ...[
        const SizedBox(height: 8),
        OutlinedButton(onPressed: _finish, child: const Text('Acabar juego')),
      ],
    ],
    Phase.playing => [
      FilledButton(
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(80)),
        onPressed: () => _update(game.nextTurn),
        child: const Text('Siguiente turno'),
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: game.turnsPlayed == 0
                  ? null
                  : () => _update(game.undoTurn),
              child: const Text('Deshacer'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton(
              onPressed: _endRound,
              child: const Text('Acabar ronda'),
            ),
          ),
        ],
      ),
    ],
    Phase.finished => [
      FilledButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Volver al inicio'),
      ),
    ],
  };
}

/// Clasificación, de menos a más puntos.
class Standings extends StatelessWidget {
  const Standings({super.key, required this.game});

  final Game game;

  @override
  Widget build(BuildContext context) {
    final totals = game.totals;
    final style = Theme.of(context).textTheme.titleLarge;
    return Column(
      children: [
        for (final i in game.ranking)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: Color(game.players[i].color),
                  foregroundColor: Colors.white,
                  child: Text('${game.positionOf(i)}'),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(game.players[i].name, style: style)),
                Text(
                  '${totals[i]}',
                  key: ValueKey('total$i'),
                  style: style?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
