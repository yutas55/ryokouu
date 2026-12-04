import 'package:flutter/material.dart' hide Text;
import 'package:ryokou/bahasa.dart';

import 'models/motor.dart';
import 'theme/app_colors.dart';
import 'widgets/motor_cards.dart';
import 'widgets/navbar.dart';
import 'widgets/topbar.dart';

class BerandaScreen extends StatelessWidget {
  const BerandaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Tetap menampilkan Vario 125 dan Honda Beat Deluxe
    final rekomendasi = dataMotor.where((m) => m.tersedia).take(2).toList();

    return Scaffold(
      backgroundColor: AppColors.bg(context),
      appBar: const RyokouTopBar(title: 'BERANDA'),
      bottomNavigationBar: const RyokouNavBar(current: NavTab.beranda),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          // 1. Banner Utama
          Container(
            width: double.infinity,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0E4752), Color(0xFF06323B)],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1A06323B),
                  blurRadius: 14,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -28,
                  bottom: -28,
                  child: Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(12),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Sewa Motor Harian Hemat dan\nCepat di Malang & Batu',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text.rich(
                        TextSpan(
                          style: TextStyle(
                            color: Colors.white.withAlpha(215),
                            fontSize: 12.5,
                            height: 1.45,
                          ),
                          children: const [
                            TextSpan(
                              text:
                                  'Jelajahi Batu, dan Malang tanpa ribet. Unit '
                                  'terawat servis rutin, garansi tepat waktu, '
                                  'serta disediakan ',
                            ),
                            TextSpan(
                              text: 'Helm & Jas Hujan!',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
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
          const SizedBox(height: 14),

          // 2. Banner Layanan Antar-Jemput Gratis
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 18, 18, 18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0A5B50), Color(0xFF0F7668)],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x140A5B50),
                  blurRadius: 12,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Gratis Antar untuk daerah kota\nMalang & Batu',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(28),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withAlpha(65),
                      width: 1,
                    ),
                  ),
                  child: const Icon(
                    Icons.location_on_outlined,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // 3. Jaminan Kualitas Unit RYOKOU
          _judulBagian(context, 'Jaminan Kualitas Unit RYOKOU'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface(context),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.line(context)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0A000000),
                  blurRadius: 10,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.accent(context), width: 1.8),
                  ),
                  child: Icon(
                    Icons.check_rounded,
                    size: 20,
                    color: AppColors.accent(context),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Standar Kualitas & Perawatan Unit',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.title(context),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Setiap unit motor RYOKOU rutin diservis berkala, '
                        'dicek tekanan ban, rem, serta kelistrikan sebelum '
                        'diserahkan.',
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.5,
                          color: AppColors.sub(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // 4. Rekomendasi Motor (Vario 125 & Honda Beat Deluxe)
          Row(
            children: [
              Expanded(child: _judulBagian(context, 'Rekomendasi Motor')),
              GestureDetector(
                onTap: () => Navigator.of(
                  context,
                ).pushReplacementNamed(NavTab.produk.route),
                child: Text(
                  'Lihat Semua >',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accent(context),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          ...rekomendasi.map(
            (m) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: MotorListCard(motor: m),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _judulBagian(BuildContext context, String teks) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: AppColors.accent(context),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          teks,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 15,
            color: AppColors.title(context),
          ),
        ),
      ],
    );
  }
}