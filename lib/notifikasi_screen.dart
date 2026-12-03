import 'package:flutter/material.dart' hide Text;
import 'package:ryokou/bahasa.dart';

import 'data/notifikasi.dart';
import 'detail_denda_screen.dart';
import 'detail_motor_screen.dart';
import 'models/motor.dart';
import 'theme/app_colors.dart';

/// Gaya tampilan tiap jenis notifikasi (ikon, warna, dan label kecil).
class _Gaya {
  final String tag;
  final IconData icon;
  final Color bgIcon;
  final Color warnaIcon;
  final Color bgTag;
  final Color warnaTag;
  final Color warnaDot;
  final bool judulMerah;

  const _Gaya({
    required this.tag,
    required this.icon,
    required this.bgIcon,
    required this.warnaIcon,
    required this.bgTag,
    required this.warnaTag,
    required this.warnaDot,
    this.judulMerah = false,
  });
}

_Gaya _gaya(JenisNotifikasi j) => switch (j) {
  JenisNotifikasi.segeraBerakhir => const _Gaya(
    tag: 'Segera Berakhir',
    icon: Icons.hourglass_bottom_rounded,
    bgIcon: Color(0xFFFFE0CC),
    warnaIcon: Color(0xFF5B2E0A),
    bgTag: Color(0xFFFFD9B8),
    warnaTag: Color(0xFF8A4B14),
    warnaDot: Color(0xFF7A4B23),
  ),
  JenisNotifikasi.unitSiap => const _Gaya(
    tag: 'Unit Siap',
    icon: Icons.two_wheeler_rounded,
    bgIcon: Color(0xFFC2E9F4),
    warnaIcon: AppColors.primary,
    bgTag: Color(0xFFC2E9F4),
    warnaTag: AppColors.primary,
    warnaDot: Color(0xFF4A6470),
  ),
  JenisNotifikasi.tagihanDenda => const _Gaya(
    tag: 'Tagihan Denda',
    icon: Icons.warning_amber_rounded,
    bgIcon: Color(0xFFFFDAD6),
    warnaIcon: Color(0xFFBA1A1A),
    bgTag: Color(0xFFFFD9D6),
    warnaTag: Color(0xFF8E1114),
    warnaDot: Color(0xFFBA1A1A),
    judulMerah: true,
  ),
  JenisNotifikasi.infoWaktuSewa => const _Gaya(
    tag: 'Info Waktu Sewa',
    icon: Icons.schedule_rounded,
    bgIcon: Color(0xFFE7E8E9),
    warnaIcon: Color(0xFF1A1C1D),
    bgTag: Color(0xFFE7E8E9),
    warnaTag: Color(0xFF40484B),
    warnaDot: Color(0xFF8C8C8C),
  ),
};

/// Halaman Notifikasi (dibuka dari lonceng di topbar).
class NotifikasiScreen extends StatefulWidget {
  const NotifikasiScreen({super.key});

  @override
  State<NotifikasiScreen> createState() => _NotifikasiScreenState();
}

class _NotifikasiScreenState extends State<NotifikasiScreen> {
  static const _teksAbu = Color(0xFF40484B);
  static const _teksWaktu = Color(0xFF6B7280);
  static const _garis = Color(0xFFEDEEEF);

  /// Filter tanggal (null = semua tanggal).
  DateTime? _tanggal;

  /// true kalau filter berasal dari tombol "Hari Ini".
  bool _modeHariIni = false;

  // ---------- Data turunan ----------

  DateTime get _hariIni {
    final s = waktuSekarangNotifikasi;
    return DateTime(s.year, s.month, s.day);
  }

  bool _sama(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  List<Notifikasi> get _hasil => daftarNotifikasiAktif
      .where((n) => _tanggal == null || _sama(n.waktu, _tanggal!))
      .toList();

  // ---------- Format ----------

  static const _bulan = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  String _dd(int n) => n.toString().padLeft(2, '0');

  String _tglAngka(DateTime d) => '${_dd(d.day)}/${_dd(d.month)}/${d.year}';

  /// "15 menit yang lalu", "2 jam yang lalu", "09:00 WIB",
  /// "Kemarin, 16:30 WIB", atau "12 Okt 2024, 08:00 WIB".
  String _labelWaktu(DateTime w) {
    final sekarang = waktuSekarangNotifikasi;
    final selisih = sekarang.difference(w);
    final bedaHari = _hariIni.difference(DateTime(w.year, w.month, w.day)).inDays;
    final jam = '${_dd(w.hour)}:${_dd(w.minute)} WIB';

    if (bedaHari == 0) {
      if (selisih.inMinutes < 1) return 'Baru saja';
      if (selisih.inMinutes < 60) return '${selisih.inMinutes} menit yang lalu';
      if (selisih.inHours < 3) return '${selisih.inHours} jam yang lalu';
      return jam;
    }
    if (bedaHari == 1) return 'Kemarin, $jam';
    return '${w.day} ${_bulan[w.month - 1]} ${w.year}, $jam';
  }

  // ---------- Aksi ----------

  void _pesan(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(teks)),
    );
  }

  void _tandaiSemuaDibaca() {
    final aktif = daftarNotifikasiAktif;
    final adaBelum = aktif.any((n) => !n.dibaca);
    for (final n in aktif) {
      n.dibaca = true;
    }
    perbaruiBelumDibaca();
    setState(() {});
    _pesan(
      adaBelum
          ? 'Semua notifikasi ditandai dibaca'
          : 'Semua notifikasi sudah dibaca',
    );
  }

  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggal ?? _hariIni,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: tr('Pilih tanggal notifikasi'),
    );
    if (hasil != null && mounted) {
      setState(() {
        _tanggal = hasil;
        _modeHariIni = false;
      });
    }
  }

  void _toggleHariIni() {
    setState(() {
      if (_modeHariIni) {
        _tanggal = null;
        _modeHariIni = false;
      } else {
        _tanggal = _hariIni;
        _modeHariIni = true;
      }
    });
  }

  void _hapusFilterTanggal() {
    setState(() {
      _tanggal = null;
      _modeHariIni = false;
    });
  }

  void _bukaNotifikasi(Notifikasi n) {
    if (!n.dibaca) {
      n.dibaca = true;
      perbaruiBelumDibaca();
      setState(() {});
    }

    if (n.aksi == AksiNotifikasi.detailMotor) {
      final cocok = dataMotor.where((m) => m.platNo == n.platMotor);
      if (cocok.isNotEmpty) {
        bukaDetailMotor(context, cocok.first, status: n.statusTampil);
      }
    } else if (n.aksi == AksiNotifikasi.detailDenda) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const DetailDendaScreen()),
      );
    }
  }

  // ---------- Halaman ----------

  @override
  Widget build(BuildContext context) {
    final hasil = _hasil;

    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 2,
        scrolledUnderElevation: 2,
        shadowColor: const Color(0x1F000000),
        centerTitle: true,
        leading: IconButton(
          tooltip: tr('Kembali'),
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(
            Icons.arrow_back_rounded,
            size: 26,
            color: AppColors.profilText,
          ),
        ),
        title: const Text(
          'Notifikasi',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: AppColors.profilText,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 22, 16, 32),
        children: [
          _kepala(),
          const SizedBox(height: 20),
          _barisFilter(),
          const SizedBox(height: 20),
          if (hasil.isEmpty)
            _kosong()
          else
            for (final n in hasil) _kartu(n),
        ],
      ),
    );
  }

  Widget _kepala() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'AKTIVITAS & TRANSAKSI',
                style: TextStyle(
                  fontSize: 13,
                  letterSpacing: 0.8,
                  color: _teksAbu,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Pemberitahuan Sewa',
                style: TextStyle(
                  fontSize: 27,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.chevron,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Material(
          color: AppColors.tuneBg,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: _tandaiSemuaDibaca,
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.done_all_rounded, size: 18, color: _teksAbu),
                  SizedBox(width: 8),
                  Text(
                    'Tandai Dibaca',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: _teksAbu,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _barisFilter() {
    final adaTanggalPilihan = _tanggal != null && !_modeHariIni;

    return Row(
      children: [
        // ---- Pilih Tanggal ----
        Material(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(22),
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: _pilihTanggal,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 11, 12, 11),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 17,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    adaTanggalPilihan ? _tglAngka(_tanggal!) : 'Pilih Tanggal',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (adaTanggalPilihan)
                    GestureDetector(
                      onTap: _hapusFilterTanggal,
                      child: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: Colors.white,
                      ),
                    )
                  else
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 20,
                      color: Colors.white,
                    ),
                ],
              ),
            ),
          ),
        ),
        const Spacer(),
        // ---- Hari Ini ----
        Material(
          color: _modeHariIni ? const Color(0xFFC2E9F4) : AppColors.cardSoft,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: _toggleHariIni,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
              child: Text(
                'Hari Ini',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: _modeHariIni ? AppColors.primary : _teksAbu,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ---------- Kartu notifikasi ----------

  Widget _kartu(Notifikasi n) {
    final g = _gaya(n.jenis);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 12,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => _bukaNotifikasi(n),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _garis),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ---- ikon bulat ----
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: g.bgIcon,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(g.icon, size: 26, color: g.warnaIcon),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ---- label + waktu + titik belum dibaca ----
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: g.bgTag,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                g.tag,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: g.warnaTag,
                                ),
                              ),
                            ),
                            const Spacer(),
                            Flexible(
                              child: Text(
                                _labelWaktu(n.waktu),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: _teksWaktu,
                                ),
                              ),
                            ),
                            if (!n.dibaca) ...[
                              const SizedBox(width: 8),
                              Container(
                                width: 9,
                                height: 9,
                                decoration: BoxDecoration(
                                  color: g.warnaDot,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 10),
                        // ---- judul ----
                        Text(
                          n.judul,
                          style: TextStyle(
                            fontSize: 18,
                            height: 1.25,
                            fontWeight: FontWeight.w700,
                            color: g.judulMerah
                                ? const Color(0xFFBA1A1A)
                                : AppColors.profilText,
                          ),
                        ),
                        const SizedBox(height: 8),
                        // ---- isi ----
                        Text.rich(
                          TextSpan(
                            style: const TextStyle(
                              fontSize: 15,
                              height: 1.6,
                              color: _teksAbu,
                            ),
                            children: [
                              for (final s in n.isi)
                                TextSpan(
                                  text: s.teks,
                                  style: s.tebal
                                      ? TextStyle(
                                          fontWeight: FontWeight.w800,
                                          color: s.merah
                                              ? const Color(0xFFBA1A1A)
                                              : AppColors.profilText,
                                        )
                                      : null,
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
          ),
        ),
      ),
    );
  }

  Widget _kosong() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 32, vertical: 60),
      child: Column(
        children: [
          Icon(
            Icons.notifications_off_outlined,
            size: 56,
            color: AppColors.border,
          ),
          SizedBox(height: 12),
          Text(
            'Tidak ada notifikasi',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Coba pilih tanggal lain.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: AppColors.profilSubtext),
          ),
        ],
      ),
    );
  }
}