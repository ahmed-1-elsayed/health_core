import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../services/auth_service.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({AuthService? authService})
    : _authService = authService ?? AuthService(),
      super(AuthInitial());

  final AuthService _authService;

  Future<void> signUp({required String email, required String password}) async {
    emit(AuthLoading());

    try {
      final credential = await _authService.signUp(
        email: email,
        password: password,
      );

      // Save login status

      emit(AuthSuccess(credential.user!));
    } on FirebaseAuthException catch (e) {
      emit(AuthFailure(_firebaseMessage(e)));
    } catch (_) {
      emit(const AuthFailure("authError"));
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    emit(AuthLoading());

    try {
      final credential = await _authService.signIn(
        email: email,
        password: password,
      );

      emit(AuthSuccess(credential.user!));
    } on FirebaseAuthException catch (e) {
      emit(AuthFailure(_firebaseMessage(e)));
    } catch (_) {
      emit(const AuthFailure("authError"));
    }
  }

  Future<void> signOut() async {
    try {
      await _authService.signOut();

      emit(AuthInitial());
    } catch (_) {
      emit(const AuthFailure("authError"));
    }
  }

  String _firebaseMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'authEmailExists';

      case 'invalid-email':
        return 'validEmail';

      case 'weak-password':
        return 'weakPassword';

      case 'user-not-found':
        return 'authUserMissing';

      case 'wrong-password':
      case 'invalid-credential':
        return 'authCredentialsInvalid';

      case 'too-many-requests':
        return 'authTooManyAttempts';

      case 'network-request-failed':
        return 'authNetworkError';

      default:
        return 'authError';
    }
  }
}
