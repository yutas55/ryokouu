import 'package:flutter/material.dart' hide Text;
import 'package:ryokou/bahasa.dart';
import 'models/motor.dart';
import 'theme/pegawai_colors.dart';
import 'widgets/pegawai_widgets.dart';

class PegawaiInfoPenyewaanScreen extends StatefulWidget {
  const PegawaiInfoPenyewaanScreen({super.key});
  @override
  State<PegawaiInfoPenyewaanScreen> createState() => _PegawaiInfoPenyewaanScreenState();
}

class _PegawaiInfoPenyewaanScreenState extends State<PegawaiInfoPenyewaanScreen> {
  int _tab = 0;
  static const _tabs = ['Daftar Transaksi', 'Jaminan', 'Pemeriksaan'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PegawaiColors.bg,
      appBar: const PegawaiTopBar(title: 'Info Penyewaan'),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          _tabBar(),
          const SizedBox(height: 12),
          _transaksi(
            id: 'TRX-20231024-01',
            status: 'Aktif Dipesan',
            statusBg: PegawaiColors.infoBg,
            statusFg: PegawaiColors.infoFg,
            email: 'budi.santoso@mail.com',
            periode: '24 Okt - 27 Okt 2023',
            subtotal: 450000,
            detail: true,
          ),
          const SizedBox(height: 12),
          _transaksi(
            id: 'TRX-20231024-02',
            status: 'Menunggu Unit',
            statusBg: PegawaiColors.warnBg,
            statusFg: PegawaiColors.warnFg,
            email: 'sari.dewi@mail.com',
            periode: '25 Okt - 26 Okt 2023',
            subtotal: 180000,
            detail: false,
          ),
        ],
      ),
    );
  }

  Widget _tabBar() => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: PegawaiColors.border),
        ),
        child: Row(
          children: List.generate(_tabs.length, (i) {
            final sel = _tab == i;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _tab = i),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: sel ? PegawaiColors.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(_tabs[i],
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: sel ? Colors.white : PegawaiColors.textMuted)),
                ),
              ),
            );
          }),
        ),
      );

  Widget _transaksi({
    required String id,
    required String status,
    required Color statusBg,
    required Color statusFg,
    required String email,
    required String periode,
    required int subtotal,
    required bool detail,
  }) {
    return PegawaiCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('ID TRANSAKSI',
                      style: TextStyle(fontSize: 9, color: PegawaiColors.textMuted)),
                  const SizedBox(height: 2),
                  Text(id, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                ],
              ),
              StatusPill(label: status, bg: statusBg, fg: statusFg),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: PegawaiColors.field, borderRadius: BorderRadius.circular(10)),
            child: Column(
              children: [
                KeyValueRow('Email Penyewa', email),
                KeyValueRow('Periode Sewa', periode),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
                color: PegawaiColors.infoBg.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(10)),
            child: KeyValueRow('Subtotal Harga', formatRupiah(subtotal), bold: true),
          ),
          if (detail) ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text('Verifikasi Jaminan',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                StatusPill(label: 'Lengkap', bg: PegawaiColors.okBg, fg: PegawaiColors.okFg),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: const [
                ChoicePill(label: 'KTP / SIM', icon: Icons.badge_outlined),
                SizedBox(width: 8),
                ChoicePill(label: 'Tiket / Domisili', icon: Icons.confirmation_number_outlined),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text('Pemeriksaan Motor',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                StatusPill(
                    label: 'Penyewaan', bg: PegawaiColors.warnBg, fg: PegawaiColors.warnFg),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final label in ['Depan', 'Belakang', 'Kiri', 'Kanan'])
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Column(
                        children: [
                          const AspectRatio(aspectRatio: 1, child: MotorThumb(size: 60)),
                          const SizedBox(height: 3),
                          Text(label,
                              style: const TextStyle(fontSize: 9, color: PegawaiColors.textMuted)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            const Text('Kondisi: Body mulus, ban tebal, lampu & rem berfungsi normal.',
                style: TextStyle(fontSize: 10, color: PegawaiColors.textMuted)),
            const SizedBox(height: 12),
            PrimaryButton(
                label: 'Konfirmasi Penyerahan Unit', icon: Icons.check_circle_outline, height: 46),
          ],
        ],
      ),
    );
  }
}