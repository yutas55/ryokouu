import 'package:flutter/material.dart';

import 'data/auth_service.dart';
import 'theme/app_assets.dart';
import 'widgets/common_widgets.dart';
import 'widgets/navbar.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _mulai();
  }

  /// Splash minimal 2 detik, sambil membaca status login dari perangkat.
  ///  - sudah login sebagai pegawai -> Beranda Pegawai
  ///  - sudah login sebagai user     -> Beranda
  ///  - belum login                  -> Form Pendaftaran
  Future<void> _mulai() async {
    await Future.wait([
      AuthService.init(),
      Future<void>.delayed(const Duration(seconds: 2)),
    ]);
    if (!mounted) return;
    final String tujuan;
    if (!AuthService.sudahLogin) {
      tujuan = AuthRoutes.daftar;
    } else if (AuthService.adalahPegawai) {
      tujuan = PegawaiRoutes.beranda;
    } else {
      tujuan = NavTab.beranda.route;
    }
    Navigator.pushReplacementNamed(context, tujuan);
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: AssetImg(
          AppAssets.logo,
          width: 160,
          height: 160,
          fallbackIcon: Icons.two_wheeler,
        ),
      ),
    );
  }
}