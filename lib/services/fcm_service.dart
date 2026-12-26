import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (Firebase.apps.isEmpty) {
    try {
      await Firebase.initializeApp();
    } catch (_) {}
  }
  debugPrint(
    '[FCM Background] Pesan diterima: ${message.notification?.title ?? message.messageId}',
  );
}

class FcmNotificationLog {
  const FcmNotificationLog({
    required this.title,
    required this.body,
    required this.source,
    required this.receivedAt,
  });

  final String title;
  final String body;
  final String source;
  final DateTime receivedAt;
}

class FcmService {
  FcmService._();
  static final FcmService instance = FcmService._();

  final StreamController<FcmNotificationLog> _messageController =
      StreamController<FcmNotificationLog>.broadcast();

  Stream<FcmNotificationLog> get onNotification => _messageController.stream;

  String? _currentToken;
  String? get currentToken => _currentToken;

  String _permissionStatus = 'Belum diminta';
  String get permissionStatus => _permissionStatus;

  Future<void> initialize({String? uid}) async {
    if (Firebase.apps.isEmpty) {
      _permissionStatus = 'Mode Lokal (Firebase belum dikonfigurasi)';
      return;
    }

    try {
      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      _permissionStatus = switch (settings.authorizationStatus) {
        AuthorizationStatus.authorized => 'Diizinkan',
        AuthorizationStatus.provisional => 'Diizinkan Sementara',
        AuthorizationStatus.denied => 'Ditolak',
        AuthorizationStatus.deniedPermanently => 'Ditolak Permanen',
        AuthorizationStatus.notDetermined => 'Belum Ditentukan',
      };

      // ignore: deprecated_member_use
      _currentToken = await messaging.getToken();
      if (uid != null && _currentToken != null) {
        await _saveTokenToFirestore(uid, _currentToken!);
      }

      // ignore: deprecated_member_use
      messaging.onTokenRefresh.listen((newToken) {
        _currentToken = newToken;
        if (uid != null) {
          _saveTokenToFirestore(uid, newToken);
        }
      });

      // Foreground notification
      FirebaseMessaging.onMessage.listen((message) {
        _emitLog(message, 'Foreground');
      });

      // Background -> Opened
      FirebaseMessaging.onMessageOpenedApp.listen((message) {
        _emitLog(message, 'Background');
      });

      // Terminated -> Opened
      final initialMessage = await messaging.getInitialMessage();
      if (initialMessage != null) {
        _emitLog(initialMessage, 'Terminated');
      }
    } catch (e) {
      _permissionStatus = 'Gagal inisialisasi FCM: $e';
    }
  }

  Future<void> saveTokenForUser(String uid) async {
    if (_currentToken == null || Firebase.apps.isEmpty) return;
    await _saveTokenToFirestore(uid, _currentToken!);
  }

  Future<void> _saveTokenToFirestore(String uid, String token) async {
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('fcm_tokens')
          .doc(token)
          .set({
            'token': token,
            'platform': defaultTargetPlatform.name,
            'updatedAt': FieldValue.serverTimestamp(),
          });
    } catch (e) {
      debugPrint('[FCM] Gagal menyimpan token ke Firestore: $e');
    }
  }

  void _emitLog(RemoteMessage message, String source) {
    _messageController.add(
      FcmNotificationLog(
        title: message.notification?.title ?? 'Pengingat StudyPlanner',
        body:
            message.notification?.body ??
            'Cek jadwal kuliah dan tenggat tugas Anda.',
        source: source,
        receivedAt: DateTime.now(),
      ),
    );
  }
}
