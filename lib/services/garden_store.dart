import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/garden_entry.dart';

/// Holds the user's garden and persists it locally with shared_preferences.
class GardenStore extends ChangeNotifier {
  GardenStore._();

  static final GardenStore instance = GardenStore._();

  static const _prefsKey = 'garden_entries_v1';

  final List<GardenEntry> _entries = [];
  bool _loaded = false;

  bool get isLoaded => _loaded;
  List<GardenEntry> get entries => List.unmodifiable(_entries);
  int get count => _entries.length;

  bool contains(String plantId) =>
      _entries.any((e) => e.plantId == plantId);

  Future<void> load() async {
    if (_loaded) return;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw != null) {
      try {
        final list = jsonDecode(raw) as List<dynamic>;
        _entries
          ..clear()
          ..addAll(list.map(
              (e) => GardenEntry.fromJson(e as Map<String, dynamic>)));
      } catch (_) {
        // Corrupt data — start fresh rather than crash.
      }
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> add(String plantId, {DateTime? plantedOn}) async {
    if (contains(plantId)) return;
    _entries.add(GardenEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      plantId: plantId,
      plantedOn: plantedOn ?? DateTime.now(),
    ));
    await _persist();
    notifyListeners();
  }

  Future<void> remove(String entryId) async {
    _entries.removeWhere((e) => e.id == entryId);
    await _persist();
    notifyListeners();
  }

  Future<void> updatePlantedOn(String entryId, DateTime plantedOn) async {
    final idx = _entries.indexWhere((e) => e.id == entryId);
    if (idx == -1) return;
    _entries[idx] = GardenEntry(
      id: _entries[idx].id,
      plantId: _entries[idx].plantId,
      plantedOn: plantedOn,
    );
    await _persist();
    notifyListeners();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _prefsKey,
      jsonEncode(_entries.map((e) => e.toJson()).toList()),
    );
  }
}
