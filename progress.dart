import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data.dart';

/// Campaign progress: stars per level and the last opening used
/// (the book warns that repeating the same opening sounds mechanical).
class Progress extends ChangeNotifier {
  static final Progress i = Progress();
  final Map<String, int> stars = {};
  String? lastOpening;

  Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      for (final s in scenarios) {
        stars[s.id] = p.getInt('stars_${s.id}') ?? 0;
      }
      lastOpening = p.getString('lastOpening');
    } catch (_) {}
    notifyListeners();
  }

  bool unlocked(int index) =>
      index == 0 || (stars[scenarios[index - 1].id] ?? 0) >= 1;

  Future<void> record(String id, int earned, String? opening) async {
    await Future<void>.delayed(Duration.zero);
    if (earned > (stars[id] ?? 0)) stars[id] = earned;
    lastOpening = opening;
    notifyListeners();
    try {
      final p = await SharedPreferences.getInstance();
      await p.setInt('stars_$id', stars[id] ?? 0);
      if (opening != null) await p.setString('lastOpening', opening);
    } catch (_) {}
  }
}
