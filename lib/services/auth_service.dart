import "package:firebase_auth/firebase_auth.dart";

/// Firebase Auth: anonymous sign-in (no phone / OTP). Display name is stored on the user.
class AuthService {
  AuthService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  /// Creates a fresh anonymous session and sets [displayName] on the Firebase user.
  Future<UserCredential> signInAnonymouslyWithName(String displayName) async {
    final trimmed = displayName.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError("Name cannot be empty.");
    }
    final cred = await _auth.signInAnonymously();
    final u = cred.user;
    if (u == null) {
      throw StateError("Anonymous sign-in returned no user.");
    }
    await u.updateDisplayName(trimmed);
    await u.reload();
    return cred;
  }

  Future<void> signOut() => _auth.signOut();
}
