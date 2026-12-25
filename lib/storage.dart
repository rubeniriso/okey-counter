import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'game.dart';

/// Guarda la última partida en el móvil.
class GameStorage {
  static const _key = 'game';

  static Future<Game?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final text = prefs.getString(_key);
    if (text == null) return null;
    try {
      return Game.fromJson(jsonDecode(text) as Map<String, dynamic>);
    } catch (_) {
      // Una partida guardada ilegible no debe impedir abrir la app.
      return null;
    }
  }

  static Future<void> save(Game game) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(game.toJson()));
  }
}
