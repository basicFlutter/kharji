import '../../../../core/error/result.dart';
import '../entities/ai_settings.dart';

/// Contract for persisting and loading AI provider configuration locally.
abstract class SettingsRepository {
  Future<Result<AiSettings>> loadSettings();

  Future<Result<void>> saveSettings(AiSettings settings);
}

