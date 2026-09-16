abstract class Failure {
  final String message;
  final String? code;
  const Failure(this.message, {this.code});

  @override
  String toString() => 'Failure(message: $message, code: $code)';
}

class ServerFailure extends Failure {
  const ServerFailure(super.message, {super.code});
}

class AuthFailure extends Failure {
  const AuthFailure(super.message, {super.code});

  factory AuthFailure.fromCode(String code) {
    switch (code) {
      case 'user-not-found':
        return const AuthFailure('No account found with this email.', code: 'user-not-found');
      case 'wrong-password':
        return const AuthFailure('Incorrect password. Please try again.', code: 'wrong-password');
      case 'email-already-in-use':
        return const AuthFailure('An account already exists with this email.', code: 'email-already-in-use');
      case 'weak-password':
        return const AuthFailure('Password must be at least 6 characters.', code: 'weak-password');
      case 'invalid-email':
        return const AuthFailure('Please enter a valid email address.', code: 'invalid-email');
      case 'too-many-requests':
        return const AuthFailure('Too many attempts. Please try again later.', code: 'too-many-requests');
      case 'network-request-failed':
        return const AuthFailure('Network error. Please check your connection.', code: 'network-request-failed');
      default:
        return AuthFailure('Authentication failed. Please try again.', code: code);
    }
  }
}

class FirestoreFailure extends Failure {
  const FirestoreFailure(super.message, {super.code});
}

class CacheFailure extends Failure {
  const CacheFailure(super.message, {super.code});
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {super.code});
}
