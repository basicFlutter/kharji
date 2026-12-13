import 'package:flutter/foundation.dart';

import '../../domain/entities/ai_settings.dart';
import '../../domain/repositories/settings_repository.dart';

/// State manager for AI provider, model, and API key settings.
class SettingsProvider extends ChangeNotifier {
  final SettingsRepository _settingsRepository;

  SettingsProvider({required SettingsRepository settingsRepository})
      : _settingsRepository = settingsRepository;

  AiSettings _settings = AiSettings.defaults();
  bool _isLoading = false;
  String? _errorMessage;

  AiSettings get settings => _settings;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasApiKey => _settings.hasApiKey;

  /// Loads settings from local storage.
  Future<void> loadSettings() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _settingsRepository.loadSettings();
    result.fold(
      (failure) => _errorMessage = failure.message,
      (loaded) => _settings = loaded,
    );

    _isLoading = false;
    notifyListeners();
  }

  /// Persists updated [newSettings] locally.
  Future<bool> saveSettings(AiSettings newSettings) async {
    _errorMessage = null;
    final normalized = newSettings.copyWith(
      model: newSettings.model.trim().isEmpty
          ? newSettings.provider.defaultModel
          : newSettings.model.trim(),
      apiKey: newSettings.apiKey.trim(),
    );

    final result = await _settingsRepository.saveSettings(normalized);
    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
      (_) {
        _settings = normalized;
        notifyListeners();
        return true;
      },
    );
  }
}

