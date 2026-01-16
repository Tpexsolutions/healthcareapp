// failure.dart
// - Failure class definitions
// - Error handling classes
// - Custom failure types

abstract class Failure {
  final String message;
  /// Failure.
  const Failure([this.message = '']);
}

/// UnknownFailure.
class UnknownFailure extends Failure {
  /// UnknownFailure.
  const UnknownFailure([super.message = 'Unknown error']);
}

sealed class Either<L, R> {
  /// Either.
  const Either();
}

/// Left.
class Left<L, R> extends Either<L, R> {
  final L value;
  /// Left.
  const Left(this.value);
}

/// Right.
class Right<L, R> extends Either<L, R> {
  final R value;
  /// Right.
  const Right(this.value);
}

