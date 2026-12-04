import 'package:flutter/material.dart' hide Text;
import 'package:ryokou/bahasa.dart';

import 'models/motor.dart';
import 'theme/pegawai_colors.dart';
import 'widgets/pegawai_widgets.dart';

class PegawaiInfoPenyewaanScreen extends StatefulWidget {
  const PegawaiInfoPenyewaanScreen({super.key});
  @override
  State<PegawaiInfoPenyewaanScreen> createState() =>
      _PegawaiInfoPenyewaanScreenState();
}

class _PegawaiInfoPenyewaanScreenState
    extends State<PegawaiInfoPenyewaanScreen> {
  int _tab = 0;
  static const _tabs = ['Daftar Transaksi', 'Jaminan', 'Pemeriksaan'];

  bool _buktiPendukungTerverifikasi = false;
  bool _jaminanLengkap = false;
  bool _unitDiserahkan = false;
  final Set<String> _sisiDiperiksa = {};

  void _pesan(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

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
          if (_tab == 0) ...[
            _kartuRingkas(
              id: 'TRX-20231024-01',
              status: _unitDiserahkan ? 'Unit Diserahkan' : 'Aktif Dipesan',
              statusBg:
                  _unitDiserahkan ? PegawaiColors.okBg : PegawaiColors.infoBg,
              statusFg:
                  _unitDiserahkan ? PegawaiColors.okFg : PegawaiColors.infoFg,
              email: 'budi.santoso@mail.com',
              periode: '24 Okt - 27 Okt 2023',
              subtotal: 450000,
              tombolLabel: _jaminanLengkap ? 'Lihat Pemeriksaan' : 'Cek Jaminan',
              onTapTombol: () => setState(() => _tab = _jaminanLengkap ? 2 : 1),
            ),
            const SizedBox(height: 12),
            _kartuRingkas(
              id: 'TRX-20231024-02',
              status: 'Menunggu Unit',
              statusBg: PegawaiColors.warnBg,
              statusFg: PegawaiColors.warnFg,
              email: 'sari.dewi@mail.com',
              periode: '25 Okt - 26 Okt 2023',
              subtotal: 180000,
            ),
          ] else if (_tab == 1) ...[
            _kartuJaminan(),
            const SizedBox(height: 12),
            _kartuRingkas(
              id: 'TRX-20231024-02',
              status: 'Menunggu Unit',
              statusBg: PegawaiColors.warnBg,
              statusFg: PegawaiColors.warnFg,
              email: 'sari.dewi@mail.com',
              periode: '25 Okt - 26 Okt 2023',
              subtotal: 180000,
            ),
          ] else ...[
            _kartuPemeriksaan(),
            const SizedBox(height: 12),
            _kartuRingkas(
              id: 'TRX-20231024-02',
              status: 'Menunggu Unit',
              statusBg: PegawaiColors.warnBg,
              statusFg: PegawaiColors.warnFg,
              email: 'sari.dewi@mail.com',
              periode: '25 Okt - 26 Okt 2023',
              subtotal: 180000,
            ),
          ],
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
              child: Text(
                _tabs[i],
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: sel ? Colors.white : PegawaiColors.textMuted,
                ),
              ),
            ),
          ),
        );
      }),
    ),
  );

  Widget _headerTransaksi({
    required String id,
    required String status,
    required Color statusBg,
    required Color statusFg,
    required String email,
    required String periode,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ID TRANSAKSI',
                  style: TextStyle(
                    fontSize: 9,
                    color: PegawaiColors.textMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  id,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            StatusPill(label: status, bg: statusBg, fg: statusFg),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: PegawaiColors.field,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              KeyValueRow('Email Penyewa', email),
              KeyValueRow('Periode Sewa', periode),
            ],
          ),
        ),
      ],
    );
  }

  Widget _kartuRingkas({
    required String id,
    required String status,
    required Color statusBg,
    required Color statusFg,
    required String email,
    required String periode,
    required int subtotal,
    String? tombolLabel,
    VoidCallback? onTapTombol,
  }) {
    return PegawaiCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _headerTransaksi(
            id: id,
            status: status,
            statusBg: statusBg,
            statusFg: statusFg,
            email: email,
            periode: periode,
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: PegawaiColors.infoBg.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(10),
            ),
            child: KeyValueRow(
              'Subtotal Harga',
              formatRupiah(subtotal),
              bold: true,
            ),
          ),
          if (tombolLabel != null && onTapTombol != null) ...[
            const SizedBox(height: 10),
            PrimaryButton(
              label: tombolLabel,
              icon: Icons.arrow_forward_rounded,
              height: 42,
              onPressed: onTapTombol,
            ),
          ],
        ],
      ),
    );
  }

  // ---------- Tab 2: Jaminan ----------

  Widget _kartuJaminan() {
    return PegawaiCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _headerTransaksi(
            id: 'TRX-20231024-01',
            status: _jaminanLengkap ? 'Terverifikasi' : 'Perlu Verifikasi',
            statusBg:
                _jaminanLengkap ? PegawaiColors.okBg : PegawaiColors.warnBg,
            statusFg:
                _jaminanLengkap ? PegawaiColors.okFg : PegawaiColors.warnFg,
            email: 'budi.santoso@mail.com',
            periode: '24 Okt - 27 Okt 2023',
          ),
          const SizedBox(height: 12),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Daftar Dokumen Jaminan',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
              ),
              Text(
                '2 Dokumen',
                style: TextStyle(fontSize: 11, color: PegawaiColors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _dokumenJaminan(
            judul: 'Dokumen Identitas',
            jenis: 'KTP / SIM / Paspor',
            namaFile: 'ktp_budi_santoso.jpg',
            infoFile: 'Diunggah 24 Okt 2023 • 1.2 MB',
            status: 'Terverifikasi',
            statusBg: PegawaiColors.okBg,
            statusFg: PegawaiColors.okFg,
            ikon: Icons.badge_outlined,
            aksiLabel: 'Lihat',
            onAksi: () => _pesan('Membuka ktp_budi_santoso.jpg'),
          ),
          const SizedBox(height: 8),
          _dokumenJaminan(
            judul: 'Bukti Pendukung',
            jenis: 'Tiket / Domisili / Tiket Penginapan',
            namaFile: 'tiket_penginapan.pdf',
            infoFile: _buktiPendukungTerverifikasi
                ? 'Terverifikasi oleh staf'
                : 'Ketuk untuk unggah ulang / cek',
            status:
                _buktiPendukungTerverifikasi ? 'Terverifikasi' : 'Menunggu Cek',
            statusBg: _buktiPendukungTerverifikasi
                ? PegawaiColors.okBg
                : PegawaiColors.warnBg,
            statusFg: _buktiPendukungTerverifikasi
                ? PegawaiColors.okFg
                : PegawaiColors.warnFg,
            ikon: Icons.confirmation_number_outlined,
            aksiLabel: _buktiPendukungTerverifikasi ? 'Lihat' : 'Unggah',
            onAksi: () {
              setState(() => _buktiPendukungTerverifikasi = true);
              _pesan('Bukti pendukung ditandai terverifikasi');
            },
          ),
          const SizedBox(height: 12),
          const Text(
            'Catatan Verifikasi Staf',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: PegawaiColors.field,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              _jaminanLengkap
                  ? 'Semua dokumen jaminan telah sesuai dan lengkap.'
                  : 'KTP sudah sesuai dan terbaca jelas. Menunggu pengecekan akhir bukti penginapan.',
              style: const TextStyle(
                fontSize: 11.5,
                height: 1.4,
                color: PegawaiColors.textMuted,
              ),
            ),
          ),
          const SizedBox(height: 12),
          PrimaryButton(
            label: _jaminanLengkap
                ? 'Jaminan Sudah Lengkap'
                : 'Konfirmasi Jaminan Lengkap',
            icon: Icons.check_circle_outline,
            height: 46,
            onPressed: () {
              setState(() {
                _buktiPendukungTerverifikasi = true;
                _jaminanLengkap = true;
              });
              _pesan('Jaminan TRX-20231024-01 dikonfirmasi lengkap');
            },
          ),
        ],
      ),
    );
  }

  Widget _dokumenJaminan({
    required String judul,
    required String jenis,
    required String namaFile,
    required String infoFile,
    required String status,
    required Color statusBg,
    required Color statusFg,
    required IconData ikon,
    required String aksiLabel,
    required VoidCallback onAksi,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: PegawaiColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    judul,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    jenis,
                    style: const TextStyle(
                      fontSize: 10,
                      color: PegawaiColors.textMuted,
                    ),
                  ),
                ],
              ),
              StatusPill(label: status, bg: statusBg, fg: statusFg),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: PegawaiColors.field,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(ikon, size: 18, color: PegawaiColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        namaFile,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        infoFile,
                        style: const TextStyle(
                          fontSize: 10,
                          color: PegawaiColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: onAksi,
                  style: TextButton.styleFrom(
                    foregroundColor: PegawaiColors.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    minimumSize: const Size(0, 30),
                  ),
                  child: Text(
                    aksiLabel,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Tab 3: Pemeriksaan ----------

  Widget _kartuPemeriksaan() {
    return PegawaiCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _headerTransaksi(
            id: 'TRX-20231024-01',
            status: _unitDiserahkan ? 'Unit Diserahkan' : 'Aktif Dipesan',
            statusBg:
                _unitDiserahkan ? PegawaiColors.okBg : PegawaiColors.infoBg,
            statusFg:
                _unitDiserahkan ? PegawaiColors.okFg : PegawaiColors.infoFg,
            email: 'budi.santoso@mail.com',
            periode: '24 Okt - 27 Okt 2023',
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: PegawaiColors.infoBg.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(10),
            ),
            child: KeyValueRow(
              'Subtotal Harga',
              formatRupiah(450000),
              bold: true,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Verifikasi Jaminan',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
              ),
              StatusPill(
                label: _jaminanLengkap ? 'Lengkap' : 'Lengkap',
                bg: PegawaiColors.okBg,
                fg: PegawaiColors.okFg,
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Row(
            children: [
              ChoicePill(label: 'KTP / SIM', icon: Icons.badge_outlined),
              SizedBox(width: 8),
              ChoicePill(
                label: 'Tiket / Domisili',
                icon: Icons.confirmation_number_outlined,
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Pemeriksaan Motor',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
              ),
              StatusPill(
                label: 'Penyewaan',
                bg: PegawaiColors.warnBg,
                fg: PegawaiColors.warnFg,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final label in ['Depan', 'Belakang', 'Kiri', 'Kanan'])
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: GestureDetector(
                      onTap: () => setState(() {
                        _sisiDiperiksa.contains(label)
                            ? _sisiDiperiksa.remove(label)
                            : _sisiDiperiksa.add(label);
                      }),
                      child: Column(
                        children: [
                          AspectRatio(
                            aspectRatio: 1,
                            child: Container(
                              decoration: BoxDecoration(
                                color: _sisiDiperiksa.contains(label)
                                    ? PegawaiColors.okBg
                                    : PegawaiColors.field,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: _sisiDiperiksa.contains(label)
                                      ? PegawaiColors.okFg
                                      : Colors.transparent,
                                ),
                              ),
                              child: Icon(
                                _sisiDiperiksa.contains(label)
                                    ? Icons.check_circle_rounded
                                    : Icons.two_wheeler_rounded,
                                size: 22,
                                color: _sisiDiperiksa.contains(label)
                                    ? PegawaiColors.okFg
                                    : PegawaiColors.textMuted,
                              ),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            label,
                            style: const TextStyle(
                              fontSize: 9,
                              color: PegawaiColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Kondisi: Body mulus, ban tebal, lampu & rem berfungsi normal.',
            style: TextStyle(fontSize: 10, color: PegawaiColors.textMuted),
          ),
          const SizedBox(height: 12),
          PrimaryButton(
            label: _unitDiserahkan
                ? 'Unit Sudah Diserahkan'
                : 'Konfirmasi Penyerahan Unit',
            icon: Icons.check_circle_outline,
            height: 46,
            onPressed: () {
              setState(() => _unitDiserahkan = true);
              _pesan('Penyerahan unit TRX-20231024-01 dikonfirmasi');
            },
          ),
        ],
      ),
    );
  }
}