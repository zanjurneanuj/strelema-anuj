import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../models/user_model.dart';

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AuthRepository {
  AuthRepository(this._appDatabase, {FirebaseAuth? firebaseAuth})
    : _injectedAuth = firebaseAuth;

  final AppDatabase _appDatabase;
  final FirebaseAuth? _injectedAuth;

  FirebaseAuth get _firebaseAuth => _injectedAuth ?? FirebaseAuth.instance;

  bool _googleReady = false;

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final result = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return await _persist(result.user!);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_messageFor(e));
    }
  }

  Future<UserModel> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final result = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final firebaseUser = result.user!;
      await firebaseUser.updateDisplayName(name);
      await firebaseUser.reload();
      return await _persist(
        _firebaseAuth.currentUser ?? firebaseUser,
        name: name,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(_messageFor(e));
    }
  }

  Future<UserModel> signInWithGoogle() async {
    final google = GoogleSignIn.instance;
    try {
      if (!_googleReady) {
        await google.initialize(
          serverClientId:
              '607787486187-92lqc217e3j0701gvaim5d9259pjn7k7.apps.googleusercontent.com',
        );
        _googleReady = true;
      }
      final account = await google.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) {
        throw const AuthException('Google did not return a sign-in token.');
      }
      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final result = await _firebaseAuth.signInWithCredential(credential);
      return await _persist(result.user!);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const AuthException('Google sign-in was cancelled.');
      }
      if (e.code == GoogleSignInExceptionCode.clientConfigurationError ||
          e.code == GoogleSignInExceptionCode.providerConfigurationError) {
        throw const AuthException(
          'Google sign-in is not configured for this app yet.',
        );
      }
      throw AuthException(e.description ?? 'Google sign-in failed.');
    } on FirebaseAuthException catch (e) {
      throw AuthException(_messageFor(e));
    }
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_messageFor(e));
    }
  }

  Future<String?> idToken() async => _firebaseAuth.currentUser?.getIdToken();

  Future<UserModel?> getCurrentUser() async {
    final firebaseUser = _firebaseAuth.currentUser;
    if (firebaseUser == null) return null;

    final db = await _appDatabase.database;
    final rows = await db.query(
      AppDatabase.userTable,
      where: 'id = ?',
      whereArgs: [firebaseUser.uid],
      limit: 1,
    );
    if (rows.isNotEmpty) return UserModel.fromMap(rows.first);
    return _persist(firebaseUser);
  }

  Future<void> logout() async {
    await _firebaseAuth.signOut();
    if (_googleReady) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {}
    }
    final db = await _appDatabase.database;
    await db.delete(AppDatabase.userTable);
  }

  Future<UserModel> _persist(User firebaseUser, {String? name}) async {
    final email = firebaseUser.email ?? '';
    final displayName = name ?? firebaseUser.displayName;
    final user = UserModel(
      id: firebaseUser.uid,
      name: displayName == null || displayName.isEmpty
          ? email.split('@').first
          : displayName,
      email: email,
      createdAt: firebaseUser.metadata.creationTime ?? DateTime.now(),
    );

    final db = await _appDatabase.database;
    await db.transaction((txn) async {
      await txn.delete(AppDatabase.userTable);
      await txn.insert(
        AppDatabase.userTable,
        user.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
    return user;
  }

  String _messageFor(FirebaseAuthException e) {
    if (e.message?.contains('CONFIGURATION_NOT_FOUND') ?? false) {
      return 'Sign-in is not set up for this app yet.';
    }
    switch (e.code) {
      case 'invalid-email':
        return 'That email address is not valid.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'email-already-in-use':
        return 'An account already exists for this email.';
      case 'weak-password':
        return 'Choose a stronger password.';
      case 'too-many-requests':
        return 'Too many attempts. Try again in a few minutes.';
      case 'network-request-failed':
        return 'No internet connection.';
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled in Firebase.';
      case 'account-exists-with-different-credential':
        return 'This email is already linked to another sign-in method.';
      default:
        return e.message ?? 'Authentication failed.';
    }
  }
}
