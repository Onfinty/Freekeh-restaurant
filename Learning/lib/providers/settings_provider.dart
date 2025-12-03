// lib/providers/settings_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:onfinty_store/services/hive_service.dart';

class AppSettings {
  final bool notificationsEnabled;
  final bool emailNotifications;
  final bool pushNotifications;
  final bool darkMode;
  final String language;

  AppSettings({
    this.notificationsEnabled = true,
    this.emailNotifications = true,
    this.pushNotifications = true,
    this.darkMode = false,
    this.language = 'English',
  });

  AppSettings copyWith({
    bool? notificationsEnabled,
    bool? emailNotifications,
    bool? pushNotifications,
    bool? darkMode,
    String? language,
  }) {
    return AppSettings(
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      emailNotifications: emailNotifications ?? this.emailNotifications,
      pushNotifications: pushNotifications ?? this.pushNotifications,
      darkMode: darkMode ?? this.darkMode,
      language: language ?? this.language,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'notificationsEnabled': notificationsEnabled,
      'emailNotifications': emailNotifications,
      'pushNotifications': pushNotifications,
      'darkMode': darkMode,
      'language': language,
    };
  }

  factory AppSettings.fromMap(Map<String, dynamic> map) {
    return AppSettings(
      notificationsEnabled: map['notificationsEnabled'] ?? true,
      emailNotifications: map['emailNotifications'] ?? true,
      pushNotifications: map['pushNotifications'] ?? true,
      darkMode: map['darkMode'] ?? false,
      language: map['language'] ?? 'English',
    );
  }
}

class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier() : super(AppSettings()) {
    _loadSettings();
  }

  void _loadSettings() {
    final data = HiveService.loadSetting('appSettings');
    if (data != null) {
      state = AppSettings.fromMap(Map<String, dynamic>.from(data));
    }
  }

  Future<void> _saveSettings() async {
    await HiveService.saveSetting('appSettings', state.toMap());
  }

  void toggleNotifications(bool value) {
    state = state.copyWith(notificationsEnabled: value);
    _saveSettings();
  }

  void toggleEmailNotifications(bool value) {
    state = state.copyWith(emailNotifications: value);
    _saveSettings();
  }

  void togglePushNotifications(bool value) {
    state = state.copyWith(pushNotifications: value);
    _saveSettings();
  }

  void toggleDarkMode(bool value) {
    state = state.copyWith(darkMode: value);
    _saveSettings();
  }

  void changeLanguage(String language) {
    state = state.copyWith(language: language);
    _saveSettings();
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  return SettingsNotifier();
});