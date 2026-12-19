import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'scholarship.dart';

/// Saves the list on the device, so it works with no internet.
class ScholarshipStore {
  static const _key = 'scholarships_v1';

  Future<List<Scholarship>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    final data = jsonDecode(raw) as List<dynamic>;
    return data
        .map((e) => Scholarship.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> save(List<Scholarship> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key, jsonEncode(items.map((s) => s.toJson()).toList()));
  }
}
