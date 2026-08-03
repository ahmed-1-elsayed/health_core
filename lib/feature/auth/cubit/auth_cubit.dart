import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../services/auth_service.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthInitial());

  final AuthService _authService = AuthService();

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
      emit(const AuthFailure("Something went wrong."));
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
      emit(const AuthFailure("Something went wrong."));
    }
  }

  Future<void> signOut() async {
    try {
      await _authService.signOut();

      emit(AuthInitial());
    } catch (_) {
      emit(const AuthFailure("Failed to sign out."));
    }
  }

  String _firebaseMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'This email is already registered.';

      case 'invalid-email':
        return 'Please enter a valid email address.';

      case 'weak-password':
        return 'Password should be at least 6 characters.';

      case 'user-not-found':
        return 'No account found with this email.';

      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';

      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';

      case 'network-request-failed':
        return 'Please check your internet connection.';

      default:
        return e.message ?? 'Authentication failed.';
    }
  }
}
