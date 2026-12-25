import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:okey_counter/game.dart';

Game newGame() => Game([
  for (final name in ['Sena', 'Pedro', 'Manolo', 'Rubén']) Player(name, 0),
]);

void main() {
  test('el ejemplo: dos rondas y gana quien menos puntos tiene', () {
    final game = newGame();
    for (var i = 0; i < 2; i++) {
      game.startRound();
      game.endRound([20, 30, 40, 0]);
    }
    game.finish();
    expect(game.totals, [40, 60, 80, 0]);
    expect(game.phase, Phase.finished);
    expect(game.winners, [3]);
    expect(game.ranking, [3, 0, 1, 2]);
  });

  test('el turno avanza desde quien empieza, da la vuelta y se deshace', () {
    final game = newGame()
      ..chooseStarter(2)
      ..startRound();
    final seen = <int>[];
    for (var i = 0; i < 5; i++) {
      seen.add(game.currentPlayer);
      game.nextTurn();
    }
    expect(seen, [2, 3, 0, 1, 2]);
    game.undoTurn();
    expect(game.currentPlayer, 2);
  });

  test('la ronda siguiente la empieza el jugador de al lado', () {
    final game = newGame()
      ..chooseStarter(3)
      ..startRound()
      ..nextTurn()
      ..endRound([1, 2, 3, 0]);
    expect(game.starter, 0);
    expect(game.currentPlayer, 0);
  });

  test('empate, correcciones y puntuaciones incompletas', () {
    final game = newGame()..startRound();
    expect(() => game.endRound([1, 2]), throwsArgumentError);
    game.endRound([5, 0, 9, 0]);
    expect(game.winners, [1, 3]);
    expect(game.positionOf(0), 3);
    game.editRound(0, [0, 7, 9, 8]);
    expect(game.winners, [0]);
  });

  test('no se puede acabar sin rondas ni a mitad de una', () {
    final game = newGame()..finish();
    expect(game.phase, Phase.choosingStarter);
    game
      ..startRound()
      ..finish();
    expect(game.phase, Phase.playing);
  });

  test('se guarda y se recupera igual', () {
    final game = newGame()
      ..startRound()
      ..endRound([20, 30, 40, 0])
      ..startRound()
      ..nextTurn();
    final copy = Game.fromJson(
      jsonDecode(jsonEncode(game.toJson())) as Map<String, dynamic>,
    );
    expect(copy.toJson(), game.toJson());
    expect(copy.currentPlayer, 2);
  });
}
