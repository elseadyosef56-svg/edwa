import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:muslim_libya/core/constants/hive_constants.dart';

class AppSettings {
  final bool isDarkMode;
  final String language;
  final bool notificationsEnabled;
  final String adhanSound;
  final bool preAdhanAlert;
  final bool downloadAudio;
  final String calculationMethod;
  final String madhab;

  const AppSettings({
    this.isDarkMode = false,
    this.language = 'ar',
    this.notificationsEnabled = true,
    this.adhanSound = 'alafasy',
    this.preAdhanAlert = true,
    this.downloadAudio = false,
    this.calculationMethod = 'egyptian',
    this.madhab = 'hanafi',
  });

  AppSettings copyWith({
    bool? isDarkMode,
    String? language,
    bool? notificationsEnabled,
    String? adhanSound,
    bool? preAdhanAlert,
    bool? downloadAudio,
    String? calculationMethod,
    String? madhab,
  }) {
    return AppSettings(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      language: language ?? this.language,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      adhanSound: adhanSound ?? this.adhanSound,
      preAdhanAlert: preAdhanAlert ?? this.preAdhanAlert,
      downloadAudio: downloadAudio ?? this.downloadAudio,
      calculationMethod: calculationMethod ?? this.calculationMethod,
      madhab: madhab ?? this.madhab,
    );
  }
}

class SettingsNotifier extends StateNotifier<AppSettings> {
  late Box _box;

  SettingsNotifier() : super(const AppSettings()) {
    _loadSettings();
  }

  void _loadSettings() {
    _box = Hive.box(HiveConstants.settingsBox);
    state = AppSettings(
      isDarkMode: _box.get(HiveConstants.isDarkMode, defaultValue: false),
      language: _box.get(HiveConstants.language, defaultValue: 'ar'),
      notificationsEnabled: _box.get(HiveConstants.notificationsEnabled, defaultValue: true),
      adhanSound: _box.get(HiveConstants.adhanSound, defaultValue: 'alafasy'),
      preAdhanAlert: _box.get(HiveConstants.preAdhanAlert, defaultValue: true),
      downloadAudio: _box.get(HiveConstants.downloadAudio, defaultValue: false),
      calculationMethod: _box.get(HiveConstants.calculationMethod, defaultValue: 'egyptian'),
      madhab: _box.get(HiveConstants.madhab, defaultValue: 'hanafi'),
    );
  }

  Future<void> toggleDarkMode() async {
    state = state.copyWith(isDarkMode: !state.isDarkMode);
    await _box.put(HiveConstants.isDarkMode, state.isDarkMode);
  }

  Future<void> setLanguage(String lang) async {
    state = state.copyWith(language: lang);
    await _box.put(HiveConstants.language, lang);
  }

  Future<void> toggleNotifications() async {
    state = state.copyWith(notificationsEnabled: !state.notificationsEnabled);
    await _box.put(HiveConstants.notificationsEnabled, state.notificationsEnabled);
  }

  Future<void> setAdhanSound(String sound) async {
    state = state.copyWith(adhanSound: sound);
    await _box.put(HiveConstants.adhanSound, sound);
  }

  Future<void> togglePreAdhanAlert() async {
    state = state.copyWith(preAdhanAlert: !state.preAdhanAlert);
    await _box.put(HiveConstants.preAdhanAlert, state.preAdhanAlert);
  }

  Future<void> toggleDownloadAudio() async {
    state = state.copyWith(downloadAudio: !state.downloadAudio);
    await _box.put(HiveConstants.downloadAudio, state.downloadAudio);
  }

  Future<void> setCalculationMethod(String method) async {
    state = state.copyWith(calculationMethod: method);
    await _box.put(HiveConstants.calculationMethod, method);
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>(
  (ref) => SettingsNotifier(),
);
