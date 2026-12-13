import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/ai_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/local/settings_local_datasource.dart';

/// SharedPreferences-backed implementation of [SettingsRepository].
class SettingsRepositoryImpl implements SettingsRepository {
  final SettingsLocalDatasource _localDatasource;

  SettingsRepositoryImpl({required SettingsLocalDatasource localDatasource})
      : _localDatasource = localDatasource;

  @override
  Future<Result<AiSettings>> loadSettings() async {
    try {
      final settings = await _localDatasource.loadSettings();
      return Success(settings);
    } catch (_) {
      return const Error(DatabaseFailure('خطا در بارگذاری تنظیمات.'));
    }
  }

  @override
  Future<Result<void>> saveSettings(AiSettings settings) async {
    try {
      await _localDatasource.saveSettings(settings);
      return const Success(null);
    } catch (_) {
      return const Error(DatabaseFailure('خطا در ذخیره تنظیمات.'));
    }
  }
}

