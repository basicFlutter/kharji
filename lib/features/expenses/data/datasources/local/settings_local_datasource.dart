import 'package:shared_preferences/shared_preferences.dart';

import '../../../domain/entities/ai_settings.dart';

/// Local storage datasource for [AiSettings] backed by SharedPreferences.
class SettingsLocalDatasource {
  static const String _providerKey = 'ai_provider';
  static const String _modelKey = 'ai_model';
  static const String _apiKeyKey = 'ai_api_key';

  /// Loads persisted settings or returns [AiSettings.defaults].
  Future<AiSettings> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final provider = AiProvider.fromName(prefs.getString(_providerKey));
    final storedModel = prefs.getString(_modelKey)?.trim();
    final apiKey = prefs.getString(_apiKeyKey) ?? '';

    return AiSettings(
      provider: provider,
      model: (storedModel != null && storedModel.isNotEmpty)
          ? storedModel
          : provider.defaultModel,
      apiKey: apiKey,
    );
  }

  /// Persists [settings] to SharedPreferences.
  Future<void> saveSettings(AiSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_providerKey, settings.provider.name);
    await prefs.setString(_modelKey, settings.model.trim());
    await prefs.setString(_apiKeyKey, settings.apiKey.trim());
  }
}

