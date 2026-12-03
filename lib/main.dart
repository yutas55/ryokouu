import 'package:flutter/material.dart' hide Text;
import 'package:ryokou/bahasa.dart';

import 'akses_ditolak_screen.dart';
import 'beranda_screen.dart';
import 'daftar_screen.dart';
import 'data/auth_service.dart';
import 'lupa_sandi_screen.dart';
import 'masuk_screen.dart';
import 'pegawai_denda_screen.dart';
import 'pegawai_riwayat_screen.dart';
import 'pegawai_shell.dart';
import 'produk_screen.dart';
import 'profil_screen.dart';
import 'splash_screen.dart';
import 'theme/app_colors.dart';
import 'widgets/navbar.dart';

void main() => runApp(const RyokouApp());

// =====================================================================
//  SISTEM ROLE
//
//  Peran akun (enum Peran + Akun.peran) ada di data/auth_service.dart:
//    - Peran.user    : penyewa. Semua akun hasil pendaftaran = user.
//    - Peran.pegawai : staf RYOKOU. Tidak bisa dibuat lewat form daftar.
//
//  Aturan akses ditulis di RoleGuard di bawah. Setiap route yang dibuka
//  lewat Navigator (pushNamed, dll.) dicek di onGenerateRoute: kalau
//  peran akun tidak cocok, yang tampil AksesDitolakScreen.
//
//
//  Menambah halaman khusus pegawai: beri nama route berawalan
//  "/pegawai" (lihat PegawaiRoutes), lalu daftarkan di _bangunHalaman().
// =====================================================================
class RoleGuard {
  const RoleGuard._();

  /// Peran yang dibutuhkan sebuah route. null = bebas (tamu boleh).
  static Peran? peranDiperlukan(String? route) {
    if (route == null) return null;
    final dasar = PegawaiRoutes.beranda; // "/pegawai"
    if (route == dasar || route.startsWith('$dasar/')) return Peran.pegawai;
    return null;
  }

  /// [peran] = peran akun yang sedang login (null = belum login).
  static bool bolehAkses(String? route, Peran? peran) {
    final perlu = peranDiperlukan(route);
    return perlu == null || perlu == peran;
  }
}

class RyokouApp extends StatefulWidget {
  const RyokouApp({super.key});

  @override
  State<RyokouApp> createState() => _RyokouAppState();
}

class _RyokouAppState extends State<RyokouApp> {
  @override
  void initState() {
    super.initState();
    bahasaAktif.addListener(_bahasaBerubah);
  }

  @override
  void dispose() {
    bahasaAktif.removeListener(_bahasaBerubah);
    super.dispose();
  }

  void _bahasaBerubah() {
    if (mounted) bangunUlangSemua(context);
  }

  /// Memilih halaman untuk sebuah route, sudah termasuk pengecekan role.
  Widget _bangunHalaman(RouteSettings settings) {
    // 1. Penjaga role: tolak kalau peran akun tidak sesuai.
    if (!RoleGuard.bolehAkses(settings.name, AuthService.peranAktif)) {
      return AksesDitolakScreen(sudahLogin: AuthService.sudahLogin);
    }

    // 2. Halaman pegawai (sudah lolos pengecekan di atas).
    if (settings.name == PegawaiRoutes.beranda) return const PegawaiShell();
    if (settings.name == PegawaiRoutes.riwayat) {
      return const PegawaiRiwayatPenyewaanScreen();
    }
    if (settings.name == PegawaiRoutes.denda) return const PegawaiDendaScreen();

    // 3. Halaman user / umum.
    if (settings.name == NavTab.produk.route) return const ProdukScreen();
    if (settings.name == NavTab.profil.route) return const ProfilScreen();
    if (settings.name == AuthRoutes.daftar) return const DaftarScreen();
    if (settings.name == AuthRoutes.masuk) {
      return MasukScreen(kembaliKe: settings.arguments as String?);
    }
    if (settings.name == AuthRoutes.lupaSandi) {
      return LupaSandiScreen(kembaliKe: settings.arguments as String?);
    }
    return const BerandaScreen();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RYOKOU',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
      ),
      home: const SplashScreen(),
      onGenerateRoute: (settings) {
        final page = _bangunHalaman(settings);
        return PageRouteBuilder<void>(
          settings: settings,
          transitionDuration: const Duration(milliseconds: 200),
          reverseTransitionDuration: const Duration(milliseconds: 200),
          pageBuilder: (_, __, ___) => page,
          transitionsBuilder: (_, animation, __, child) =>
              FadeTransition(opacity: animation, child: child),
        );
      },
    );
  }
}