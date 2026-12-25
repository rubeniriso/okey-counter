import 'package:material_ui/material_ui.dart';

import 'game.dart';
import 'game_screen.dart';
import 'setup_screen.dart';
import 'storage.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Game? _saved;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final game = await GameStorage.load();
    if (!mounted) return;
    setState(() {
      _saved = game;
      _loading = false;
    });
  }

  Future<void> _openGame(Game game) async {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => GameScreen(game: game)));
    await _load();
  }

  Future<void> _newGame() async {
    final saved = _saved;
    if (saved != null && saved.phase != Phase.finished) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('¿Empezar otra partida?'),
          content: const Text(
            'La partida a medias se perderá cuando crees la nueva.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Nueva partida'),
            ),
          ],
        ),
      );
      if (ok != true || !mounted) return;
    }
    final game = await Navigator.of(context).push(
      MaterialPageRoute<Game>(
        builder: (_) => SetupScreen(previousPlayers: saved?.players),
      ),
    );
    if (game != null && mounted) await _openGame(game);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final saved = _saved;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Text(
                'Okey',
                textAlign: TextAlign.center,
                style: text.displayLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                'Contador de turnos y puntos',
                textAlign: TextAlign.center,
                style: text.titleMedium,
              ),
              const Spacer(),
              if (!_loading) ...[
                if (saved != null) ...[
                  FilledButton(
                    onPressed: () => _openGame(saved),
                    child: Text(
                      saved.phase == Phase.finished
                          ? 'Ver última partida'
                          : 'Continuar partida',
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: _newGame,
                    child: const Text('Nueva partida'),
                  ),
                ] else
                  FilledButton(
                    onPressed: _newGame,
                    child: const Text('Nueva partida'),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
