import 'package:emi_locker/auth/login_repo.dart';
import 'package:emi_locker/auth/token_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract class LoginState {
  const LoginState();
}

class LoginInitial extends LoginState {
  const LoginInitial();
}

class LoginLoading extends LoginState {
  const LoginLoading();
}

class LoginSuccess extends LoginState {
  final String token;
  final String username;
  const LoginSuccess({required this.token, required this.username});
}

class LoginError extends LoginState {
  final String error;
  const LoginError(this.error);
}

class LoginViewModel extends Notifier<LoginState> {
  @override
  LoginState build() => const LoginInitial();

  Future<void> login(String username, String password) async {
    state = const LoginLoading();
    try {
      final result = await ref.read(loginRepoProvider).login(username, password);
      if (result.success == true && result.data?.accessToken != null) {
        await TokenService.saveToken(result.data!.accessToken!, result.data!.username ?? username);
        state = LoginSuccess(
          token: result.data!.accessToken!,
          username: result.data!.username ?? username,
        );
      } else {
        state = LoginError(result.message ?? 'Login failed');
      }
    } catch (e, st) {
      debugPrint('Login error: $e\n$st');
      state = LoginError(e.toString());
    }
  }
}

final loginProvider = NotifierProvider<LoginViewModel, LoginState>(
  LoginViewModel.new,
);
