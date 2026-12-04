import 'package:flutter/material.dart' hide Text;
import 'package:ryokou/bahasa.dart';

import 'models/motor.dart';
import 'theme/pegawai_colors.dart';
import 'widgets/pegawai_widgets.dart';

class PegawaiCekUnitScreen extends StatefulWidget {
  final Motor motor;
  const PegawaiCekUnitScreen({super.key, required this.motor});

  @override
  State<PegawaiCekUnitScreen> createState() => _PegawaiCekUnitScreenState();
}

class _PegawaiCekUnitScreenState extends State<PegawaiCekUnitScreen> {
  final Map<String, bool> _checklist = {
    'Bodi & Cat': true,
    'Lampu & Sein': true,
    'Ban & Rem': true,
    'Kelistrikan & Mesin': true,
    'Helm & STNK': true,
    'BBM Penuh': false,
  };

  final Set<String> _fotoTerisi = {};
  final _catatanC = TextEditingController();

  static const _sisiFoto = [
    'Tampak Depan',
    'Tampak Belakang',
    'Tampak Kiri',
    'Tampak Kanan',
  ];

  @override
  void dispose() {
    _catatanC.dispose();
    super.dispose();
  }

  int get _jumlahOk => _checklist.values.where((v) => v).length;

  void _simpan() {
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Hasil cek unit ${widget.motor.nama} disimpan ($_jumlahOk/${_checklist.length} OK)',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final u = widget.motor;
    final (labelStatus, bgStatus, fgStatus) = switch (u.status) {
      StatusMotor.tersedia => (
        '• Tersedia',
        PegawaiColors.infoBg,
        PegawaiColors.infoFg,
      ),
      StatusMotor.disewa => (
        '• Disewa',
        PegawaiColors.okBg,
        PegawaiColors.okFg,
      ),
      StatusMotor.perbaikan => (
        '• Perbaikan',
        PegawaiColors.warnBg,
        PegawaiColors.warnFg,
      ),
    };

    return Scaffold(
      backgroundColor: PegawaiColors.bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        shape: const Border(bottom: BorderSide(color: PegawaiColors.border)),
        leading: IconButton(
          tooltip: tr('Kembali'),
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: PegawaiColors.textDark,
          ),
        ),
        title: const Column(
          children: [
            Text(
              'Detail Cek Unit',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: PegawaiColors.textDark,
              ),
            ),
            Text(
              'RYOKOU STAFF',
              style: TextStyle(
                fontSize: 10,
                letterSpacing: 0.6,
                fontWeight: FontWeight.w600,
                color: PegawaiColors.textMuted,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: PegawaiColors.border)),
        ),
        child: SafeArea(
          top: false,
          child: PrimaryButton(
            label: 'Simpan Hasil Cek Unit',
            icon: Icons.check_circle_outline,
            onPressed: _simpan,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          // 1. Ringkasan Unit
          PegawaiCard(
            child: Row(
              children: [
                MotorThumb(size: 64, image: u.image),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: PegawaiColors.field,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              u.platNo,
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          StatusPill(
                            label: labelStatus,
                            bg: bgStatus,
                            fg: fgStatus,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        u.nama,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: PegawaiColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: formatRupiah(u.hargaSewaPerHari),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: PegawaiColors.primary,
                              ),
                            ),
                            const TextSpan(
                              text: '/hari',
                              style: TextStyle(
                                fontSize: 11,
                                color: PegawaiColors.textMuted,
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
          const SizedBox(height: 12),

          // 2. Checklist Kondisi Fisik
          PegawaiCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Checklist Kondisi Fisik',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: PegawaiColors.textDark,
                      ),
                    ),
                    StatusPill(
                      label: '$_jumlahOk/${_checklist.length} OK',
                      bg: PegawaiColors.infoBg,
                      fg: PegawaiColors.infoFg,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                for (var i = 0; i < _checklist.length; i++) ...[
                  if (i > 0)
                    const Divider(height: 1, color: PegawaiColors.border),
                  _barisChecklist(
                    _checklist.keys.elementAt(i),
                    _checklist.values.elementAt(i),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 3. Foto Kondisi Motor (4 Sisi)
          PegawaiCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Foto Kondisi Motor',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: PegawaiColors.textDark,
                      ),
                    ),
                    Text(
                      '4 Sisi',
                      style: TextStyle(
                        fontSize: 11,
                        color: PegawaiColors.textMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.45,
                  children: [for (final sisi in _sisiFoto) _kartuFoto(sisi)],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 4. Keterangan Kondisi
          PegawaiCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Keterangan Kondisi',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: PegawaiColors.textDark,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _catatanC,
                  maxLines: 3,
                  style: const TextStyle(fontSize: 12.5),
                  decoration: InputDecoration(
                    hintText: tr(
                      'Catat detail kondisi fisik, goresan, atau kelengkapan unit...',
                    ),
                    hintStyle: const TextStyle(
                      fontSize: 12.5,
                      color: PegawaiColors.textMuted,
                    ),
                    filled: true,
                    fillColor: PegawaiColors.field,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.all(12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _barisChecklist(String label, bool ok) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: PegawaiColors.textDark,
              ),
            ),
          ),
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => setState(() => _checklist[label] = !ok),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: ok ? PegawaiColors.infoBg : PegawaiColors.warnBg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    ok
                        ? Icons.check_circle_outline_rounded
                        : Icons.error_outline_rounded,
                    size: 14,
                    color: ok ? PegawaiColors.infoFg : PegawaiColors.warnFg,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    ok ? 'OK' : 'Belum/Periksa',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: ok ? PegawaiColors.infoFg : PegawaiColors.warnFg,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kartuFoto(String sisi) {
    final ada = _fotoTerisi.contains(sisi);
    return Material(
      color: ada ? PegawaiColors.okBg : PegawaiColors.field,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => setState(() {
          if (!ada) {
            _fotoTerisi.add(sisi);
          } else {
            _fotoTerisi.remove(sisi);
          }
        }),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: ada ? PegawaiColors.okFg : PegawaiColors.border,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                ada ? Icons.check_circle_rounded : Icons.camera_alt_outlined,
                size: 24,
                color: ada ? PegawaiColors.okFg : PegawaiColors.textMuted,
              ),
              const SizedBox(height: 6),
              Text(
                sisi,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: ada ? PegawaiColors.okFg : PegawaiColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
} 