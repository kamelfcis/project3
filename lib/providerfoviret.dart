import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'model.dart';

class FavoriteProvider extends ChangeNotifier {
  List<Beach> favoriteBeaches = [];
  bool _loaded = false;
  bool isLoading = false;

  /// 🔑 token
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("token");
  }

  /// ⭐ check favorite
  bool isFavorite(Beach beach) {
    return favoriteBeaches.any((b) => b.id == beach.id);
  }

  /// ❤️ toggle favorite (PROTECTED)
  Future<void> toggleFavorite(Beach beach) async {
    final token = await getToken();

    // 🚨 منع الاستخدام بدون login
    if (token == null) return;

    final isFav = isFavorite(beach);

    // 🔥 optimistic update
    if (isFav) {
      favoriteBeaches.removeWhere((b) => b.id == beach.id);
    } else {
      favoriteBeaches.add(beach);
    }

    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse(
          "https://beachflow-app-final-production.up.railway.app/api/favorites/toggle",
        ),
        headers: {
          "Authorization": "Bearer $token",
          "Accept": "application/json",
          "Content-Type": "application/json",
        },
        body: jsonEncode({"beachId": beach.id}),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception("Toggle failed");
      }
    } catch (e) {
      // 🔄 rollback safe
      if (isFav) {
        favoriteBeaches.add(beach);
      } else {
        favoriteBeaches.removeWhere((b) => b.id == beach.id);
      }

      notifyListeners();
    }
  }

  /// 📥 load favorites
  Future<void> loadFavorites({bool forceRefresh = false}) async {
    if (_loaded && !forceRefresh) return;

    isLoading = true;
    notifyListeners();

    try {
      final token = await getToken();

      // 🚨 لو مفيش login
      if (token == null) {
        favoriteBeaches.clear();
        _loaded = false;
        return;
      }

      final response = await http.get(
        Uri.parse(
          "https://beachflow-app-final-production.up.railway.app/api/favorites",
        ),
        headers: {
          "Authorization": "Bearer $token",
          "Accept": "application/json",
        },
      );

      if (response.statusCode == 200) {
        final List data = json.decode(response.body);

        favoriteBeaches =
            data.map((e) => Beach.fromJson(e["beach"])).toList();

        _loaded = true;
      }
    } catch (e) {
      print("Error loading favorites: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// 🧹 clear on logout
  void clearFavorites() {
    favoriteBeaches.clear();
    _loaded = false;
    notifyListeners();
  }
}
