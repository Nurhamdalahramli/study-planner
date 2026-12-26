import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
    this.isOfflineGuest = false,
  });

  final String uid;
  final String email;
  final String displayName;
  final bool isOfflineGuest;
}

class AuthState extends ChangeNotifier {
  AuthState({bool listenFirebase = true}) {
    if (listenFirebase && Firebase.apps.isNotEmpty) {
      _sub = FirebaseAuth.instance.authStateChanges().listen(_onFirebaseUser);
      _onFirebaseUser(FirebaseAuth.instance.currentUser);
    }
  }

  StreamSubscription<User?>? _sub;

  AppUser? _user;
  AppUser? get user => _user;

  bool get isAuthenticated => _user != null;
  bool get isFirebaseReady => Firebase.apps.isNotEmpty;

  bool _isBusy = false;
  bool get isBusy => _isBusy;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  void _onFirebaseUser(User? fbUser) {
    if (fbUser == null) {
      if (_user != null && !_user!.isOfflineGuest) {
        _user = null;
        notifyListeners();
      }
      return;
    }
    _user = AppUser(
      uid: fbUser.uid,
      email: fbUser.email ?? 'mahasiswa@kampus.ac.id',
      displayName:
          fbUser.displayName ??
          (fbUser.email?.split('@').first ?? 'Mahasiswa'),
    );
    notifyListeners();
  }

  Future<bool> signInWithEmail(String email, String password) async {
    _setBusy(true);
    _errorMessage = null;
    try {
      if (!isFirebaseReady) {
        // Fallback offline ketika project Firebase belum terhubung
        _user = AppUser(
          uid: 'local-${email.trim().toLowerCase()}',
          email: email.trim(),
          displayName: email.trim().split('@').first,
          isOfflineGuest: true,
        );
        notifyListeners();
        return true;
      }

      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _mapAuthError(e.code);
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Gagal masuk: $e';
      notifyListeners();
      return false;
    } finally {
      _setBusy(false);
    }
  }

  Future<bool> registerWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    _setBusy(true);
    _errorMessage = null;
    try {
      if (!isFirebaseReady) {
        _user = AppUser(
          uid: 'local-${email.trim().toLowerCase()}',
          email: email.trim(),
          displayName: name.trim().isEmpty ? 'Mahasiswa' : name.trim(),
          isOfflineGuest: true,
        );
        notifyListeners();
        return true;
      }

      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: email.trim(),
            password: password,
          );
      if (name.trim().isNotEmpty) {
        await credential.user?.updateDisplayName(name.trim());
      }
      _onFirebaseUser(FirebaseAuth.instance.currentUser);
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _mapAuthError(e.code);
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Gagal mendaftar: $e';
      notifyListeners();
      return false;
    } finally {
      _setBusy(false);
    }
  }

  void enterOfflineMode({String name = 'Mahasiswa Demo'}) {
    _errorMessage = null;
    _user = AppUser(
      uid: 'offline-demo-user',
      email: 'demo@studyplanner.local',
      displayName: name,
      isOfflineGuest: true,
    );
    notifyListeners();
  }

  Future<void> signOut() async {
    _setBusy(true);
    try {
      if (isFirebaseReady && (_user == null || !_user!.isOfflineGuest)) {
        await FirebaseAuth.instance.signOut();
      }
      _user = null;
      notifyListeners();
    } finally {
      _setBusy(false);
    }
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  void _setBusy(bool value) {
    _isBusy = value;
    notifyListeners();
  }

  String _mapAuthError(String code) {
    return switch (code) {
      'user-not-found' => 'Akun tidak ditemukan. Silakan daftar terlebih dahulu.',
      'wrong-password' || 'invalid-credential' => 'Email atau kata sandi salah.',
      'email-already-in-use' => 'Email sudah terdaftar.',
      'weak-password' => 'Kata sandi terlalu lemah (minimal 6 karakter).',
      'invalid-email' => 'Format email tidak valid.',
      'network-request-failed' => 'Koneksi internet bermasalah.',
      _ => 'Autentikasi gagal ($code).',
    };
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
