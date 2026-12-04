import 'package:flutter/material.dart' hide Text;
import 'package:ryokou/bahasa.dart';
import 'models/motor.dart';
import 'theme/pegawai_colors.dart';
import 'widgets/pegawai_widgets.dart';

class _Trx {
  final String id;
  final String motor;
  final String kategori;
  final String namaPenyewa;
  final String email;
  final String noTelp;
  final String jaminan;
  final String tanggal;
  final String tglMulai;
  final String tglSelesai;
  final String lokasiAmbil;
  final String lokasiKembali;
  final String metode;
  final String status;
  final int total;
  final int denda;
  final bool lunas;

  String get penyewa => '$namaPenyewa • $email';

  const _Trx({
    required this.id,
    required this.motor,
    required this.kategori,
    required this.namaPenyewa,
    required this.email,
    required this.noTelp,
    required this.jaminan,
    required this.tanggal,
    required this.tglMulai,
    required this.tglSelesai,
    required this.lokasiAmbil,
    required this.lokasiKembali,
    required this.metode,
    required this.status,
    required this.total,
    this.denda = 0,
    this.lunas = true,
  });
}

const _data = <_Trx>[
  _Trx(
    id: 'TRX-20231024-01',
    motor: 'Honda Vario 160 • B 4821 KLP',
    kategori: 'Unit Matic • RYOKOU Fleet',
    namaPenyewa: 'Rina Pratama',
    email: 'rina.pratama@mail.com',
    noTelp: '+62 812-3456-7890',
    jaminan: 'KTP Asli & Tiket Kereta',
    tanggal: '24 Okt 2023 - 24 Okt 2023',
    tglMulai: '24 Okt 2023, 09:00 WIB',
    tglSelesai: '24 Okt 2023, 21:00 WIB',
    lokasiAmbil: 'Stasiun Malang',
    lokasiKembali: 'Garasi RYOKOU',
    metode: 'Tunai',
    status: 'Berjalan',
    total: 300000,
  ),
  _Trx(
    id: 'TRX-20231023-08',
    motor: 'Yamaha NMAX 155 • B 3910 TZX',
    kategori: 'Unit Maxi • RYOKOU Fleet',
    namaPenyewa: 'Nadia Kusuma',
    email: 'nadia.k@mail.com',
    noTelp: '+62 813-9988-7766',
    jaminan: 'KTP Asli & Tiket Hotel',
    tanggal: '21 Okt 2023 - 23 Okt 2023',
    tglMulai: '21 Okt 2023, 10:00 WIB',
    tglSelesai: '23 Okt 2023, 10:00 WIB',
    lokasiAmbil: 'Garasi RYOKOU',
    lokasiKembali: 'Garasi RYOKOU',
    metode: 'Transfer',
    status: 'Terlambat',
    total: 450000,
    denda: 75000,
    lunas: false,
  ),
  _Trx(
    id: 'TRX-20231022-04',
    motor: 'Honda PCX 160 • B 6102 UVW',
    kategori: 'Unit Maxi • RYOKOU Fleet',
    namaPenyewa: 'Dimas Wijaya',
    email: 'dimas.wijaya@mail.com',
    noTelp: '+62 811-2233-4455',
    jaminan: 'KTP Asli & SIM C',
    tanggal: '18 Okt 2023 - 20 Okt 2023',
    tglMulai: '18 Okt 2023, 08:00 WIB',
    tglSelesai: '20 Okt 2023, 08:00 WIB',
    lokasiAmbil: 'Terminal Arjosari',
    lokasiKembali: 'Stasiun Malang',
    metode: 'QRIS',
    status: 'Selesai',
    total: 360000,
  ),
  _Trx(
    id: 'TRX-20231020-11',
    motor: 'Vespa Sprint 150 • B 5529 RTY',
    kategori: 'Unit Classic • RYOKOU Fleet',
    namaPenyewa: 'Clara Tan',
    email: 'clara.tan@mail.com',
    noTelp: '+62 817-5566-7788',
    jaminan: 'KTP Asli & Tiket Pesawat',
    tanggal: '18 Okt 2023 - 20 Okt 2023',
    tglMulai: '18 Okt 2023, 11:00 WIB',
    tglSelesai: '20 Okt 2023, 11:00 WIB',
    lokasiAmbil: 'Hotel Santika Malang',
    lokasiKembali: 'Garasi RYOKOU',
    metode: 'Transfer',
    status: 'Selesai',
    total: 520000,
  ),
];

class PegawaiRiwayatPenyewaanScreen extends StatefulWidget {
  const PegawaiRiwayatPenyewaanScreen({super.key});
  @override
  State<PegawaiRiwayatPenyewaanScreen> createState() =>
      _PegawaiRiwayatPenyewaanScreenState();
}

class _PegawaiRiwayatPenyewaanScreenState
    extends State<PegawaiRiwayatPenyewaanScreen> {
  final _filters = ['Semua', 'Berjalan', 'Selesai', 'Terlambat'];
  int _filter = 0;
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final list = _data.where((t) {
      final okF = _filter == 0 || t.status == _filters[_filter];
      final q = _q.toLowerCase();
      final okQ = q.isEmpty ||
          t.id.toLowerCase().contains(q) ||
          t.motor.toLowerCase().contains(q) ||
          t.penyewa.toLowerCase().contains(q);
      return okF && okQ;
    }).toList();

    return Scaffold(
      backgroundColor: PegawaiColors.bg,
      appBar: const PegawaiTopBar(title: 'Riwayat Penyewaan', showBack: true),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          PegawaiCard(
            padding: const EdgeInsets.all(10),
            child: PegawaiField(
              hint: 'Cari ID transaksi, plat, atau penyewa...',
              icon: Icons.search,
              onChanged: (v) => setState(() => _q = v),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(
                _filters.length,
                (i) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoicePill(
                    label: _filters[i],
                    selected: _filter == i,
                    onTap: () => setState(() => _filter = i),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Menampilkan ${list.length} transaksi',
            style: const TextStyle(
              fontSize: 11,
              color: PegawaiColors.textMuted,
            ),
          ),
          const SizedBox(height: 10),
          ...list.map(_card),
        ],
      ),
    );
  }

  Widget _card(_Trx t) {
    final (bg, fg) = switch (t.status) {
      'Berjalan' => (PegawaiColors.infoBg, PegawaiColors.infoFg),
      'Terlambat' => (PegawaiColors.dangerBg, PegawaiColors.dangerFg),
      _ => (PegawaiColors.okBg, PegawaiColors.okFg),
    };
    return PegawaiCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                t.id,
                style: const TextStyle(
                  fontSize: 10,
                  color: PegawaiColors.textMuted,
                ),
              ),
              StatusPill(label: t.status, bg: bg, fg: fg),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            t.motor,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(
                Icons.person_outline,
                size: 12,
                color: PegawaiColors.textMuted,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  t.penyewa,
                  style: const TextStyle(
                    fontSize: 10,
                    color: PegawaiColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 12,
                color: PegawaiColors.textMuted,
              ),
              const SizedBox(width: 4),
              Text(
                t.tanggal,
                style: const TextStyle(
                  fontSize: 10,
                  color: PegawaiColors.textMuted,
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        formatRupiah(t.total),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 6),
                      StatusPill(
                        label: t.lunas ? 'Lunas' : 'Belum Lunas',
                        bg: t.lunas
                            ? PegawaiColors.infoBg
                            : PegawaiColors.warnBg,
                        fg: t.lunas
                            ? PegawaiColors.infoFg
                            : PegawaiColors.warnFg,
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Denda: ${formatRupiah(t.denda)}',
                    style: TextStyle(
                      fontSize: 10,
                      color: t.denda > 0
                          ? PegawaiColors.dangerFg
                          : PegawaiColors.textMuted,
                    ),
                  ),
                ],
              ),
              SizedBox(
                width: 84,
                child: PrimaryButton(
                  label: 'Detail',
                  height: 34,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => _DetailRiwayatPenyewaanScreen(trx: t),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// =====================================================================
//  Halaman Detail Riwayat Penyewaan (Pegawai)
// =====================================================================

class _DetailRiwayatPenyewaanScreen extends StatelessWidget {
  final _Trx trx;
  const _DetailRiwayatPenyewaanScreen({required this.trx});

  @override
  Widget build(BuildContext context) {
    final (bgStatus, fgStatus) = switch (trx.status) {
      'Berjalan' => (PegawaiColors.infoBg, PegawaiColors.infoFg),
      'Terlambat' => (PegawaiColors.dangerBg, PegawaiColors.dangerFg),
      _ => (PegawaiColors.okBg, PegawaiColors.okFg),
    };

    final totalBayar = trx.total + trx.denda;

    return Scaffold(
      backgroundColor: PegawaiColors.bg,
      appBar: const PegawaiTopBar(
        title: 'Detail Riwayat Penyewaan',
        showBack: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          // 1. Kartu Unit & Status
          PegawaiCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      trx.id,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: PegawaiColors.textMuted,
                      ),
                    ),
                    StatusPill(label: trx.status, bg: bgStatus, fg: fgStatus),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const MotorThumb(size: 46),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            trx.motor,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: PegawaiColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            trx.kategori,
                            style: const TextStyle(
                              fontSize: 11,
                              color: PegawaiColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 2. Informasi Penyewa
          PegawaiCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Informasi Penyewa',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: PegawaiColors.textDark,
                      ),
                    ),
                    StatusPill(
                      label: 'Jaminan Lengkap',
                      bg: PegawaiColors.infoBg,
                      fg: PegawaiColors.infoFg,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _kolomInfo('Nama Penyewa', trx.namaPenyewa),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: _kolomInfo('No. Telepon', trx.noTelp)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _kolomInfo('Email', trx.email)),
                    const SizedBox(width: 12),
                    Expanded(child: _kolomInfo('Jaminan', trx.jaminan)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 3. Jadwal & Lokasi Sewa
          PegawaiCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Jadwal & Lokasi Sewa',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: PegawaiColors.textDark,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _kolomInfo('Tanggal Mulai', trx.tglMulai)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _kolomInfo('Tanggal Selesai', trx.tglSelesai),
                    ),
                  ],
                ),
                const Divider(height: 22, color: PegawaiColors.border),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _kolomInfo('Lokasi Pengambilan', trx.lokasiAmbil),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _kolomInfo(
                        'Lokasi Pengembalian',
                        trx.lokasiKembali,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 4. Rincian Pembayaran & Denda
          PegawaiCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Rincian Pembayaran & Denda',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: PegawaiColors.textDark,
                      ),
                    ),
                    StatusPill(
                      label: trx.lunas ? 'Lunas' : 'Belum Lunas',
                      bg: trx.lunas
                          ? PegawaiColors.infoBg
                          : PegawaiColors.warnBg,
                      fg: trx.lunas
                          ? PegawaiColors.infoFg
                          : PegawaiColors.warnFg,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _barisHarga('Tarif Sewa', formatRupiah(trx.total)),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Metode Pembayaran',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: PegawaiColors.textMuted,
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(
                          Icons.payments_outlined,
                          size: 16,
                          color: PegawaiColors.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          trx.metode,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: PegawaiColors.textDark,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _barisHarga(
                  'Denda',
                  formatRupiah(trx.denda),
                  merah: trx.denda > 0,
                ),
                const Divider(height: 22, color: PegawaiColors.border),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total Dibayar',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: PegawaiColors.textDark,
                      ),
                    ),
                    Text(
                      formatRupiah(totalBayar),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: PegawaiColors.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 5. Tombol Kembali ke Riwayat
          SizedBox(
            height: 48,
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: PegawaiColors.textDark,
                side: const BorderSide(color: PegawaiColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Kembali ke Riwayat',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kolomInfo(String label, String nilai) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10.5,
            color: PegawaiColors.textMuted,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          nilai,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: PegawaiColors.textDark,
          ),
        ),
      ],
    );
  }

  Widget _barisHarga(String label, String nilai, {bool merah = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            color: PegawaiColors.textMuted,
          ),
        ),
        Text(
          nilai,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: merah ? PegawaiColors.dangerFg : PegawaiColors.textDark,
          ),
        ),
      ],
    );
  }
}