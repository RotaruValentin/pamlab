import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

abstract class AppStorage {
  Future<Map<String, dynamic>?> read();
  Future<void> write(Map<String, dynamic> data);
}

class LocalAppStorage implements AppStorage {
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();
  static const _key = 'pamlab.personal_data.v1';

  @override
  Future<Map<String, dynamic>?> read() async {
    final value = await _preferences.getString(_key);
    return value == null ? null : jsonDecode(value) as Map<String, dynamic>;
  }

  @override
  Future<void> write(Map<String, dynamic> data) =>
      _preferences.setString(_key, jsonEncode(data));
}
