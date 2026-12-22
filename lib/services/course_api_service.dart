import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/course.dart';
import 'course_data_source.dart';

/// Tahap 4, 6, 7, 8 & 9: Implementasi REST API menggunakan package `http`.
/// Mendukung operasi CRUD penuh (GET, POST, PUT, DELETE) dengan status code
/// check dan pesan error informatif.
class CourseApiService implements CourseDataSource {
  final String baseUrl;
  final http.Client _client;

  CourseApiService(
    this.baseUrl, {
    http.Client? client,
  }) : _client = client ?? http.Client();

  Uri _coursesUri([int? id]) {
    final normalized = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    return Uri.parse(
      id == null ? '$normalized/courses' : '$normalized/courses/$id',
    );
  }

  @override
  Future<List<Course>> getCourses() async {
    try {
      final response = await _client
          .get(_coursesUri())
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        throw Exception(_statusMessage('mengambil course', response.statusCode));
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! List) {
        throw const FormatException('Format response JSON bukan List.');
      }

      return decoded
          .map((item) => Course.fromJson(item as Map<String, dynamic>))
          .toList();
    } on TimeoutException {
      throw Exception('Waktu koneksi habis (timeout). Periksa jaringan Anda.');
    } on http.ClientException {
      throw Exception('Tidak ada koneksi internet atau host tidak terjangkau.');
    } on FormatException catch (e) {
      throw Exception('Format JSON tidak valid: ${e.message}');
    }
  }

  @override
  Future<Course> createCourse(Course course) async {
    try {
      final response = await _client
          .post(
            _coursesUri(),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(course.toJson()),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        return Course.fromJson(decoded);
      }

      throw Exception(_statusMessage('membuat course', response.statusCode));
    } on TimeoutException {
      throw Exception('Waktu koneksi habis saat menyimpan course.');
    } on http.ClientException {
      throw Exception('Tidak ada koneksi internet saat menyimpan course.');
    }
  }

  @override
  Future<void> updateCourse(int id, Course course) async {
    try {
      final response = await _client
          .put(
            _coursesUri(id),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(course.toJson()),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(_statusMessage('memperbarui course', response.statusCode));
      }
    } on TimeoutException {
      throw Exception('Waktu koneksi habis saat memperbarui course.');
    } on http.ClientException {
      throw Exception('Tidak ada koneksi internet saat memperbarui course.');
    }
  }

  @override
  Future<void> deleteCourse(int id) async {
    try {
      final response = await _client
          .delete(_coursesUri(id))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(_statusMessage('menghapus course', response.statusCode));
      }
    } on TimeoutException {
      throw Exception('Waktu koneksi habis saat menghapus course.');
    } on http.ClientException {
      throw Exception('Tidak ada koneksi internet saat menghapus course.');
    }
  }

  String _statusMessage(String action, int code) {
    switch (code) {
      case 400:
        return 'Gagal $action (HTTP 400: Data request tidak valid).';
      case 401:
        return 'Gagal $action (HTTP 401: Belum terautentikasi).';
      case 403:
        return 'Gagal $action (HTTP 403: Akses ditolak / izin kurang).';
      case 404:
        return 'Gagal $action (HTTP 404: Endpoint/resource tidak ditemukan).';
      case 500:
        return 'Gagal $action (HTTP 500: Kesalahan internal server).';
      default:
        return 'Gagal $action (HTTP $code).';
    }
  }
}
