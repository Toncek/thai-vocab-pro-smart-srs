import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:shared_preferences/shared_preferences.dart';

class GoogleAccountUser {
  final String email;
  final String? displayName;
  final String? photoUrl;
  final String? id;

  const GoogleAccountUser({
    required this.email,
    this.displayName,
    this.photoUrl,
    this.id,
  });

  factory GoogleAccountUser.fromGoogleSignIn(GoogleSignInAccount account) {
    return GoogleAccountUser(
      email: account.email,
      displayName: account.displayName ?? account.email,
      photoUrl: account.photoUrl,
      id: account.id,
    );
  }
}

final googleAuthServiceProvider = Provider<GoogleAuthService>((ref) {
  final service = GoogleAuthService();
  service.signInSilently();
  return service;
});

final googleUserProvider = StreamProvider<GoogleAccountUser?>((ref) {
  final authService = ref.watch(googleAuthServiceProvider);
  return authService.onCurrentUserChanged;
});

class GoogleAuthService {
  static const MethodChannel _channel = MethodChannel('com.thajcina/cloud_backup');

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [drive.DriveApi.driveAppdataScope],
  );

  GoogleAccountUser? _currentUser;
  final StreamController<GoogleAccountUser?> _userController =
      StreamController<GoogleAccountUser?>.broadcast();

  GoogleAuthService() {
    _googleSignIn.onCurrentUserChanged.listen((account) {
      if (account != null) {
        _currentUser = GoogleAccountUser.fromGoogleSignIn(account);
        _userController.add(_currentUser);
      }
    });
  }

  GoogleAccountUser? get currentUser => _currentUser;

  Stream<GoogleAccountUser?> get onCurrentUserChanged => _userController.stream;

  Future<GoogleAccountUser?> signIn() async {
    // On Android, use the native account picker method channel to avoid OAuth 10 / 12500 errors
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        final email = await _channel.invokeMethod<String>('pickGoogleAccount');
        if (email != null && email.isNotEmpty) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('signed_in_google_email', email);
          _currentUser = GoogleAccountUser(email: email, displayName: email);
          _userController.add(_currentUser);
          return _currentUser;
        }
        return null;
      } catch (_) {
        // Fall back to GoogleSignIn if method channel throws
      }
    }

    try {
      final account = await _googleSignIn.signIn();
      if (account != null) {
        _currentUser = GoogleAccountUser.fromGoogleSignIn(account);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('signed_in_google_email', _currentUser!.email);
        _userController.add(_currentUser);
        return _currentUser;
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  Future<GoogleAccountUser?> signInSilently() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedEmail = prefs.getString('signed_in_google_email');
      if (savedEmail != null && savedEmail.isNotEmpty) {
        _currentUser = GoogleAccountUser(email: savedEmail, displayName: savedEmail);
        _userController.add(_currentUser);
        return _currentUser;
      }

      final account = await _googleSignIn.signInSilently();
      if (account != null) {
        _currentUser = GoogleAccountUser.fromGoogleSignIn(account);
        _userController.add(_currentUser);
        return _currentUser;
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('signed_in_google_email');
    } catch (_) {}
    _currentUser = null;
    _userController.add(null);
  }

  Future<Map<String, String>> getAuthHeaders() async {
    final authHeaders = await _googleSignIn.currentUser?.authHeaders;
    if (authHeaders == null) {
      throw Exception('User is not authenticated with Google Drive API');
    }
    return authHeaders;
  }
}
