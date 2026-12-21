import 'package:flutter/material.dart';
import '../constants/app_constants.dart';

/// Reusable Widget 1: Banner Identitas Mahasiswa
/// Menampilkan Nama, NIM, dan Prodi pada UI secara konsisten dan responsif.
class IdentityBanner extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData leadingIcon;
  final Color primaryColor;

  const IdentityBanner({
    super.key,
    this.title = 'Course Explorer • Mini Project',
    this.subtitle = 'TRPL Universitas Pendidikan Ganesha',
    this.leadingIcon = Icons.school_rounded,
    this.primaryColor = Colors.indigo,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      color: primaryColor,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: Colors.white,
              child: Icon(leadingIcon, color: primaryColor, size: 28),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.amberAccent,
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    studentName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'NIM: $studentId  •  $subtitle',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
