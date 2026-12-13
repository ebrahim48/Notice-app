import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Remembers read flags on the device, so they survive an app restart.
///
/// Stored as one JSON map `{ "n_001": true, ... }`. Only flags the server
/// has confirmed are written here; optimistic flags never are.
class ReadStateLocalDataSource {
  const ReadStateLocalDataSource(this._prefs);

  static const _key = 'notices.read_state.v1';

  final SharedPreferences _prefs;

  Map<String, bool> readFlags() {
    final raw = _prefs.getString(_key);
    if (raw == null) return const {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((id, value) => MapEntry(id, value as bool));
    } on Object {
      // A corrupt entry should never block the list; start fresh.
      return const {};
    }
  }

  Future<void> saveReadFlags(Map<String, bool> updates) async {
    final merged = {...readFlags(), ...updates};
    await _prefs.setString(_key, jsonEncode(merged));
  }
}
