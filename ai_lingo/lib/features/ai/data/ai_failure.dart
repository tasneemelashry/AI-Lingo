class AiException implements Exception {
  final String message;
  AiException(this.message);
}

String aiErrorMessage(Object error) {
  if (error is AiException) return error.message;
  return 'Something went wrong. Please try again.';
}
