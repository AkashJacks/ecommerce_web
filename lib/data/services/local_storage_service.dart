import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  LocalStorageService._();
  static final LocalStorageService instance = LocalStorageService._();

  SharedPreferences? _prefs;

  Future<SharedPreferences> get prefs async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  Future<bool> setString(String key, String value) async {
    final p = await prefs;
    return p.setString(key, value);
  }

  Future<String?> getString(String key) async {
    final p = await prefs;
    return p.getString(key);
  }

  Future<bool> setBool(String key, bool value) async {
    final p = await prefs;
    return p.setBool(key, value);
  }

  Future<bool?> getBool(String key) async {
    final p = await prefs;
    return p.getBool(key);
  }

  Future<bool> setJsonList(String key, List<Map<String, dynamic>> list) async {
    final p = await prefs;
    final jsonString = jsonEncode(list);
    return p.setString(key, jsonString);
  }

  Future<List<Map<String, dynamic>>?> getJsonList(String key) async {
    final p = await prefs;
    final jsonString = p.getString(key);
    if (jsonString == null || jsonString.isEmpty) return null;
    try {
      final decoded = jsonDecode(jsonString);
      if (decoded is List) {
        return decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  Future<bool> setJsonObject(String key, Map<String, dynamic> json) async {
    final p = await prefs;
    return p.setString(key, jsonEncode(json));
  }

  Future<Map<String, dynamic>?> getJsonObject(String key) async {
    final p = await prefs;
    final jsonString = p.getString(key);
    if (jsonString == null || jsonString.isEmpty) return null;
    try {
      final decoded = jsonDecode(jsonString);
      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  Future<bool> remove(String key) async {
    final p = await prefs;
    return p.remove(key);
  }

  Future<bool> clear() async {
    final p = await prefs;
    return p.clear();
  }
}
