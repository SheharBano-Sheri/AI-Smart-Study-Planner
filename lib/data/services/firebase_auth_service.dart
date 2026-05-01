// Firebase auth is disabled in UI-only mode. Commenting import to keep file available
// for re-enabling later.
// import 'package:firebase_auth/firebase_auth.dart';

/// Stubbed FirebaseAuthService for UI-only mode.
/// Methods throw or return neutral values; replace with the real
/// implementation when re-enabling Firebase.
class FirebaseAuthService {
  FirebaseAuthService({dynamic firebaseAuth});

  dynamic get currentUser => null;

  Stream<dynamic> authStateChanges() async* {}

  Future<dynamic> signUpWithEmailPassword({
    required String email,
    required String password,
  }) async {
    throw UnimplementedError('FirebaseAuthService is disabled in UI-only mode');
  }

  Future<dynamic> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    throw UnimplementedError('FirebaseAuthService is disabled in UI-only mode');
  }

  Future<void> signOut() async {}

  Future<void> sendPasswordResetEmail({required String email}) async {}

  String _mapAuthError(dynamic e) => e?.toString() ?? 'Authentication failed.';
}
