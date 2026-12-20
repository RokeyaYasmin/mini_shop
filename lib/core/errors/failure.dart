sealed class Failure {
  const Failure(this.message);

  final String message;
}

class NetworkFailure extends Failure {
  const NetworkFailure()
    : super('No internet connection. Please check your network and try again.');
}

class ServerFailure extends Failure {
  const ServerFailure(this.statusCode)
    : super('Something went wrong on the server. Please try again.');

  final int? statusCode;
}

class UnknownFailure extends Failure {
  const UnknownFailure() : super('Something went wrong. Please try again.');
}
