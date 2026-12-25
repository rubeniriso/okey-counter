import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'game.dart';

/// La mesa vista desde arriba. El primer jugador está arriba y los demás
/// siguen en el sentido de las agujas del reloj.
class TableView extends StatelessWidget {
  const TableView({super.key, required this.game});

  final Game game;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final n = game.players.length;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: AspectRatio(
          aspectRatio: 1,
          child: Stack(
            alignment: Alignment.center,
            children: [
              FractionallySizedBox(
                widthFactor: 0.56,
                heightFactor: 0.56,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: scheme.surfaceContainerHighest,
                  ),
                  child: Icon(
                    Icons.rotate_right,
                    size: 64,
                    color: scheme.onSurfaceVariant,
                    semanticLabel: 'Sentido de las agujas del reloj',
                  ),
                ),
              ),
              for (var i = 0; i < n; i++)
                Align(
                  alignment: Alignment(
                    sin(2 * pi * i / n),
                    -cos(2 * pi * i / n),
                  ),
                  child: _Seat(
                    player: game.players[i],
                    active: game.currentPlayer == i,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Seat extends StatelessWidget {
  const _Seat({required this.player, required this.active});

  final Player player;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 104,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      decoration: BoxDecoration(
        color: Color(player.color),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          width: 5,
          color: active
              ? Theme.of(context).colorScheme.onSurface
              : Colors.transparent,
        ),
      ),
      child: Text(
        player.name,
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: Colors.white,
          fontWeight: active ? FontWeight.w800 : FontWeight.w500,
        ),
      ),
    );
  }
}
