abstract class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  const NetworkException(super.message);
}

class ServerException extends AppException {
  const ServerException(super.message);
}

class NotFoundException extends AppException {
  const NotFoundException(super.message);
}

class UnknownException extends AppException {
  const UnknownException(super.message);
}
