import 'package:flutter/material.dart' hide Text;
import 'package:ryokou/bahasa.dart';
import 'models/motor.dart';
import 'theme/pegawai_colors.dart';
import 'widgets/pegawai_widgets.dart';

class PegawaiPembayaranScreen extends StatefulWidget {
  const PegawaiPembayaranScreen({super.key});
  @override
  State<PegawaiPembayaranScreen> createState() =>
      _PegawaiPembayaranScreenState();
}

class _PegawaiPembayaranScreenState extends State<PegawaiPembayaranScreen> {
  static const _idPembayaran = 'PBY-20231024-012';
  static const _emailPenyewa = 'arya.pratama@gmail.com';
  static const _waktuPembayaran = '24 Okt 2023, 14:30 WIB';

  int _tab = 0;
  int _tagihan = 150000;
  int _diterima = 200000;

  void _simpanPembayaran() {
    if (_diterima < _tagihan) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Uang diterima kurang dari nominal tagihan'),
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _KonfirmasiPembayaranScreen(
          idPembayaran: _idPembayaran,
          tipePembayaran: 'Tunai',
          emailPenyewa: _emailPenyewa,
          waktuPembayaran: _waktuPembayaran,
          nominalTagihan: _tagihan,
          uangDiterima: _diterima,
          kembalian: _diterima - _tagihan,
        ),
      ),
    );
  }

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
          title: Text(
            'PBY-2023102$i-01$i',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
          subtitle: const Text(
            'Tunai • 24 Okt 2023',
            style: TextStyle(fontSize: 11),
          ),
          trailing: const StatusPill(
            label: 'Lunas',
            bg: PegawaiColors.okBg,
            fg: PegawaiColors.okFg,
          ),
        ),
      ),
    ),
  );

  Widget _form() => PegawaiCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'ID_PEMBAYARAN',
              style: TextStyle(fontSize: 10, color: PegawaiColors.textMuted),
            ),
            StatusPill(
              label: 'Tunai',
              bg: PegawaiColors.infoBg,
              fg: PegawaiColors.infoFg,
            ),
          ],
        ),
        const SizedBox(height: 6),
        const PegawaiField(initialValue: _idPembayaran, readOnly: true),
        const FieldLabel('Tipe Pembayaran'),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: PegawaiColors.field,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Row(
            children: [
              Icon(Icons.payments_outlined, size: 16),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Tunai',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
              StatusPill(
                label: 'Khusus Tunai',
                bg: PegawaiColors.infoBg,
                fg: PegawaiColors.infoFg,
              ),
            ],
          ),
        ),
        const FieldLabel('Email Penyewa'),
        const PegawaiField(
          initialValue: _emailPenyewa,
          icon: Icons.mail_outline,
          readOnly: true,
        ),
        const FieldLabel('Waktu_pembayaran'),
        const PegawaiField(
          initialValue: '10/24/2023, 02:30 PM',
          icon: Icons.access_time,
          readOnly: true,
        ),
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
            for (final (label, val) in [
              ('Uang Pas', null),
              ('Rp 50.000', 50000),
              ('Rp 100.000', 100000),
            ])
              ChoicePill(
                label: label,
                onTap: () => setState(() => _diterima = val ?? _tagihan),
              ),
          ],
        ),
        const SizedBox(height: 14),
        _kembalian(),
        const SizedBox(height: 14),
        PrimaryButton(
          label: 'Simpan Pembayaran',
          icon: Icons.check_circle_outline,
          height: 48,
          onPressed: _simpanPembayaran,
        ),
      ],
    ),
  );

  Widget _kembalian() {
    final k = _diterima - _tagihan;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: PegawaiColors.infoBg.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Kembalian',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          Text(
            formatRupiah(k < 0 ? 0 : k),
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
//  Halaman Konfirmasi Pembayaran (Simpan Pembayaran Pegawai)
// =====================================================================

class _KonfirmasiPembayaranScreen extends StatelessWidget {
  final String idPembayaran;
  final String tipePembayaran;
  final String emailPenyewa;
  final String waktuPembayaran;
  final int nominalTagihan;
  final int uangDiterima;
  final int kembalian;

  const _KonfirmasiPembayaranScreen({
    required this.idPembayaran,
    required this.tipePembayaran,
    required this.emailPenyewa,
    required this.waktuPembayaran,
    required this.nominalTagihan,
    required this.uangDiterima,
    required this.kembalian,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PegawaiColors.bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: const Border(bottom: BorderSide(color: PegawaiColors.border)),
        leading: IconButton(
          tooltip: tr('Kembali'),
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: PegawaiColors.textDark,
          ),
        ),
        title: const Text(
          'Konfirmasi\nPembayaran',
          style: TextStyle(
            fontSize: 16,
            height: 1.2,
            fontWeight: FontWeight.w800,
            color: PegawaiColors.textDark,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: PegawaiColors.infoBg,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Text(
                  'RYOKOU\nSTAFF',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 9.5,
                    height: 1.15,
                    fontWeight: FontWeight.w700,
                    color: PegawaiColors.infoFg,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          PegawaiCard(
            padding: const EdgeInsets.fromLTRB(18, 26, 18, 20),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 28,
                  backgroundColor: PegawaiColors.infoBg,
                  child: Icon(
                    Icons.check_circle_rounded,
                    size: 32,
                    color: PegawaiColors.primary,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Pembayaran Berhasil Disimpan',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: PegawaiColors.textDark,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Transaksi tunai telah tercatat ke dalam sistem.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: PegawaiColors.textMuted,
                  ),
                ),
                const SizedBox(height: 12),
                const StatusPill(
                  label: '• LUNAS',
                  bg: PegawaiColors.infoBg,
                  fg: PegawaiColors.primary,
                ),
                const Divider(height: 28, color: PegawaiColors.border),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'RINCIAN PEMBAYARAN',
                    style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 0.5,
                      fontWeight: FontWeight.w700,
                      color: PegawaiColors.textMuted,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                _barisRincian('ID Pembayaran', idPembayaran),
                const Divider(height: 1, color: PegawaiColors.border),
                _barisRincian('Tipe Pembayaran', tipePembayaran),
                const Divider(height: 1, color: PegawaiColors.border),
                _barisRincian('Email Penyewa', emailPenyewa),
                const Divider(height: 1, color: PegawaiColors.border),
                _barisRincian('Waktu Pembayaran', waktuPembayaran),
                const Divider(height: 1, color: PegawaiColors.border),
                _barisRincian('Nominal Tagihan', formatRupiah(nominalTagihan)),
                const Divider(height: 1, color: PegawaiColors.border),
                _barisRincian('Uang Diterima', formatRupiah(uangDiterima)),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: PegawaiColors.infoBg.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Kembalian',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: PegawaiColors.textDark,
                        ),
                      ),
                      Text(
                        formatRupiah(kembalian),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: PegawaiColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 48,
            child: OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: PegawaiColors.primary,
                side: const BorderSide(color: PegawaiColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Kembali ke Pembayaran',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _barisRincian(String label, String nilai) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              color: PegawaiColors.textMuted,
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              nilai,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: PegawaiColors.textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}