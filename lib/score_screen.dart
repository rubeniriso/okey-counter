import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'game.dart';

/// Pide los puntos de cada jugador y devuelve la lista al guardar.
class ScoreScreen extends StatefulWidget {
  const ScoreScreen({
    super.key,
    required this.players,
    required this.title,
    this.initial,
  });

  final List<Player> players;
  final String title;
  final List<int>? initial;

  @override
  State<ScoreScreen> createState() => _ScoreScreenState();
}

class _ScoreScreenState extends State<ScoreScreen> {
  final _form = GlobalKey<FormState>();
  late final _fields = [
    for (var i = 0; i < widget.players.length; i++)
      TextEditingController(text: widget.initial?[i].toString() ?? ''),
  ];

  @override
  void dispose() {
    for (final c in _fields) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    Navigator.of(context).pop([for (final c in _fields) int.parse(c.text)]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SafeArea(
        child: Form(
          key: _form,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Pulsa «Ha terminado» en quien cerró la ronda '
                        'para ponerle 0.',
                      ),
                      const SizedBox(height: 16),
                      for (var i = 0; i < widget.players.length; i++) _row(i),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: FilledButton(
                  onPressed: _save,
                  child: const Text('Guardar puntos'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(int i) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: TextFormField(
            key: ValueKey('score$i'),
            controller: _fields[i],
            keyboardType: const TextInputType.numberWithOptions(signed: true),
            inputFormatters: [
              TextInputFormatter.withFunction(
                (before, after) => RegExp(r'^-?\d{0,5}$').hasMatch(after.text)
                    ? after
                    : before,
              ),
            ],
            textInputAction: i == widget.players.length - 1
                ? TextInputAction.done
                : TextInputAction.next,
            validator: (value) =>
                int.tryParse(value ?? '') == null ? 'Escribe los puntos' : null,
            decoration: InputDecoration(
              labelText: widget.players[i].name,
              border: const OutlineInputBorder(),
              prefixIcon: Icon(
                Icons.circle,
                color: Color(widget.players[i].color),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: TextButton(
            key: ValueKey('zero$i'),
            onPressed: () => _fields[i].text = '0',
            child: const Text('Ha terminado'),
          ),
        ),
      ],
    ),
  );
}
