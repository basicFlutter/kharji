/// Base class for all domain and data layer failures.
sealed class Failure {
  /// Human-readable Persian message suitable for UI display.
  final String message;

  const Failure(this.message);
}

/// Failure when reading from or writing to the local SQLite database.
class DatabaseFailure extends Failure {
  const DatabaseFailure([
    super.message = 'خطا در ذخیره‌سازی اطلاعات محلی.',
  ]);
}

/// Failure when the device is offline or a network request times out.
class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'خطا در ارتباط با سرور، اینترنت خود را بررسی کنید.',
  ]);
}

/// Failure returned by the AI API (e.g. invalid API key, quota, 5xx).
class ServerFailure extends Failure {
  final int? statusCode;

  const ServerFailure(super.message, {this.statusCode});
}

/// Failure when the AI response cannot be parsed into valid expenses.
class InvalidAiResponseFailure extends Failure {
  const InvalidAiResponseFailure([
    super.message = 'نتونستم هزینه رو تشخیص بدم، واضح‌تر بگو یا تایپ کن.',
  ]);
}

/// Failure when the user has not configured an API key yet.
class MissingApiKeyFailure extends Failure {
  const MissingApiKeyFailure([
    super.message = 'لطفاً ابتدا کلید API را در تنظیمات وارد کنید.',
  ]);
}

/// Failure when microphone permission is denied or permanently denied.
class PermissionFailure extends Failure {
  final bool isPermanentlyDenied;

  const PermissionFailure(
    super.message, {
    this.isPermanentlyDenied = false,
  });
}

/// Failure when recorded audio is too short or silent.
class ShortAudioFailure extends Failure {
  const ShortAudioFailure([
    super.message = 'صدایی ضبط نشد، لطفاً دوباره تلاش کنید.',
  ]);
}

/// Failure for invalid user input or validation errors.
class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

