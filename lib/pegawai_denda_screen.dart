import 'package:flutter/material.dart' hide Text;
import 'package:ryokou/bahasa.dart';
import 'models/motor.dart';
import 'theme/pegawai_colors.dart';
import 'widgets/pegawai_widgets.dart';

class PegawaiDendaScreen extends StatefulWidget {
  const PegawaiDendaScreen({super.key});
  @override
  State<PegawaiDendaScreen> createState() => _PegawaiDendaScreenState();
}

class _PegawaiDendaScreenState extends State<PegawaiDendaScreen> {
  int _tab = 0;
  final Set<String> _jenis = {'Terlambat'};
  int _nominal = 150000;

  static const _opsi = {
    'Terlambat': Icons.schedule,
    'Keluar Wilayah': Icons.shield_outlined,
    'Kerusakan': Icons.build_outlined,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PegawaiColors.bg,
      appBar: const PegawaiTopBar(title: 'Informasi Denda', showBack: true),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          SegmentTabs(
            items: const [
              SegmentItem('Catat Denda', icon: Icons.edit_note),
              SegmentItem('Daftar Denda', icon: Icons.list_alt, badge: 3),
            ],
            index: _tab,
            onChanged: (i) => setState(() => _tab = i),
          ),
          const SizedBox(height: 12),
          if (_tab == 0) _form() else _daftar(),
        ],
      ),
    );
  }

  Widget _daftar() => PegawaiCard(
        child: Column(
          children: [
            for (final (id, jenis, nom) in [
              ('DND-20231024-008', 'Terlambat', 150000),
              ('DND-20231023-005', 'Kerusakan', 300000),
              ('DND-20231021-002', 'Keluar Wilayah', 200000),
            ])
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(id, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                subtitle: Text(jenis, style: const TextStyle(fontSize: 11)),
                trailing: Text(formatRupiah(nom),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
              ),
          ],
        ),
      );

  Widget _form() => PegawaiCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('ID DENDA', style: TextStyle(fontSize: 10, color: PegawaiColors.textMuted)),
            const SizedBox(height: 6),
            Row(
              children: [
                const Expanded(child: PegawaiField(initialValue: 'DND-20231024-008', readOnly: true)),
                const SizedBox(width: 8),
                IconButton(onPressed: () {}, icon: const Icon(Icons.copy, size: 18)),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text('Jenis Denda', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                Text('Pilih satu atau lebih',
                    style: TextStyle(fontSize: 10, color: PegawaiColors.textMuted)),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _opsi.entries
                  .map((e) => ChoicePill(
                        label: e.key,
                        icon: e.value,
                        selected: _jenis.contains(e.key),
                        onTap: () => setState(() {
                          _jenis.contains(e.key) ? _jenis.remove(e.key) : _jenis.add(e.key);
                        }),
                      ))
                  .toList(),
            ),
            const Divider(height: 28),
            const FieldLabel('Nominal (Rp)'),
            PegawaiField(
              initialValue: '$_nominal',
              prefixText: 'Rp  ',
              keyboardType: TextInputType.number,
              onChanged: (v) => setState(() => _nominal = int.tryParse(v) ?? 0),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                  color: PegawaiColors.infoBg.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(10)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(children: [
                    Icon(Icons.account_balance_wallet_outlined, size: 16),
                    SizedBox(width: 8),
                    Text('Total Denda', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  ]),
                  Text(formatRupiah(_nominal),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                ],
              ),
            ),
            const FieldLabel('Keterangan Singkat'),
            const PegawaiField(
              hint: 'Contoh Keluar Wilayah: Unit terdeteksi GPS melewati batas wilayah Malang–Batu menuju Surabaya. | Contoh Kerusakan: Cover',
              maxLines: 4,
            ),
            const SizedBox(height: 16),
            PrimaryButton(label: 'Simpan Denda', icon: Icons.save_outlined, height: 48),
          ],
        ),
      );
}