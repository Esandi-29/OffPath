import '../models/app_user.dart';

/// Everything the app needs from authentication. The UI only uses this
/// interface, so Firebase can be swapped for a fake in tests.
abstract class AuthRepository {
  /// Emits the current user (or null) now and whenever it changes.
  Stream<AppUser?> authStateChanges();

  AppUser? get currentUser;

  Future<void> signIn({required String email, required String password});

  Future<void> register({
    required String name,
    required String email,
    required String password,
  });

  Future<void> signOut();

  /// Changes the signed-in user's display name (needs a connection).
  Future<void> updateDisplayName(String name);

  /// Emails a password-reset link. Firebase gives the same result whether
  /// or not the account exists, so the app never reveals who is registered.
  Future<void> sendPasswordReset(String email);
}

/// An auth error with a message that is safe to show to the user.
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}