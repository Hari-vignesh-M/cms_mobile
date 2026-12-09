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
