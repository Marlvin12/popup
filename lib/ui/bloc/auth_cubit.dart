import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:popup_app/app/services/auth_service.dart';
import 'package:popup_app/data/user_model.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthInitial()) {
    _init();
  }

  void _init() async {
    try {
      if (AuthService.isAuthenticated) {
        final user = await AuthService.getCurrentUserProfile();
        if (user != null) {
          emit(AuthAuthenticated(user: user));
        } else {
          emit(AuthUnauthenticated());
        }
      } else {
        emit(AuthUnauthenticated());
      }
    } catch (e) {
      emit(AuthUnauthenticated());
    }
  }

  Future<void> signUp({
    required String email,
    required String password,
    String? firstName,
    String? lastName,
    String? universityName,
    String? major,
    YearInSchool? yearInSchool,
  }) async {
    emit(AuthLoading());
    try {
      final user = await AuthService.signUp(
        email: email,
        password: password,
        firstName: firstName,
        lastName: lastName,
        universityName: universityName,
        major: major,
        yearInSchool: yearInSchool,
      );
      
      if (user != null) {
        emit(AuthAuthenticated(user: user));
      } else {
        emit(AuthError(message: 'Failed to create account'));
      }
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    emit(AuthLoading());
    try {
      final user = await AuthService.signIn(
        email: email,
        password: password,
      );
      
      if (user != null) {
        emit(AuthAuthenticated(user: user));
      } else {
        emit(AuthError(message: 'Invalid email or password'));
      }
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }

  Future<void> signOut() async {
    try {
      await AuthService.signOut();
      emit(AuthUnauthenticated());
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }

  Future<void> updateProfile(UserModel updatedUser) async {
    if (state is AuthAuthenticated) {
      emit(AuthLoading());
      try {
        final user = await AuthService.updateUserProfile(updatedUser);
        emit(AuthAuthenticated(user: user));
      } catch (e) {
        final currentState = state as AuthAuthenticated;
        emit(AuthError(message: e.toString()));
        // Restore previous state on error
        Future.delayed(const Duration(seconds: 2), () {
          emit(AuthAuthenticated(user: currentState.user));
        });
      }
    }
  }

  Future<void> resetPassword(String email) async {
    emit(AuthLoading());
    try {
      await AuthService.resetPassword(email);
      emit(AuthPasswordResetSent());
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }

  Future<void> refreshUser() async {
    if (AuthService.isAuthenticated) {
      try {
        final user = await AuthService.getCurrentUserProfile();
        if (user != null) {
          emit(AuthAuthenticated(user: user));
        } else {
          emit(AuthUnauthenticated());
        }
      } catch (e) {
        // Keep current state on refresh error
        print('Error refreshing user: $e');
      }
    }
  }

  UserModel? get currentUser {
    final currentState = state;
    if (currentState is AuthAuthenticated) {
      return currentState.user;
    }
    return null;
  }

  bool get isAuthenticated {
    return state is AuthAuthenticated;
  }
}
