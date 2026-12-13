import '../errors/app_exception.dart';
import '../errors/failure.dart';

/// The outcome of a repository call: either data or a [Failure].
///
/// Use a `switch` to handle both cases; the compiler checks it is exhaustive:
/// ```dart
/// switch (result) {
///   case Success(:final data, :final fromCache): ...
///   case Failed(:final failure): ...
/// }
/// ```
sealed class Result<T> {
  const Result();
}

final class Success<T> extends Result<T> {
  const Success(this.data, {this.fromCache = false});

  final T data;

  /// True when [data] came from local storage instead of the network.
  final bool fromCache;
}

final class Failed<T> extends Result<T> {
  const Failed(this.failure);

  final Failure failure;
}

/// Runs [action] and converts any thrown error to a [Failed] result.
Future<Result<T>> guardResult<T>(
  Future<T> Function() action, {
  required String fallbackMessage,
}) async {
  try {
    return Success(await action());
  } on AppException catch (error) {
    return Failed(Failure.fromException(error));
  } catch (_) {
    return Failed(Failure(message: fallbackMessage));
  }
}
