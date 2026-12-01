import 'package:equatable/equatable.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../repositories/auth_repository.dart';
part 'login_provider.g.dart';

class LoginState extends Equatable {
  const LoginState({
    this.isSuccess = false,
    this.isLoading = false,
    this.errorMessage = '',
  });

  final bool isSuccess;
  final bool isLoading;
  final String errorMessage;

  // generated the equatable

  @override
  List<Object> get props => [isLoading, isSuccess, errorMessage];

  LoginState copyWith({
    bool? isSuccess,
    bool? isLoading,
    String? errorMessage,
  }) {
    return LoginState(
      isSuccess: isSuccess ?? this.isSuccess,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

@riverpod
class Login extends _$Login {
  @override
  LoginState build() {
    return const LoginState();
  }

  // login notifier method

  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true, isSuccess: false, errorMessage: '');
    try {
      await ref.read(authRepositoryProvider).login(email, password);
      state = state.copyWith(isLoading: false, isSuccess: true);
    } catch (e) {
      state = state.copyWith(
        isSuccess: false,
        isLoading: false,
        errorMessage: e.toString(),
      );
    }
  }
}
