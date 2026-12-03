import 'package:flutter/material.dart' hide Text;
import 'package:ryokou/bahasa.dart';
import 'theme/pegawai_colors.dart';
import 'widgets/pegawai_widgets.dart';

class PegawaiPembayaranScreen extends StatefulWidget {
  const PegawaiPembayaranScreen({super.key});
  @override
  State<PegawaiPembayaranScreen> createState() => _PegawaiPembayaranScreenState();
}

class _PegawaiPembayaranScreenState extends State<PegawaiPembayaranScreen> {
  int _tab = 0;
  int _tagihan = 150000;
  int _diterima = 200000;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PegawaiColors.bg,
      appBar: const PegawaiTopBar(title: 'Pembayaran'),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          SegmentTabs(
            items: const [
              SegmentItem('Input Tunai', icon: Icons.payments_outlined),
              SegmentItem('Riwayat Bayar', icon: Icons.receipt_long_outlined),
            ],
            index: _tab,
            onChanged: (i) => setState(() => _tab = i),
          ),
          const SizedBox(height: 12),
          if (_tab == 0) _form() else _riwayat(),
        ],
      ),
    );
  }

  Widget _riwayat() => PegawaiCard(
        child: Column(
          children: List.generate(
            3,
            (i) => ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('PBY-2023102$i-01$i',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
              subtitle: const Text('Tunai • 24 Okt 2023', style: TextStyle(fontSize: 11)),
              trailing: const StatusPill(
                  label: 'Lunas', bg: PegawaiColors.okBg, fg: PegawaiColors.okFg),
            ),
          ),
        ),
      );

  Widget _form() => PegawaiCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text('ID_PEMBAYARAN',
                    style: TextStyle(fontSize: 10, color: PegawaiColors.textMuted)),
                StatusPill(
                    label: 'Tunai', bg: PegawaiColors.infoBg, fg: PegawaiColors.infoFg),
              ],
            ),
            const SizedBox(height: 6),
            const PegawaiField(initialValue: 'PBY-20231024-012', readOnly: true),
            const FieldLabel('Tipe Pembayaran'),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                  color: PegawaiColors.field, borderRadius: BorderRadius.circular(10)),
              child: Row(
                children: const [
                  Icon(Icons.payments_outlined, size: 16),
                  SizedBox(width: 8),
                  Expanded(
                      child: Text('Tunai',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
                  StatusPill(
                      label: 'Kasus Tunai', bg: PegawaiColors.infoBg, fg: PegawaiColors.infoFg),
                ],
              ),
            ),
            const FieldLabel('Email Penyewa'),
            const PegawaiField(
                initialValue: 'arya.pratama@gmail.com', icon: Icons.mail_outline, readOnly: true),
            const FieldLabel('Waktu_pembayaran'),
            const PegawaiField(
                initialValue: '10/24/2023, 02:30 PM', icon: Icons.access_time, readOnly: true),
            const Divider(height: 28),
            const FieldLabel('Harga / Nominal Tagihan'),
            PegawaiField(
              initialValue: '$_tagihan',
              prefixText: 'Rp  ',
              keyboardType: TextInputType.number,
              onChanged: (v) => setState(() => _tagihan = int.tryParse(v) ?? 0),
            ),
            const FieldLabel('Uang Diterima'),
            PegawaiField(
              key: ValueKey(_diterima),
              initialValue: '$_diterima',
              prefixText: 'Rp  ',
              keyboardType: TextInputType.number,
              onChanged: (v) => setState(() => _diterima = int.tryParse(v) ?? 0),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final (label, val) in [('Uang Pas', null), ('Rp 50.000', 50000), ('Rp 100.000', 100000)])
                  ChoicePill(
                    label: label,
                    onTap: () => setState(() => _diterima = val ?? _tagihan),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            _kembalian(),
            const SizedBox(height: 14),
            PrimaryButton(label: 'Simpan Pembayaran', icon: Icons.check_circle_outline, height: 48),
          ],
        ),
      );

  Widget _kembalian() {
    final k = _diterima - _tagihan;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: PegawaiColors.infoBg.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(10)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('Kembalian', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          Text('Rp ${k < 0 ? 0 : k}',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}