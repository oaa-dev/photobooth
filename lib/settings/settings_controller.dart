import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/booth_settings.dart';

class SettingsController extends ChangeNotifier {
  SettingsController._(this._preferences, this._settings);

  static const _storageKey = 'booth_settings';
  final SharedPreferences _preferences;
  BoothSettings _settings;

  BoothSettings get value => _settings;

  static Future<SettingsController> load(SharedPreferences preferences) async {
    final storedValue = preferences.getString(_storageKey);
    if (storedValue == null) {
      return SettingsController._(preferences, const BoothSettings());
    }

    try {
      final decoded = jsonDecode(storedValue) as Map<String, dynamic>;
      return SettingsController._(preferences, BoothSettings.fromJson(decoded));
    } on FormatException {
      return SettingsController._(preferences, const BoothSettings());
    }
  }

  Future<void> update(BoothSettings next) async {
    _settings = next;
    notifyListeners();
    await _preferences.setString(_storageKey, jsonEncode(next.toJson()));
  }
}
