import 'package:flutter/material.dart' hide Text;
import 'package:ryokou/bahasa.dart';

import 'models/motor.dart';
import 'theme/pegawai_colors.dart';
import 'widgets/pegawai_widgets.dart';

/// Beranda pegawai: ringkasan armada + daftar unit untuk dicek.
/// Hanya bisa dibuka lewat route [PegawaiRoutes.beranda] (dijaga di main.dart).
class PegawaiBerandaScreen extends StatefulWidget {
  const PegawaiBerandaScreen({super.key});
  @override
  State<PegawaiBerandaScreen> createState() => _PegawaiBerandaScreenState();
}

class _PegawaiBerandaScreenState extends State<PegawaiBerandaScreen> {
  final _filters = ['Semua', 'Tersedia', 'Disewa', 'Perbaikan'];
  int _filter = 0;
  String _query = '';

  StatusMotor? get _statusFilter => switch (_filter) {
        1 => StatusMotor.tersedia,
        2 => StatusMotor.disewa,
        3 => StatusMotor.perbaikan,
        _ => null,
      };

  int _hitung(StatusMotor s) => dataMotor.where((m) => m.status == s).length;

  @override
  Widget build(BuildContext context) {
    final units = dataMotor.where((u) {
      final okStatus = _statusFilter == null || u.status == _statusFilter;
      final q = _query.toLowerCase();
      final okQuery =
          q.isEmpty || u.platNo.toLowerCase().contains(q) || u.nama.toLowerCase().contains(q);
      return okStatus && okQuery;
    }).toList();

    return Scaffold(
      backgroundColor: PegawaiColors.bg,
      appBar: const PegawaiTopBar(title: 'Beranda'),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          _summary(),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
                child: _stat('Tersedia', '${_hitung(StatusMotor.tersedia)}',
                    Icons.check_circle_outline, PegawaiColors.infoBg, PegawaiColors.infoFg)),
            const SizedBox(width: 10),
            Expanded(
                child: _stat('Disewa', '${_hitung(StatusMotor.disewa)}', Icons.two_wheeler,
                    PegawaiColors.infoBg, PegawaiColors.infoFg)),
            const SizedBox(width: 10),
            Expanded(
                child: _stat('Perbaikan', '${_hitung(StatusMotor.perbaikan)}',
                    Icons.build_outlined, PegawaiColors.warnBg, PegawaiColors.warnFg)),
          ]),
          const SizedBox(height: 12),
          PegawaiCard(
            padding: const EdgeInsets.all(10),
            child: PegawaiField(
              hint: tr('Cari plat nomor atau merek motor...'),
              icon: Icons.search,
              onChanged: (v) => setState(() => _query = v),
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
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Daftar Pengecekan Unit',
                  style: TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w800, color: PegawaiColors.textDark)),
              Text('${units.length} Unit',
                  style: const TextStyle(fontSize: 11, color: PegawaiColors.textMuted)),
            ],
          ),
          const SizedBox(height: 10),
          ...units.map(_unitCard),
        ],
      ),
    );
  }

  Widget _summary() {
    final total = dataMotor.length;
    final siap = total - _hitung(StatusMotor.perbaikan);
    final persen = total == 0 ? 0.0 : siap / total;
    return PegawaiCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Ringkasan Armada Hari Ini',
                    style: TextStyle(fontSize: 11, color: PegawaiColors.textMuted)),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('$total',
                        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
                    const SizedBox(width: 6),
                    const Padding(
                      padding: EdgeInsets.only(bottom: 5),
                      child: Text('Total Unit Motor',
                          style: TextStyle(fontSize: 11, color: PegawaiColors.textMuted)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(
            width: 44,
            height: 44,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: persen,
                    strokeWidth: 4,
                    backgroundColor: PegawaiColors.field,
                    color: PegawaiColors.primary,
                  ),
                ),
                Text('${(persen * 100).round()}%',
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _stat(String label, String value, IconData icon, Color bg, Color fg) => PegawaiCard(
        padding: const EdgeInsets.all(12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 10, color: PegawaiColors.textMuted)),
                const SizedBox(height: 6),
                Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              ],
            ),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, size: 16, color: fg),
            ),
          ],
        ),
      );

  Widget _unitCard(Motor u) {
    final (label, bg, fg) = switch (u.status) {
      StatusMotor.tersedia => ('Tersedia', PegawaiColors.infoBg, PegawaiColors.infoFg),
      StatusMotor.disewa => ('Disewa', PegawaiColors.okBg, PegawaiColors.okFg),
      StatusMotor.perbaikan => ('Perbaikan', PegawaiColors.warnBg, PegawaiColors.warnFg),
    };
    return PegawaiCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MotorThumb(size: 60, image: u.image),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                              color: PegawaiColors.field, borderRadius: BorderRadius.circular(6)),
                          child: Text(u.platNo,
                              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
                        ),
                        StatusPill(label: label, bg: bg, fg: fg),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(u.nama, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 2),
                    Text.rich(TextSpan(children: [
                      TextSpan(
                          text: formatRupiah(u.hargaSewaPerHari),
                          style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: PegawaiColors.infoFg)),
                      const TextSpan(
                          text: '/hari',
                          style: TextStyle(fontSize: 10, color: PegawaiColors.textMuted)),
                    ])),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          PrimaryButton(label: 'Cek Unit', icon: Icons.fact_check_outlined, onPressed: () {}),
        ],
      ),
    );
  }
}