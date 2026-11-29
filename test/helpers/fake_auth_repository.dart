import 'dart:async';

import 'package:flutter_realtime_chat/features/auth/domain/app_user.dart';
import 'package:flutter_realtime_chat/features/auth/domain/auth_failure.dart';
import 'package:flutter_realtime_chat/features/auth/domain/auth_repository.dart';

/// In-memory [AuthRepository] for tests.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AppUser? user}) : _user = user;

  final _controller = StreamController<AppUser?>.broadcast();
  final Map<String, String> _passwords = {'mayur@example.com': 'secret1'};
  AppUser? _user;

  @override
  Stream<AppUser?> authStateChanges() => _controller.stream;

  @override
  AppUser? get currentUser => _user;

  @override
  Future<void> signIn({required String email, required String password}) async {
    if (_passwords[email] != password) {
      throw const AuthFailure('Email or password is incorrect.');
    }
    _set(AppUser(id: email, email: email, displayName: 'Mayur'));
  }

  @override
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    if (_passwords.containsKey(email)) {
      throw const AuthFailure('An account already exists for this email.');
    }
    _passwords[email] = password;
    _set(AppUser(id: email, email: email, displayName: name));
  }

  @override
  Future<void> signOut() async => _set(null);

  void _set(AppUser? user) {
    _user = user;
    _controller.add(user);
  }
}
