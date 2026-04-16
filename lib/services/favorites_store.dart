import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesStore {
  FavoritesStore._();
  static final FavoritesStore instance = FavoritesStore._();

  static const _key = "favorite_program_ids";

  final ValueNotifier<Set<String>> ids = ValueNotifier<Set<String>>(<String>{});
  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
    final list = _prefs!.getStringList(_key) ?? <String>[];
    ids.value = list.toSet();
  }

  bool isFav(String programId) => ids.value.contains(programId);

  Future<void> toggle(String programId) async {
    final current = {...ids.value};
    if (current.contains(programId)) {
      current.remove(programId);
    } else {
      current.add(programId);
    }
    ids.value = current;

    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setStringList(_key, current.toList());
  }

  Future<void> remove(String programId) async {
    final current = {...ids.value}..remove(programId);
    ids.value = current;

    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setStringList(_key, current.toList());
  }
}
