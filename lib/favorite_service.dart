
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_service.dart';

class FavoriteService {
  static Future<List<String>> getFavorites() async {
    final username = await AuthService.getCurrentUser();

    if (username == null) return [];

    final prefs = await SharedPreferences.getInstance();
    final key = 'favorites_$username';

    final data = prefs.getString(key);

    if (data == null) return [];

    return List<String>.from(jsonDecode(data));
  }

  static Future<bool> isFavorite(String animeId) async {
    final favorites = await getFavorites();
    return favorites.contains(animeId);
  }

  static Future<void> toggleFavorite(String animeId) async {
    final username = await AuthService.getCurrentUser();

    if (username == null) return;

    final prefs = await SharedPreferences.getInstance();
    final key = 'favorites_$username';

    final favorites = await getFavorites();

    if (favorites.contains(animeId)) {
      favorites.remove(animeId);
    } else {
      favorites.add(animeId);
    }

    await prefs.setString(
      key,
      jsonEncode(favorites),
    );
  }

  static Future<void> removeFavorite(String animeId) async {
    final username = await AuthService.getCurrentUser();

    if (username == null) return;

    final prefs = await SharedPreferences.getInstance();
    final key = 'favorites_$username';

    final favorites = await getFavorites();
    favorites.remove(animeId);

    await prefs.setString(
      key,
      jsonEncode(favorites),
    );
  }
}
