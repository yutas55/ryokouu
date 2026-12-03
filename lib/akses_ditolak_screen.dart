import 'package:flutter/material.dart' hide Text;
import 'package:ryokou/bahasa.dart';

import 'data/auth_service.dart';
import 'theme/app_colors.dart';
import 'widgets/navbar.dart';

/// Ditampilkan oleh RoleGuard (main.dart) saat akun tidak punya peran yang
/// dibutuhkan halaman tujuan (mis. user biasa / tamu membuka halaman pegawai).
class AksesDitolakScreen extends StatelessWidget {
  final bool sudahLogin;
  const AksesDitolakScreen({super.key, required this.sudahLogin});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock_outline_rounded, size: 64, color: AppColors.primary),
                const SizedBox(height: 16),
                const Text(
                  'Akses Ditolak',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textTitle,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  sudahLogin
                      ? 'Halaman ini khusus pegawai. Akun kamu tidak memiliki izin untuk membukanya.'
                      : 'Halaman ini khusus pegawai. Silakan masuk dengan akun pegawai.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.textMuted),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(
                      sudahLogin ? NavTab.beranda.route : AuthRoutes.masuk,
                      (_) => false,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(sudahLogin ? 'Kembali ke Beranda' : 'Masuk'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}