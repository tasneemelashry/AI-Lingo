import 'package:ai_lingo/features/auth/models/auth_user.dart';

abstract class AuthState {}

class Unauthenticated extends AuthState {}

class AuthLoading extends AuthState {}

class Authenticated extends AuthState {
  final AuthUser user;
  Authenticated(this.user);
}

class AuthError extends AuthState {
  final String message;
  AuthError(this.message);
}

class ResetLinkSent extends AuthState {
  final String email;
  ResetLinkSent(this.email);
}
