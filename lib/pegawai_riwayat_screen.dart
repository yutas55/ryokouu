import 'package:flutter/material.dart' hide Text;
import 'package:ryokou/bahasa.dart';
import 'models/motor.dart';
import 'theme/pegawai_colors.dart';
import 'widgets/pegawai_widgets.dart';

class _Trx {
  final String id, motor, penyewa, tanggal, status;
  final int total;
  final int denda;
  final bool lunas;
  const _Trx(this.id, this.motor, this.penyewa, this.tanggal, this.status, this.total,
      {this.denda = 0, this.lunas = true});
}

const _data = <_Trx>[
  _Trx('TRX-20231024-01', 'Honda Vario 160 • B 4821 KLP', 'Rina Pratama • rina.pratama@mail.com',
      '24 Okt 2023 - 24 Okt 2023', 'Berjalan', 300000),
  _Trx('TRX-20231023-08', 'Yamaha NMAX 155 • B 3910 TZX', 'Nadia Kusuma • nadia.k@mail.com',
      '21 Okt 2023 - 23 Okt 2023', 'Terlambat', 450000, denda: 75000, lunas: false),
  _Trx('TRX-20231022-04', 'Honda PCX 160 • B 6102 UVW', 'Dimas Wijaya • dimas.wijaya@mail.com',
      '18 Okt 2023 - 20 Okt 2023', 'Selesai', 360000),
  _Trx('TRX-20231020-11', 'Vespa Sprint 150 • B 5529 RTY', 'Clara Tan • clara.tan@mail.com',
      '18 Okt 2023 - 20 Okt 2023', 'Selesai', 520000),
];

class PegawaiRiwayatPenyewaanScreen extends StatefulWidget {
  const PegawaiRiwayatPenyewaanScreen({super.key});
  @override
  State<PegawaiRiwayatPenyewaanScreen> createState() => _PegawaiRiwayatPenyewaanScreenState();
}

class _PegawaiRiwayatPenyewaanScreenState extends State<PegawaiRiwayatPenyewaanScreen> {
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
          Text('Menampilkan ${list.length} transaksi',
              style: const TextStyle(fontSize: 11, color: PegawaiColors.textMuted)),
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
              Text(t.id, style: const TextStyle(fontSize: 10, color: PegawaiColors.textMuted)),
              StatusPill(label: t.status, bg: bg, fg: fg),
            ],
          ),
          const SizedBox(height: 8),
          Text(t.motor, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Row(children: [
            const Icon(Icons.person_outline, size: 12, color: PegawaiColors.textMuted),
            const SizedBox(width: 4),
            Expanded(
                child: Text(t.penyewa,
                    style: const TextStyle(fontSize: 10, color: PegawaiColors.textMuted))),
          ]),
          const SizedBox(height: 2),
          Row(children: [
            const Icon(Icons.calendar_today_outlined, size: 12, color: PegawaiColors.textMuted),
            const SizedBox(width: 4),
            Text(t.tanggal, style: const TextStyle(fontSize: 10, color: PegawaiColors.textMuted)),
          ]),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Text(formatRupiah(t.total),
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                    const SizedBox(width: 6),
                    StatusPill(
                      label: t.lunas ? 'Lunas' : 'Belum Lunas',
                      bg: t.lunas ? PegawaiColors.infoBg : PegawaiColors.warnBg,
                      fg: t.lunas ? PegawaiColors.infoFg : PegawaiColors.warnFg,
                    ),
                  ]),
                  const SizedBox(height: 2),
                  Text('Denda: ${formatRupiah(t.denda)}',
                      style: TextStyle(
                          fontSize: 10,
                          color: t.denda > 0 ? PegawaiColors.dangerFg : PegawaiColors.textMuted)),
                ],
              ),
              SizedBox(
                width: 84,
                child: PrimaryButton(label: 'Detail', height: 34, onPressed: () {}),
              ),
            ],
          ),
        ],
      ),
    );
  }
}