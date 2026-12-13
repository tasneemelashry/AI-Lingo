import 'package:ai_lingo/features/auth/cubit/auth_cubit.dart';
import 'package:ai_lingo/features/auth/cubit/auth_state.dart';
import 'package:ai_lingo/features/auth/data/auth_failure.dart';
import 'package:ai_lingo/features/auth/models/auth_user.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

void main() {
  const verifiedUser = AuthUser(
    uid: 'u1',
    email: 'a@b.com',
    name: 'Tasneem',
    emailVerified: true,
  );
  const unverifiedUser = AuthUser(uid: 'u2', email: 'c@d.com');

  late FakeAuthRepository repository;

  setUp(() {
    repository = FakeAuthRepository();
  });

  group('initial state', () {
    test('is Unauthenticated when nobody is signed in', () {
      expect(AuthCubit(repository).state, isA<Unauthenticated>());
    });

    test('is Authenticated when a user is already signed in', () {
      repository.user = verifiedUser;
      expect(
        AuthCubit(repository).state,
        isA<Authenticated>().having((s) => s.user.uid, 'uid', 'u1'),
      );
    });
  });

  group('signIn', () {
    blocTest<AuthCubit, AuthState>(
      'emits loading then authenticated on success',
      build: () {
        repository.signedInUser = verifiedUser;
        return AuthCubit(repository);
      },
      act: (cubit) => cubit.signIn(email: 'a@b.com', password: 'abcd1234'),
      expect: () => [
        isA<AuthLoading>(),
        isA<Authenticated>().having((s) => s.user.email, 'email', 'a@b.com'),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'emits the repository message when sign in is refused',
      build: () {
        repository.error = AuthException('Email or password is incorrect.');
        return AuthCubit(repository);
      },
      act: (cubit) => cubit.signIn(email: 'a@b.com', password: 'wrong1234'),
      expect: () => [
        isA<AuthLoading>(),
        isA<AuthError>().having(
          (s) => s.message,
          'message',
          'Email or password is incorrect.',
        ),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'emits a generic message on an unexpected error',
      build: () {
        repository.error = StateError('boom');
        return AuthCubit(repository);
      },
      act: (cubit) => cubit.signIn(email: 'a@b.com', password: 'abcd1234'),
      expect: () => [
        isA<AuthLoading>(),
        isA<AuthError>().having(
          (s) => s.message,
          'message',
          'Something went wrong. Please try again.',
        ),
      ],
    );
  });

  group('signUp', () {
    blocTest<AuthCubit, AuthState>(
      'emits loading then authenticated with an unverified user',
      build: () {
        repository.signedInUser = unverifiedUser;
        return AuthCubit(repository);
      },
      act: (cubit) =>
          cubit.signUp(name: 'Nour', email: 'c@d.com', password: 'abcd1234'),
      expect: () => [
        isA<AuthLoading>(),
        isA<Authenticated>().having(
          (s) => s.user.emailVerified,
          'emailVerified',
          false,
        ),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'emits the message when the email is already used',
      build: () {
        repository.error = AuthException(
          authErrorMessage('email-already-in-use'),
        );
        return AuthCubit(repository);
      },
      act: (cubit) =>
          cubit.signUp(name: 'Nour', email: 'c@d.com', password: 'abcd1234'),
      expect: () => [
        isA<AuthLoading>(),
        isA<AuthError>().having(
          (s) => s.message,
          'message',
          'This email already has an account. Try signing in.',
        ),
      ],
    );
  });

  group('forgotPassword', () {
    blocTest<AuthCubit, AuthState>(
      'emits ResetLinkSent with the trimmed email',
      build: () => AuthCubit(repository),
      act: (cubit) => cubit.forgotPassword('  a@b.com  '),
      expect: () => [
        isA<AuthLoading>(),
        isA<ResetLinkSent>().having((s) => s.email, 'email', 'a@b.com'),
      ],
      verify: (_) => expect(repository.resetCalls, 1),
    );

    blocTest<AuthCubit, AuthState>(
      'emits an error when the request fails',
      build: () {
        repository.error = AuthException(
          authErrorMessage('network-request-failed'),
        );
        return AuthCubit(repository);
      },
      act: (cubit) => cubit.forgotPassword('a@b.com'),
      expect: () => [
        isA<AuthLoading>(),
        isA<AuthError>().having(
          (s) => s.message,
          'message',
          "You're offline. Connect to continue.",
        ),
      ],
    );
  });

  group('checkEmailVerified', () {
    test('returns true when the reloaded user is verified', () async {
      repository.reloadedUser = verifiedUser;
      final cubit = AuthCubit(repository);
      expect(await cubit.checkEmailVerified(), isTrue);
      expect(cubit.state, isA<Authenticated>());
    });

    test('returns false when the reloaded user is not verified', () async {
      repository.reloadedUser = unverifiedUser;
      final cubit = AuthCubit(repository);
      expect(await cubit.checkEmailVerified(), isFalse);
      expect(cubit.state, isA<Authenticated>());
    });

    test('returns false and becomes Unauthenticated with no user', () async {
      repository.reloadedUser = null;
      final cubit = AuthCubit(repository);
      expect(await cubit.checkEmailVerified(), isFalse);
      expect(cubit.state, isA<Unauthenticated>());
    });

    test('returns false and emits an error when reload fails', () async {
      repository.error = AuthException(
        authErrorMessage('network-request-failed'),
      );
      final cubit = AuthCubit(repository);
      expect(await cubit.checkEmailVerified(), isFalse);
      expect(cubit.state, isA<AuthError>());
    });
  });

  group('sendEmailVerification', () {
    blocTest<AuthCubit, AuthState>(
      'returns to Authenticated after the link is sent',
      build: () {
        repository.user = unverifiedUser;
        return AuthCubit(repository);
      },
      act: (cubit) => cubit.sendEmailVerification(),
      expect: () => [isA<AuthLoading>(), isA<Authenticated>()],
      verify: (_) => expect(repository.verificationCalls, 1),
    );

    blocTest<AuthCubit, AuthState>(
      'emits Unauthenticated when the session has no user',
      build: () => AuthCubit(repository),
      act: (cubit) => cubit.sendEmailVerification(),
      expect: () => [isA<AuthLoading>(), isA<Unauthenticated>()],
    );
  });

  group('signOut', () {
    blocTest<AuthCubit, AuthState>(
      'emits loading then unauthenticated',
      build: () => AuthCubit(repository),
      act: (cubit) => cubit.signOut(),
      expect: () => [isA<AuthLoading>(), isA<Unauthenticated>()],
      verify: (_) => expect(repository.signOutCalls, 1),
    );

    blocTest<AuthCubit, AuthState>(
      'emits an error when sign out fails',
      build: () {
        repository.error = StateError('boom');
        return AuthCubit(repository);
      },
      act: (cubit) => cubit.signOut(),
      expect: () => [isA<AuthLoading>(), isA<AuthError>()],
    );
  });
}
