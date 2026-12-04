import 'package:flutter/material.dart' hide Text;
import 'package:ryokou/bahasa.dart';

import 'data/detail_motor.dart';
import 'models/motor.dart';
import 'testing.dart';
import 'theme/app_colors.dart';
import 'widgets/topbar.dart';

class DetailPenyewaanScreen extends StatelessWidget {
  final Motor motorFallback;
  const DetailPenyewaanScreen({super.key, required this.motorFallback});

  static const _garis = Color(0xFFE5E7EB);
  static const _teksAbu = Color(0xFF6B7280);
  static const _kuningBg = Color(0xFFFFFBEB);
  static const _kuningGaris = Color(0xFFFDE68A);
  static const _kuningTeks = Color(0xFF78350F);
  static const _kuningIkon = Color(0xFFB45309);
  static const _biruSoft = Color(0xFFE3F3F8);

  void _ubahLokasi(BuildContext context, String lokasiSaatIni) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Ubah Lokasi Pengembalian',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 10),
              for (final l in lokasiPopuler)
                ListTile(
                  selected: lokasiSaatIni == l.$2,
                  selectedTileColor: AppColors.cardSoft,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  leading: const Icon(
                    Icons.place_outlined,
                    color: AppColors.primary,
                  ),
                  title: Text(
                    l.$2,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.profilText,
                    ),
                  ),
                  trailing: lokasiSaatIni == l.$2
                      ? const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.primary,
                        )
                      : null,
                  onTap: () {
                    RyokouStateController.instance.ubahLokasiPengembalian(
                      l.$2,
                    );
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Lokasi pengembalian diubah ke ${l.$2}',
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: const RyokouTopBar(title: 'DETAIL PENYEWAAN'),
      body: AnimatedBuilder(
        animation: RyokouStateController.instance,
        builder: (context, _) {
          final data = RyokouStateController.instance.penyewaanAktif;
          final namaMotor = data?.namaMotor ?? motorFallback.nama;
          final durasi = data?.durasiHari ?? 1;
          final lokasiPertemuan =
              data?.lokasiPertemuan ?? lokasiPopuler.first.$2;
          final lokasiPengembalian =
              data?.lokasiPengembalian ?? lokasiPopuler.first.$2;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Material(
                    color: AppColors.tuneBg,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => Navigator.of(context).maybePop(),
                      child: const Padding(
                        padding: EdgeInsets.all(10),
                        child: Icon(
                          Icons.arrow_back_rounded,
                          size: 22,
                          color: AppColors.profilText,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Header Unit Motor
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                        color: _biruSoft,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.two_wheeler_rounded,
                        size: 24,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'UNIT MOTOR',
                            style: TextStyle(
                              fontSize: 12,
                              letterSpacing: 0.6,
                              fontWeight: FontWeight.w600,
                              color: _teksAbu,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            namaMotor,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textTitle,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Kartu Ringkasan Penyewaan
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _garis),
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.shadow,
                        blurRadius: 10,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      _barisInfo(
                        ikon: Icons.access_time_rounded,
                        label: 'Durasi Sewa',
                        nilai: '$durasi Hari',
                      ),
                      const Divider(height: 1, color: _garis),
                      _barisInfo(
                        ikon: Icons.location_on_outlined,
                        label: 'Lokasi Pertemuan',
                        nilai: lokasiPertemuan,
                      ),
                      const Divider(height: 1, color: _garis),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _ikonBulat(Icons.location_on_outlined),
                            const SizedBox(width: 12),
                            const Expanded(
                              flex: 4,
                              child: Padding(
                                padding: EdgeInsets.only(top: 6),
                                child: Text(
                                  'Lokasi Pengembalian',
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    color: _teksAbu,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 5,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    lokasiPengembalian,
                                    textAlign: TextAlign.right,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.profilText,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Material(
                                    color: _biruSoft,
                                    borderRadius: BorderRadius.circular(10),
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(10),
                                      onTap: () => _ubahLokasi(
                                        context,
                                        lokasiPengembalian,
                                      ),
                                      child: const Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 6,
                                        ),
                                        child: Text(
                                          'Ubah Lokasi',
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Kotak Info Kuning
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _kuningBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _kuningGaris),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        size: 20,
                        color: _kuningIkon,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Lokasi pengembalian bisa diubah jika waktu penyewaan kurang dari 4 jam.',
                          style: TextStyle(
                            fontSize: 13.5,
                            height: 1.45,
                            color: _kuningTeks,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _ikonBulat(IconData ikon) {
    return Container(
      width: 34,
      height: 34,
      decoration: const BoxDecoration(
        color: Color(0xFFF3F6F8),
        shape: BoxShape.circle,
      ),
      child: Icon(ikon, size: 18, color: AppColors.primary),
    );
  }

  Widget _barisInfo({
    required IconData ikon,
    required String label,
    required String nilai,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          _ikonBulat(ikon),
          const SizedBox(width: 12),
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(fontSize: 14.5, color: _teksAbu),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 5,
            child: Text(
              nilai,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.profilText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}