class AuthException implements Exception {
  final String message;
  AuthException(this.message);
}

String authErrorMessage(String code) {
  switch (code) {
    case 'invalid-credential':
    case 'wrong-password':
    case 'user-not-found':
      return 'Email or password is incorrect.';
    case 'email-already-in-use':
      return 'This email already has an account. Try signing in.';
    case 'weak-password':
      return 'Use at least 8 characters with letters and numbers.';
    case 'invalid-email':
      return 'Enter a valid email.';
    case 'user-disabled':
      return 'This account has been disabled.';
    case 'too-many-requests':
      return 'Too many attempts. Try again in a few minutes.';
    case 'network-request-failed':
      return "You're offline. Connect to continue.";
    default:
      return 'Something went wrong. Please try again.';
  }
}
