/// Raised by the auth datasource for Firebase Auth problems. `code` carries the
/// FirebaseAuthException code so it can be mapped to a friendly message.
class AuthException implements Exception {
  final String message;
  final String? code;
  const AuthException({required this.message, this.code});

  @override
  String toString() => 'AuthException(message: $message, code: $code)';
}

/// Raised when a requested document does not exist.
class NotFoundException implements Exception {
  final String message;
  const NotFoundException(this.message);

  @override
  String toString() => 'NotFoundException($message)';
}

/// Raised when an operation would create a duplicate or violates a business
/// rule (already applied, already registered, event full, and so on).
class ConflictException implements Exception {
  final String message;
  const ConflictException(this.message);

  @override
  String toString() => 'ConflictException($message)';
}
