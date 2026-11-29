import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/app_user.dart';
import '../../domain/auth_repository.dart';

/// App-wide session state: who is signed in, if anyone.
class AuthCubit extends Cubit<AppUser?> {
  AuthCubit(this._repository) : super(_repository.currentUser) {
    _subscription = _repository.authStateChanges().listen(emit);
  }

  final AuthRepository _repository;
  late final StreamSubscription<AppUser?> _subscription;

  bool get isSignedIn => state != null;

  Future<void> signOut() => _repository.signOut();

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
