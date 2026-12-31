import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/word_entry.dart';

/// Local offline-first persistence service for Lexivo vocabulary data.
class StorageService {
  StorageService._();

  static const _wordsKey = 'lexivo_words';
  static const _onboardingKey = 'lexivo_onboarding_completed';
  static const _userEmailKey = 'lexivo_user_email';
  static const _userNameKey = 'lexivo_user_name';

  static Future<List<WordEntry>> loadWords() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_wordsKey);
    if (raw == null || raw.isEmpty) return [];

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => WordEntry.fromJson(Map<String, Object?>.from(item as Map)))
        .toList();
  }

  static Future<void> saveWords(List<WordEntry> words) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(words.map((w) => w.toJson()).toList());
    await prefs.setString(_wordsKey, encoded);
  }

  static Future<bool> hasCompletedOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardingKey) ?? false;
  }

  static Future<void> setOnboardingCompleted([bool completed = true]) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingKey, completed);
  }

  static Future<String?> getUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(_userEmailKey);
    if (email == null || email.isEmpty) return null;
    return email;
  }

  static Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString(_userNameKey);
    if (name == null || name.isEmpty) return null;
    return name;
  }

  static Future<void> saveUserEmail(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userEmailKey, email.trim());
  }

  static Future<void> saveUserProfile({
    required String name,
    required String email,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userNameKey, name.trim());
    await prefs.setString(_userEmailKey, email.trim());
  }

  static Future<void> clearUserSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userEmailKey);
    await prefs.remove(_userNameKey);
  }
}
