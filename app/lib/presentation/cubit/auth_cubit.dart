import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repository.dart';

enum AuthStatus { checking, loggedOut, loading, loggedIn }

class AuthState {
  const AuthState(this.status, {this.error});

  final AuthStatus status;
  final String? error;
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repo) : super(const AuthState(AuthStatus.checking));

  final CustomerRepository _repo;

  Future<void> start() async {
    try {
      final ok = await _repo.restoreSession();
      emit(AuthState(ok ? AuthStatus.loggedIn : AuthStatus.loggedOut));
    } catch (_) {
      emit(const AuthState(AuthStatus.loggedOut));
    }
  }

  Future<void> login(String email, String password) async {
    emit(const AuthState(AuthStatus.loading));
    try {
      await _repo.login(email, password);
      emit(const AuthState(AuthStatus.loggedIn));
    } catch (e) {
      emit(AuthState(AuthStatus.loggedOut, error: '$e'));
    }
  }

  Future<void> logout() async {
    await _repo.logout();
    emit(const AuthState(AuthStatus.loggedOut));
  }
}
