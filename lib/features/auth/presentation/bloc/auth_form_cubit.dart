import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/auth_failure.dart';
import '../../domain/auth_repository.dart';

enum AuthFormStatus { idle, loading, failure }

class AuthFormState extends Equatable {
  const AuthFormState({this.status = AuthFormStatus.idle, this.error});

  final AuthFormStatus status;
  final String? error;

  bool get isLoading => status == AuthFormStatus.loading;

  @override
  List<Object?> get props => [status, error];
}

/// Drives the sign-in and sign-up forms.
class AuthFormCubit extends Cubit<AuthFormState> {
  AuthFormCubit(this._repository) : super(const AuthFormState());

  final AuthRepository _repository;

  Future<void> signIn(String email, String password) =>
      _run(() => _repository.signIn(email: email, password: password));

  Future<void> signUp(String name, String email, String password) => _run(
    () => _repository.signUp(name: name, email: email, password: password),
  );

  Future<void> _run(Future<void> Function() action) async {
    emit(const AuthFormState(status: AuthFormStatus.loading));
    try {
      await action();
      emit(const AuthFormState());
    } on AuthFailure catch (e) {
      emit(AuthFormState(status: AuthFormStatus.failure, error: e.message));
    }
  }
}
