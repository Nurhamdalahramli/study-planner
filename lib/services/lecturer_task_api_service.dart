import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/lecturer_task.dart';

class ApiException implements Exception {
  const ApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

class LecturerTaskApiService {
  LecturerTaskApiService({
    http.Client? client,
    this.baseUrl = 'https://jsonplaceholder.typicode.com',
    this.timeout = const Duration(seconds: 10),
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;
  final Duration timeout;

  Future<List<LecturerTask>> fetchLecturerTasks({int limit = 15}) async {
    final uri = Uri.parse('$baseUrl/todos?_limit=$limit');
    try {
      final response = await _client.get(uri).timeout(timeout);
      if (response.statusCode != 200) {
        throw ApiException(
          'Gagal memuat tugas dosen (HTTP ${response.statusCode}).',
        );
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! List) {
        throw const ApiException('Format respons API tidak valid.');
      }
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(LecturerTask.fromJson)
          .toList();
    } on TimeoutException {
      throw const ApiException(
        'Koneksi timeout. Server tidak merespons dalam batas waktu.',
      );
    } on SocketException {
      throw const ApiException(
        'Tidak ada koneksi internet. Periksa jaringan Anda.',
      );
    } on FormatException {
      throw const ApiException('Gagal membaca data JSON dari server.');
    }
  }

  Future<LecturerTask> createLecturerTask({
    required String title,
    int userId = 1,
    bool completed = false,
  }) async {
    final uri = Uri.parse('$baseUrl/todos');
    final payload = LecturerTask(
      userId: userId,
      title: title,
      completed: completed,
    );
    try {
      final response = await _client
          .post(
            uri,
            headers: const {'Content-Type': 'application/json; charset=UTF-8'},
            body: jsonEncode(payload.toJson()),
          )
          .timeout(timeout);
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw ApiException(
          'Gagal mengirim tugas baru (HTTP ${response.statusCode}).',
        );
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const ApiException('Respons pembuatan tugas tidak valid.');
      }
      return LecturerTask.fromJson(decoded);
    } on TimeoutException {
      throw const ApiException(
        'Permintaan kirim tugas timeout. Coba beberapa saat lagi.',
      );
    } on SocketException {
      throw const ApiException(
        'Sedang offline. Tidak dapat mengirim tugas ke server.',
      );
    }
  }
}
