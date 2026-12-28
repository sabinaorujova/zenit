sealed class Failure implements Exception {
  const Failure(this.messageKey);

  final String messageKey;
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.messageKey);
}

final class NetworkFailure extends Failure {
  const NetworkFailure() : super('errors.network');
}

final class UnknownFailure extends Failure {
  const UnknownFailure() : super('errors.unknown');
}
