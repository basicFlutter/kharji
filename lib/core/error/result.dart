import 'failures.dart';

/// Represents the outcome of an operation that can either succeed with [T]
/// or fail with a [Failure].
sealed class Result<T> {
  const Result();

  /// Pattern-matches on the result, invoking [onError] or [onSuccess].
  R fold<R>(
    R Function(Failure failure) onError,
    R Function(T data) onSuccess,
  );
}

/// Successful outcome containing [data].
final class Success<T> extends Result<T> {
  final T data;

  const Success(this.data);

  @override
  R fold<R>(
    R Function(Failure failure) onError,
    R Function(T data) onSuccess,
  ) =>
      onSuccess(data);
}

/// Failed outcome containing [failure].
final class Error<T> extends Result<T> {
  final Failure failure;

  const Error(this.failure);

  @override
  R fold<R>(
    R Function(Failure failure) onError,
    R Function(T data) onSuccess,
  ) =>
      onError(failure);
}

