import 'dart:developer' as developer;

import 'package:christone/core/errors/exceptions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

/// A user-presentable failure. `message` is always safe to show in the UI;
/// `details` holds the technical cause for logs and is never shown.
abstract class Failure {
  final String message;
  final String? code;
  final String? details;
  const Failure(this.message, {this.code, this.details});

  @override
  String toString() => 'Failure(message: $message, code: $code)';
}

class ServerFailure extends Failure {
  const ServerFailure(super.message, {super.code, super.details});
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No internet connection. Please check your network and try again.'])
      : super(code: 'network');
}

class PermissionFailure extends Failure {
  const PermissionFailure([super.message = 'You do not have permission to do that.'])
      : super(code: 'permission-denied');
}

class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message) : super(code: 'not-found');
}

class ConflictFailure extends Failure {
  const ConflictFailure(super.message) : super(code: 'conflict');
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message) : super(code: 'validation');
}

class AuthFailure extends Failure {
  const AuthFailure(super.message, {super.code, super.details});

  factory AuthFailure.fromCode(String code, {String? details}) {
    switch (code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
      case 'INVALID_LOGIN_CREDENTIALS':
        return AuthFailure('Incorrect email or password.', code: code, details: details);
      case 'email-already-in-use':
        return AuthFailure('An account already exists with this email.', code: code, details: details);
      case 'weak-password':
        return AuthFailure('Password must be at least 6 characters.', code: code, details: details);
      case 'invalid-email':
        return AuthFailure('Please enter a valid email address.', code: code, details: details);
      case 'user-disabled':
        return AuthFailure('This account has been disabled.', code: code, details: details);
      case 'too-many-requests':
        return AuthFailure('Too many attempts. Please try again later.', code: code, details: details);
      case 'network-request-failed':
        return AuthFailure('Network error. Please check your connection.', code: code, details: details);
      case 'operation-not-allowed':
        return AuthFailure('This sign-in method is not enabled.', code: code, details: details);
      case 'account-exists-with-different-credential':
        return AuthFailure('An account already exists with this email using a different sign-in method.',
            code: code, details: details);
      case 'requires-recent-login':
        return AuthFailure('Please sign in again to continue.', code: code, details: details);
      case 'popup-closed-by-user':
      case 'cancelled':
      case 'sign_in_canceled':
        return AuthFailure('Sign-in was cancelled.', code: 'cancelled', details: details);
      default:
        return AuthFailure('Authentication failed. Please try again.', code: code, details: details);
    }
  }

  bool get isCancelled => code == 'cancelled';
}

/// Maps any thrown error to a [Failure] with a friendly message and logs the
/// technical detail. Use this in every repository `catch`.
Failure mapErrorToFailure(Object error, [StackTrace? stackTrace, String? context]) {
  final details = error.toString();
  developer.log(
    context == null ? 'Operation failed' : '$context failed',
    error: error,
    stackTrace: stackTrace,
    name: 'christone',
  );

  if (error is Failure) return error;
  if (error is AuthException) {
    return AuthFailure.fromCode(error.code ?? '', details: details);
  }
  if (error is NotFoundException) return NotFoundFailure(error.message);
  if (error is ConflictException) return ConflictFailure(error.message);
  if (error is FirebaseAuthException) {
    return AuthFailure.fromCode(error.code, details: details);
  }
  if (error is FirebaseException) {
    switch (error.code) {
      case 'permission-denied':
        return const PermissionFailure();
      case 'unavailable':
      case 'network-request-failed':
      case 'deadline-exceeded':
        return const NetworkFailure();
      case 'not-found':
        return const NotFoundFailure('The requested item could not be found.');
      case 'already-exists':
        return const ConflictFailure('This item already exists.');
      case 'resource-exhausted':
        return ServerFailure('The service is busy. Please try again shortly.',
            code: error.code, details: details);
      case 'unauthenticated':
        return const AuthFailure('Please sign in again to continue.', code: 'unauthenticated');
      default:
        return ServerFailure('Something went wrong. Please try again.',
            code: error.code, details: details);
    }
  }
  final lower = details.toLowerCase();
  if (lower.contains('socketexception') || lower.contains('network')) {
    return const NetworkFailure();
  }
  return ServerFailure('Something went wrong. Please try again.', details: details);
}
