import 'package:material_ui/material_ui.dart';

import 'game.dart';
import 'storage.dart';

/// Un color distinto para cada asiento.
const playerColors = [
  0xFFC62828, // rojo
  0xFF1565C0, // azul
  0xFF2E7D32, // verde
  0xFFB45309, // naranja
  0xFF7B1FA2, // morado
  0xFF37474F, // gris
];

/// Pide los jugadores y devuelve la partida creada.
class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key, this.previousPlayers});

  /// Para no volver a escribir los nombres de la última partida.
  final List<Player>? previousPlayers;

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  late int _count = widget.previousPlayers?.length ?? 4;
  late final _names = [
    for (var i = 0; i < Game.maxPlayers; i++)
      TextEditingController(
        text: i < (widget.previousPlayers?.length ?? 0)
            ? widget.previousPlayers![i].name
            : '',
      ),
  ];

  @override
  void dispose() {
    for (final c in _names) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _create() async {
    final names = [
      for (var i = 0; i < _count; i++)
        _names[i].text.trim().isEmpty
            ? 'Jugador ${i + 1}'
            : _names[i].text.trim(),
    ];
    if (names.map((n) => n.toLowerCase()).toSet().length != names.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hay dos jugadores con el mismo nombre.')),
      );
      return;
    }
    final game = Game([
      for (var i = 0; i < _count; i++) Player(names[i], playerColors[i]),
    ]);
    await GameStorage.save(game);
    if (mounted) Navigator.of(context).pop(game);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Nueva partida')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                children: [
                  Text('Número de jugadores', style: text.titleMedium),
                  const SizedBox(height: 8),
                  SegmentedButton<int>(
                    showSelectedIcon: false,
                    segments: [
                      for (var n = Game.minPlayers; n <= Game.maxPlayers; n++)
                        ButtonSegment(value: n, label: Text('$n')),
                    ],
                    selected: {_count},
                    onSelectionChanged: (s) => setState(() => _count = s.first),
                  ),
                  const SizedBox(height: 24),
                  Text('Nombres', style: text.titleMedium),
                  const Text(
                    'En el orden en que estáis sentados, '
                    'en el sentido de las agujas del reloj.',
                  ),
                  const SizedBox(height: 12),
                  for (var i = 0; i < _count; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: TextField(
                        key: ValueKey('name$i'),
                        controller: _names[i],
                        maxLength: 14,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: i == _count - 1
                            ? TextInputAction.done
                            : TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: 'Jugador ${i + 1}',
                          counterText: '',
                          border: const OutlineInputBorder(),
                          prefixIcon: Icon(
                            Icons.circle,
                            color: Color(playerColors[i]),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: FilledButton(
                onPressed: _create,
                child: const Text('Crear partida'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
