import 'package:flutter/material.dart' hide Text;
import 'package:ryokou/bahasa.dart';
import 'theme/pegawai_colors.dart';
import 'widgets/pegawai_widgets.dart';

class PegawaiPengembalianScreen extends StatefulWidget {
  const PegawaiPengembalianScreen({super.key});
  @override
  State<PegawaiPengembalianScreen> createState() => _PegawaiPengembalianScreenState();
}

class _PegawaiPengembalianScreenState extends State<PegawaiPengembalianScreen> {
  int _tab = 0;
  int _pengembali = 0; // 0 Sama, 1 Berbeda
  int _konfirmasi = 0; // 0 Tidak Perlu, 1 Belum, 2 Sudah
  int _kondisi = 0; // 0 Baik, 1 Rusak
  final Set<String> _tindakan = {};
  final Map<String, bool> _fisik = {
    'Bodi & Cat': true,
    'Lampu & Sein': true,
    'Ban & Rem': true,
    'Helm & STNK': true,
    'BBM Penuh': false,
  };

  int get _fisikOk => _fisik.values.where((v) => v).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PegawaiColors.bg,
      appBar: const PegawaiTopBar(title: 'Pengembalian Unit'),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          SegmentTabs(
            items: const [
              SegmentItem('Form Kembali', icon: Icons.assignment_return_outlined),
              SegmentItem('Antrean Kembali', icon: Icons.two_wheeler, badge: 3),
            ],
            index: _tab,
            onChanged: (i) => setState(() => _tab = i),
          ),
          const SizedBox(height: 12),
          if (_tab == 0) _form() else _antrean(),
        ],
      ),
    );
  }

  Widget _antrean() => PegawaiCard(
        child: Column(
          children: List.generate(
            3,
            (i) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const MotorThumb(size: 44),
              title: Text(['Honda Vario 160 ABS', 'Yamaha NMAX 155', 'Honda PCX 160'][i],
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              subtitle: Text('RTN-2023102${4 + i}-00${5 + i}', style: const TextStyle(fontSize: 11)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => setState(() => _tab = 0),
            ),
          ),
        ),
      );

  Widget _form() => PegawaiCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const MotorThumb(size: 56),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          StatusPill(label: 'RTN-20231024-005', bg: PegawaiColors.infoBg, fg: PegawaiColors.infoFg),
                          StatusPill(label: 'B 6829 KRY', bg: PegawaiColors.infoBg, fg: PegawaiColors.infoFg),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const Text('Honda Vario 160 ABS',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
                      const Text('Penyewa: Andi Pratama',
                          style: TextStyle(fontSize: 11, color: PegawaiColors.textMuted)),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      FieldLabel('ID Pengembalian'),
                      PegawaiField(initialValue: 'RTN-20231024-005', readOnly: true),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      FieldLabel('Tanggal Kembali'),
                      PegawaiField(initialValue: '10/24/2023', readOnly: true),
                    ],
                  ),
                ),
              ],
            ),
            const FieldLabel('Jenis Pengembalian'),
            ToggleGroup(
              options: const ['Sama', 'Berbeda'],
              icons: const [Icons.person_outline, Icons.people_outline],
              selected: _pengembali,
              onChanged: (i) => setState(() => _pengembali = i),
            ),
            const FieldLabel('Nama Pengembali'),
            const PegawaiField(hint: 'Masukkan nama pengembali', icon: Icons.person_outline),
            const FieldLabel('Konfirmasi Admin'),
            ToggleGroup(
              options: const ['Tidak Perlu', 'Belum', 'Sudah'],
              selected: _konfirmasi,
              onChanged: (i) => setState(() => _konfirmasi = i),
            ),
            const FieldLabel('Kondisi Unit'),
            ToggleGroup(
              options: const ['Baik', 'Rusak'],
              icons: const [Icons.check_circle_outline, Icons.build_outlined],
              selected: _kondisi,
              selectedColor: PegawaiColors.infoBg,
              selectedTextColor: PegawaiColors.infoFg,
              onChanged: (i) => setState(() => _kondisi = i),
            ),
            const FieldLabel('Keterangan Singkat'),
            const PegawaiField(hint: 'Catatan kondisi atau kelengkapan...', maxLines: 2),
            const FieldLabel('Tindak Lanjut (jika ada kendala)'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: {
                'Denda': Icons.gavel,
                'Ganti Rugi': Icons.sync_alt,
                'Pelaporan': Icons.assignment_outlined,
              }.entries.map((e) {
                return ChoicePill(
                  label: e.key,
                  icon: e.value,
                  selected: _tindakan.contains(e.key),
                  onTap: () => setState(() {
                    _tindakan.contains(e.key) ? _tindakan.remove(e.key) : _tindakan.add(e.key);
                  }),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Ringkasan Cek Fisik',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                StatusPill(
                    label: '$_fisikOk/${_fisik.length} OK',
                    bg: PegawaiColors.infoBg,
                    fg: PegawaiColors.infoFg),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _fisik.entries
                  .map((e) => ChoicePill(
                        label: e.key,
                        icon: e.value ? Icons.check_circle : null,
                        selected: e.value,
                        darkWhenSelected: false,
                        onTap: () => setState(() => _fisik[e.key] = !e.value),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 16),
            PrimaryButton(
                label: 'Selesaikan Pengembalian', icon: Icons.check_circle_outline, height: 48),
          ],
        ),
      );
}