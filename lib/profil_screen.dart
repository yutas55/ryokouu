import 'package:flutter/material.dart' hide Text;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:ryokou/bahasa.dart';

import 'bantuan_screen.dart';
import 'detail_motor_screen.dart';
import 'data/status_pengguna.dart';
import 'detail_denda_screen.dart';
import 'informasi_denda_screen.dart';
import 'profile_screen.dart';
import 'riwayat_screen.dart';
import 'setting_screen.dart';
import 'theme/app_colors.dart';
import 'widgets/navbar.dart';
import 'widgets/topbar.dart';
import 'models/motor.dart';
import 'data/auth_service.dart';
import 'testing.dart';

/// Halaman tab Profil. Isinya berubah otomatis mengikuti variabel di
/// lib/data/status_pengguna.dart (sewaMotor, dendaKeterlambatan, dll).
class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  static const _versiApp = '2.4.1';
  bool get _login => AuthService.sudahLogin;
  // Tamu (belum login) tidak punya data sewa / denda.
  bool get _punyaDenda => _login && punyaDenda;
  bool get _sewa => _login && (RyokouStateController.instance.sedangMenyewa || (adalahAkunDebugSigma && sewaMotor));
    // Motor yang sedang disewa user (dicocokkan dengan nama/model di dataMotor).
  Motor _motorDisewa() {
    final target =
        RyokouStateController.instance.motorSedangDisewa ?? motorYangDisewa;
    return dataMotor.firstWhere(
      (m) => m.model == target || m.nama == target,
      orElse: () => dataMotor.first,
    );
  }

  void _buka(BuildContext context, Widget halaman) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => halaman));
  }

  // Icon ubah profil -> form data diri. Setelah kembali, kartu profil
  // dimuat ulang supaya nama/nomor yang baru langsung tampil.
  void _bukaEditProfil(BuildContext context) {
  // Belum login -> arahkan ke halaman Masuk (setelah masuk, kembali ke Profil).
  if (!_login) {
    Navigator.of(context).pushNamed(
      AuthRoutes.masuk,
      arguments: NavTab.profil.route,
    );
    return;
  }
  Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => const ProfileScreen()))
      .then((_) {
        if (mounted) setState(() {});
      });
}

  Future<void> _konfirmasiKeluar(BuildContext context) async {
    final keluar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar akun?'),
        content: const Text('Kamu akan keluar dari akun ini.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Keluar',
              style: TextStyle(color: AppColors.logout),
            ),
          ),
        ],
      ),
    );
    if (keluar == true && context.mounted) {
      await AuthService.keluar();
      if (!context.mounted) return;
      // Status login dihapus -> kembali ke Form Pendaftaran
      Navigator.of(context).pushNamedAndRemoveUntil(
        AuthRoutes.daftar,
        (route) => false,
      );
}
  }

  // ---------- Halaman ----------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: const RyokouTopBar(title: 'PROFIL'),
      bottomNavigationBar: const RyokouNavBar(current: NavTab.profil),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _kartuProfil(context),
            const SizedBox(height: 32),

            // ---- Setting & Bantuan ----
            _judul('Setting & Bantuan'),
            _kartu(
              child: Column(
                children: [
                  _baris(
                    icon: Icons.settings_outlined,
                    judul: 'Setting',
                    subjudul: 'Setting Tema Aplikasi, dll',
                    onTap: () => _buka(context, const SettingScreen()),
                  ),
                  _baris(
                    icon: Icons.contact_support_outlined,
                    judul: 'Bantuan',
                    subjudul: 'Beri laporan, atau lainnya',
                    onTap: () => _buka(context, const BantuanScreen()),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // ---- Riwayat & Denda (satu kartu, tiga baris sama rata) ----
            _judul('Riwayat & Denda'),
            _kartuDenda(context),
            const SizedBox(height: 40),

            _footer(context),
          ],
        ),
      ),
    );
  }

  // ---------- Komponen umum ----------

  Widget _judul(String teks) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        teks,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: AppColors.profilText,
        ),
      ),
    );
  }

  /// Kartu abu-abu muda. Memakai Material supaya efek sentuh (ripple)
  /// pada baris di dalamnya tetap terlihat.
  Widget _kartu({
    required Widget child,
    EdgeInsets padding = const EdgeInsets.symmetric(
      horizontal: 12,
      vertical: 8,
    ),
  }) {
    return SizedBox(
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 10,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Material(
          color: AppColors.cardSoft,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }

  /// Satu baris menu: bulatan icon + judul + keterangan + panah.
  /// [iconWidget] opsional, dipakai kalau icon-nya perlu dibuat khusus.
  Widget _baris({
    IconData? icon,
    Widget? iconWidget,
    required String judul,
    required String subjudul,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child:
                  iconWidget ??
                  Icon(icon, size: 22, color: AppColors.iconOnPrimary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    judul,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.profilText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subjudul,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.profilSubtext,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 22,
              color: AppColors.chevron,
            ),
          ],
        ),
      ),
    );
  }

  // ---------- Kartu profil ----------

  Widget _kartuProfil(BuildContext context) {
    if (!_login) return _kartuTamu(context);
    return _kartu(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _avatar(),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      namaPengguna,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: AppColors.profilText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      noHpPengguna,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.profilSubtext,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      emailPengguna,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12.5, color: AppColors.profilSubtext),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.lock_outline_rounded, size: 12, color: AppColors.profilSubtext),
                        const SizedBox(width: 4),
                        Text(
                          '•' * kataSandiPengguna.length.clamp(0, 12),
                          style: const TextStyle(
                            fontSize: 12.5,
                            letterSpacing: 1,
                            color: AppColors.profilSubtext,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const SizedBox(height: 6),
                    _badgeTerverifikasi(),
                  ],
                ),
              ),
              // Icon ubah profil
              Material(
                color: AppColors.tuneBg,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => _bukaEditProfil(context),
                  child: const Padding(
                    padding: EdgeInsets.all(12),
                    child: Icon(
                      Icons.tune_rounded,
                      size: 22,
                      color: AppColors.profilSubtext,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 84,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _tileStatusSewa()),
                const SizedBox(width: 12),
                Expanded(child: _tileAksi(context)),
              ],
            ),
          ),
        ],
      ),
    );
  }

/// Kartu profil saat belum login: pesan + tombol Masuk / Daftar.
Widget _kartuTamu(BuildContext context) {
  return _kartu(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            _avatar(),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Anda belum login',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: AppColors.profilText,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Masuk atau daftar untuk menyewa motor dan melihat riwayat.',
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.35,
                      color: AppColors.profilSubtext,
                    ),
                  ),
                ],
              ),
            ),
            // Ikon ubah profil: belum login -> diarahkan ke Masuk
            Material(
              color: AppColors.tuneBg,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => _bukaEditProfil(context),
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Icon(
                    Icons.tune_rounded,
                    size: 22,
                    color: AppColors.profilSubtext,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: FilledButton(
                onPressed: () => Navigator.of(context).pushNamed(
                  AuthRoutes.masuk,
                  arguments: NavTab.profil.route,
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Masuk',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton(
                onPressed: () =>
                    Navigator.of(context).pushNamed(AuthRoutes.daftar),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Daftar',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

  Widget _avatar() {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.avatarGrey, width: 3),
      ),
      child: const ClipOval(
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Icon(
            Icons.person_rounded,
            size: 48,
            color: AppColors.avatarGrey,
          ),
        ),
      ),
    );
  }

  Widget _badgeTerverifikasi() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.chipTersedia,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.verified_outlined, size: 13, color: Colors.white),
          SizedBox(width: 4),
          Text(
            'Terverifikasi',
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  /// Kotak kiri: abu-abu "Belum Menyewa Motor" atau hijau "Sedang Menyewa ..."
  /// (mengikuti variabel sewaMotor).
  Widget _tileStatusSewa() {
    final menyewa = _sewa;
    final warnaTeks = menyewa ? Colors.white : AppColors.profilText;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: menyewa ? AppColors.statusTersedia : AppColors.tileGrey,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'STATUS SEWA',
            style: TextStyle(
              fontSize: 9,
              height: 1.25,
              letterSpacing: 0.6,
              fontWeight: FontWeight.w500,
              color: menyewa ? Colors.white : AppColors.profilSubtext,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: menyewa
                ? Text.rich(
                    TextSpan(
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                        color: warnaTeks,
                      ),
                      children: [
                        const TextSpan(text: 'Sedang Menyewa\n'),
                        TextSpan(
                          text: motorYangDisewa,
                          style: const TextStyle(
                            decoration: TextDecoration.underline,
                            decorationColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  )
                : Text(
                    'Belum Menyewa\nMotor',
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.25,
                      fontWeight: FontWeight.w700,
                      color: warnaTeks,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  /// Kotak kanan (berubah otomatis):
  ///  - ada denda      -> merah  "Anda Memiliki Denda"
  ///  - sedang menyewa -> hijau tua "Lihat Detail Penyewaan"
  ///  - lainnya        -> hijau tua "Sewa Sekarang!"
  Widget _tileAksi(BuildContext context) {
    final String teks;
    final Color warna;
    final VoidCallback onTap;

    if (_punyaDenda) {
      teks = 'Anda Memiliki\nDenda';
      warna = AppColors.statusDisewa;
      onTap = () => _buka(context, const DetailDendaScreen());
    } else if (_sewa) {
      teks = 'Lihat Detail\nPenyewaan';
      warna = AppColors.primary;
      onTap = () => bukaDetailMotor(
        context,
        _motorDisewa(),
        status: StatusMotor.disewa,
      );
    } else {
      teks = 'Sewa\nSekarang!';
      warna = AppColors.primary;
      onTap = () =>
          Navigator.of(context).pushReplacementNamed(NavTab.produk.route);
    }

    return Material(
      color: warna,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    teks,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.25,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 26,
                color: Colors.white,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------- Riwayat & Denda ----------

  /// Icon uang dengan tanda seru kecil di pojok kanan bawah (Detail Denda).
  Widget _iconDetailDenda() {
    return Stack(
      alignment: Alignment.center,
      children: [
        const Icon(
          Icons.payments_outlined,
          size: 22,
          color: AppColors.iconOnPrimary,
        ),
        Positioned(
          right: 7,
          bottom: 8,
          child: Container(
            width: 10,
            height: 10,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Text(
              '!',
              style: TextStyle(
                fontSize: 8,
                height: 1,
                fontWeight: FontWeight.w900,
                color: AppColors.iconOnPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Satu kartu berisi tiga baris: Informasi Denda, Detail Denda, Riwayat.
  Widget _kartuDenda(BuildContext context) {
    final kartu = _kartu(
      child: Column(
        children: [
          _baris(
            icon: Icons.contact_support_outlined,
            judul: 'Informasi Denda',
            subjudul: 'Pelajari tentang denda pada Rental RYOKOU',
            onTap: () => _buka(context, const InformasiDendaScreen()),
          ),
          _baris(
            iconWidget: _iconDetailDenda(),
            judul: 'Detail Denda',
            subjudul: _punyaDenda
                ? 'Memiliki $jumlahDenda Denda'
                : 'Tidak Memiliki',
            onTap: () => _buka(context, const DetailDendaScreen()),
          ),
          _baris(
            icon: Icons.schedule_outlined,
            judul: 'Riwayat',
            subjudul: 'Riwayat Pemesanan, dll',
            onTap: () => _buka(context, const RiwayatScreen()),
          ),
        ],
      ),
    );

    if (_punyaDenda) return kartu;

    // Tanda seru merah di pojok kanan atas kartu (hanya kalau ada denda)
    return Stack(
      clipBehavior: Clip.none,
      children: [
        kartu,
        Positioned(
          top: -8,
          right: 10,
          child: SvgPicture.asset(
            'assets/icons/tanda_seru.svg',
            width: 22,
            height: 22,
          ),
        ),
      ],
    );
  }

  // ---------- Bawah halaman ----------

  Widget _footer(BuildContext context) {
    return Column(
      children: [
        const Text(
          'RYOKOU Rental Motor v$_versiApp',
          style: TextStyle(fontSize: 12, color: AppColors.profilSubtext),
        ),
          if (_login) ...[
        const SizedBox(height: 4),
        TextButton(
          onPressed: () => _konfirmasiKeluar(context),
          child: const Text(
            'Keluar Akun',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.logout,
            ),
          ),
        ),
      ],
      ],
    );
  }
}