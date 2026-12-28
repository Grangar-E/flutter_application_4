import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class Storage {
  static SharedPreferences? _prefs;
  static const key = 'lab4_data';
  static String? error;

  static Future<void> init() async {
    try {
      _prefs = await SharedPreferences.getInstance();
    } catch (e) {
      error = 'Хранилище недоступно. Изменения останутся только в памяти.';
    }
  }

  static Map<String, dynamic>? read() {
    final text = _prefs?.getString(key);
    if (text == null) return null;
    return jsonDecode(text);
  }

  static Future<void> write(Map<String, dynamic> data) async {
    try {
      final ok = await _prefs?.setString(key, jsonEncode(data));
      if (ok != true) error = 'Не удалось сохранить данные на устройстве';
    } catch (e) {
      error = 'Не удалось сохранить данные на устройстве';
    }
  }
}
