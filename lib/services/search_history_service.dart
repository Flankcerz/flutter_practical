import 'package:shared_preferences/shared_preferences.dart';

/// Завдання 1: історія пошуку в SharedPreferences.
class SearchHistoryService {
  static const _key = 'search_history';
  static const maxItems = 10;

  Future<List<String>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    return List<String>.of(prefs.getStringList(_key) ?? const []);
  }

  Future<void> add(String query) async {
    final value = query.trim();
    if (value.isEmpty) return;

    final items = await getAll();
    items.remove(value); // без дублікатів
    items.insert(0, value); // новий запит на початок
    await _save(items.take(maxItems).toList());
  }

  Future<void> remove(String query) async {
    final items = await getAll();
    items.remove(query);
    await _save(items);
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  Future<void> _save(List<String> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, items);
  }
}
