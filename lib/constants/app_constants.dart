import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

/// Konstanta Identitas Mahasiswa
const String studentName = 'Michael Marcel Hartono';
const String studentId = '2455011003';

/// Daftar Topik Praktikum
final List<Map<String, dynamic>> topics = [
  {'title': 'Git & GitHub', 'subtitle': 'Version control', 'done': true},
  {'title': 'Dart Fundamentals', 'subtitle': 'Language basics', 'done': true},
  {
    'title': 'Flutter UI Fundamentals',
    'subtitle': 'Widgets & layout',
    'done': false,
  },
  {
    'title': '$studentId - $studentName',
    'subtitle': 'Pemilik aplikasi',
    'done': false,
  },
];

/// Fallback data jika JSON belum selesai dimuat atau terjadi kendala I/O
final List<Map<String, dynamic>> fallbackCourses = const [
  {'code': 'MOB01', 'title': 'Git & GitHub', 'credits': 2, 'status': 'done'},
  {
    'code': 'MOB02',
    'title': 'Dart Fundamentals',
    'credits': 2,
    'status': 'done',
  },
  {
    'code': 'MOB03',
    'title': 'Flutter UI Fundamentals',
    'credits': 3,
    'status': 'active',
  },
  {'code': 'MOB04', 'title': 'Navigation', 'credits': 2, 'status': 'planned'},
  {
    'code': 'MOB05',
    'title': 'State Management',
    'credits': 3,
    'status': 'planned',
  },
  {
    'code': 'MOB06',
    'title': 'Testing & Deployment',
    'credits': 2,
    'status': 'planned',
  },
];

/// Helper untuk memuat data mahasiswa dari JSON asset
Future<Map<String, dynamic>> loadStudentData() async {
  final jsonString = await rootBundle.loadString(
    'assets/data/student_data.json',
  );
  return jsonDecode(jsonString) as Map<String, dynamic>;
}
