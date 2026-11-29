import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/search_history_model.dart';

/// Service untuk menyimpan data lokal via SharedPreferences:
/// kota terakhir dan riwayat pencarian.
class StorageService {
  static const String _lastCityKey = 'last_city';
  static const String _historyKey = 'search_history';
  static const String defaultCity = 'Makassar';
  static const int maxHistory = 30;

  // ---------------- Kota terakhir ----------------
  Future<String> getLastCity() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_lastCityKey) ?? defaultCity;
  }

  Future<void> saveLastCity(String city) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastCityKey, city);
  }

  // ---------------- Riwayat pencarian ----------------
  Future<List<SearchHistoryItem>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_historyKey) ?? [];
    final items = <SearchHistoryItem>[];
    for (final s in raw) {
      try {
        items.add(
          SearchHistoryItem.fromJson(jsonDecode(s) as Map<String, dynamic>),
        );
      } catch (_) {
        // Lewati entri yang rusak.
      }
    }
    return items;
  }

  /// Tambah ke riwayat (paling baru di atas). Kota yang sama tidak
  /// diduplikasi, hanya dipindah ke atas dan diperbarui datanya.
  Future<void> addToHistory(SearchHistoryItem item) async {
    final items = await getHistory();
    items.removeWhere((e) => e.city.toLowerCase() == item.city.toLowerCase());
    items.insert(0, item);
    await _saveHistory(items.take(maxHistory).toList());
  }

  Future<void> removeFromHistory(String city) async {
    final items = await getHistory();
    items.removeWhere((e) => e.city.toLowerCase() == city.toLowerCase());
    await _saveHistory(items);
  }

  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_historyKey);
  }

  Future<void> _saveHistory(List<SearchHistoryItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _historyKey,
      items.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }
}
