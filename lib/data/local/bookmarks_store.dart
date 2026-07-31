import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

const _kBookmarksKey = 'kannadaBookmarks';

class BookmarksNotifier extends StateNotifier<List<BookmarkedPhrase>> {
  BookmarksNotifier() : super(const []) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kBookmarksKey);
    if (raw == null) return;
    try {
      final list = jsonDecode(raw) as List;
      state = list
          .whereType<Map>()
          .map((e) => BookmarkedPhrase.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {}
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kBookmarksKey,
      jsonEncode(state.map((e) => e.toJson()).toList()),
    );
  }

  bool isBookmarked(String nativeScript) =>
      state.any((b) => b.nativeScript == nativeScript);

  Future<void> save(BookmarkedPhrase phrase) async {
    if (isBookmarked(phrase.nativeScript)) return;
    state = [...state, phrase];
    await _persist();
  }

  Future<void> remove(String nativeScript) async {
    state = state.where((b) => b.nativeScript != nativeScript).toList();
    await _persist();
  }
}

final bookmarksProvider =
    StateNotifierProvider<BookmarksNotifier, List<BookmarkedPhrase>>((ref) {
  return BookmarksNotifier();
});
