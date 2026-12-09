/// Base error type surfaced by repositories to view models.
class AppException implements Exception {
  const AppException(this.message);
  final String message;

  @override
  String toString() => message;
}

class NotFoundException extends AppException {
  const NotFoundException([
    super.message = 'The requested record was not found.',
  ]);
}

class ValidationException extends AppException {
  const ValidationException(super.message);
}

/// No connection, timeout, or the server could not be reached.
class NetworkException extends AppException {
  const NetworkException([
    super.message = 'No internet connection. Please check your network.',
  ]);
}

/// The server answered with a 5xx or an unexpected payload.
class ServerException extends AppException {
  const ServerException([
    super.message = 'The server had a problem. Please try again shortly.',
  ]);
}

/// 401 / 403: the session expired or the user may not do this.
class UnauthorizedException extends AppException {
  const UnauthorizedException([
    super.message = 'Your session has expired. Please sign in again.',
  ]);
}
