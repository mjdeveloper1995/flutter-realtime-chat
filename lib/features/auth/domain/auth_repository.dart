import 'app_user.dart';

/// Contract for authentication. The presentation layer depends only on this.
abstract interface class AuthRepository {
  /// Emits the current user on every sign-in / sign-out, `null` when signed out.
  Stream<AppUser?> authStateChanges();

  AppUser? get currentUser;

  /// Throws [AuthFailure] on error.
  Future<void> signIn({required String email, required String password});

  /// Throws [AuthFailure] on error.
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  });

  Future<void> signOut();
}
