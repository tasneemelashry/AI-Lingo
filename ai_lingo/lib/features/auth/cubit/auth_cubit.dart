import 'package:ai_lingo/features/auth/cubit/auth_state.dart';
import 'package:ai_lingo/features/auth/data/auth_failure.dart';
import 'package:ai_lingo/features/auth/data/auth_repository.dart';
import 'package:ai_lingo/features/auth/models/auth_user.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository repository;

  AuthCubit(this.repository)
    : super(
        repository.currentUser == null
            ? Unauthenticated()
            : Authenticated(repository.currentUser!),
      );

  AuthUser? get currentUser => repository.currentUser;

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    emit(AuthLoading());
    try {
      final user = await repository.signUp(
        name: name,
        email: email,
        password: password,
      );
      emit(Authenticated(user));
    } on AuthException catch (e) {
      emit(AuthError(e.message));
    } catch (e) {
      emit(AuthError('Something went wrong. Please try again.'));
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    emit(AuthLoading());
    try {
      final user = await repository.signIn(email: email, password: password);
      emit(Authenticated(user));
    } on AuthException catch (e) {
      emit(AuthError(e.message));
    } catch (e) {
      emit(AuthError('Something went wrong. Please try again.'));
    }
  }

  Future<void> forgotPassword(String email) async {
    emit(AuthLoading());
    try {
      await repository.sendPasswordReset(email);
      emit(ResetLinkSent(email.trim()));
    } on AuthException catch (e) {
      emit(AuthError(e.message));
    } catch (e) {
      emit(AuthError('Something went wrong. Please try again.'));
    }
  }

  Future<void> sendEmailVerification() async {
    emit(AuthLoading());
    try {
      await repository.sendEmailVerification();
      final user = repository.currentUser;
      if (user == null) {
        emit(Unauthenticated());
      } else {
        emit(Authenticated(user));
      }
    } on AuthException catch (e) {
      emit(AuthError(e.message));
    } catch (e) {
      emit(AuthError('Something went wrong. Please try again.'));
    }
  }

  Future<bool> checkEmailVerified() async {
    emit(AuthLoading());
    try {
      final user = await repository.reloadUser();
      if (user == null) {
        emit(Unauthenticated());
        return false;
      }
      emit(Authenticated(user));
      return user.emailVerified;
    } on AuthException catch (e) {
      emit(AuthError(e.message));
      return false;
    } catch (e) {
      emit(AuthError('Something went wrong. Please try again.'));
      return false;
    }
  }

  Future<void> signOut() async {
    emit(AuthLoading());
    try {
      await repository.signOut();
      emit(Unauthenticated());
    } catch (e) {
      emit(AuthError('Something went wrong. Please try again.'));
    }
  }
}
