import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart' hide Text;
import 'package:ryokou/bahasa.dart';

import 'bantuan_screen.dart';
import 'data/auth_service.dart';
import 'theme/app_colors.dart';
import 'widgets/auth_widgets.dart';
import 'widgets/navbar.dart';

/// Lupa Password, 3 langkah:
///  1) email terdaftar  2) verifikasi OTP 6 digit  3) buat kata sandi baru.
///
/// Belum ada server email, jadi kode OTP dibuat di perangkat dan ditampilkan
/// di kotak "Mode uji coba" supaya alurnya bisa dites.
class LupaSandiScreen extends StatefulWidget {
  final String? kembaliKe;
  const LupaSandiScreen({super.key, this.kembaliKe});

  @override
  State<LupaSandiScreen> createState() => _LupaSandiScreenState();
}

class _LupaSandiScreenState extends State<LupaSandiScreen> {
  static const _detikKirimUlang = 60;

  final _form1 = GlobalKey<FormState>();
  final _form3 = GlobalKey<FormState>();
  final _emailC = TextEditingController();
  final _otpC = TextEditingController();
  final _otpF = FocusNode();
  final _sandiC = TextEditingController();
  final _ulangC = TextEditingController();

  int _langkah = 0; // 0..2
  String _email = '';
  String _kodeOtp = '';
  String? _emailGalat;
  String? _otpGalat;
  String? _galatSimpan;
  bool _loading = false;

  Timer? _timer;
  int _sisaDetik = 0;

  @override
  void dispose() {
    _timer?.cancel();
    _emailC.dispose();
    _otpC.dispose();
    _otpF.dispose();
    _sandiC.dispose();
    _ulangC.dispose();
    super.dispose();
  }

  // ---------- Navigasi ----------

  void _kembali() {
    FocusScope.of(context).unfocus();
    if (_langkah > 0) {
      setState(() {
        _langkah--;
        _otpGalat = null;
        _galatSimpan = null;
        if (_langkah == 1) _otpC.clear();
      });
      if (_langkah == 0) _timer?.cancel();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  // ---------- Langkah 1: kirim OTP ----------

  void _kirimOtp() {
    setState(() => _emailGalat = null);
    if (!_form1.currentState!.validate()) return;

    final email = _emailC.text.trim();
    if (!AuthService.emailTerdaftar(email)) {
      setState(() {
        _emailGalat = 'Email ini belum terdaftar. Periksa lagi atau daftar akun baru.';
      });
      _form1.currentState!.validate();
      return;
    }
    FocusScope.of(context).unfocus();
    _email = email;
    _buatOtp();
    _otpC.clear();
    setState(() {
      _langkah = 1;
      _otpGalat = null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _otpF.requestFocus();
    });
  }

  void _buatOtp() {
    _kodeOtp = (Random().nextInt(900000) + 100000).toString();
    _mulaiTimer();
  }

  void _mulaiTimer() {
    _timer?.cancel();
    _sisaDetik = _detikKirimUlang;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() {
        _sisaDetik--;
        if (_sisaDetik <= 0) {
          _sisaDetik = 0;
          t.cancel();
        }
      });
    });
  }

  // ---------- Langkah 2: verifikasi ----------

  void _kirimUlang() {
    _buatOtp();
    _otpC.clear();
    setState(() => _otpGalat = null);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Kode OTP baru telah dikirim')),
    );
  }

  void _verifikasi() {
    final kode = _otpC.text;
    if (kode.length < 6) {
      setState(() => _otpGalat = 'Masukkan 6 digit kode OTP');
      return;
    }
    if (kode != _kodeOtp) {
      setState(() => _otpGalat = 'Kode OTP salah. Coba lagi atau kirim ulang kode.');
      return;
    }
    FocusScope.of(context).unfocus();
    _timer?.cancel();
    setState(() {
      _otpGalat = null;
      _langkah = 2;
    });
  }

  // ---------- Langkah 3: sandi baru ----------

  Future<void> _simpanSandi() async {
    setState(() => _galatSimpan = null);
    if (!_form3.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    setState(() => _loading = true);
    final galat = await AuthService.aturUlangSandi(_email, _sandiC.text);
    if (!mounted) return;
    setState(() => _loading = false);

    if (galat != null) {
      setState(() => _galatSimpan = galat);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Kata sandi berhasil diperbarui')),
    );
    Navigator.of(context).pushNamedAndRemoveUntil(
      widget.kembaliKe ?? NavTab.beranda.route,
      (_) => false,
    );
  }

  // ---------- Halaman ----------

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _langkah == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _kembali();
      },
      child: switch (_langkah) {
        0 => _langkah1(),
        1 => _langkah2(),
        _ => _langkah3(),
      },
    );
  }

  Widget _langkah1() {
    return AuthScaffold(
      key: const ValueKey('lupa-1'),
      title: 'Form Masuk',
      onBack: _kembali,
      langkah: 1,
      bawah: AuthLinkRow(
        awalan: 'Butuh bantuan lain?',
        tautan: 'Hubungi CS Ryokou',
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const BantuanScreen()),
        ),
      ),
      children: [
        const AuthHeader(
          leading: AuthLogoBox(),
          eyebrow: 'LANGKAH 1 • VERIFIKASI',
          judul: 'Lupa Kata Sandi?',
          subjudul:
              'Masukkan alamat email yang terdaftar pada akun RYOKOU kamu. Kami akan mengirimkan kode verifikasi (OTP) untuk mengatur ulang sandi.',
        ),
        const SizedBox(height: 28),
        Form(
          key: _form1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const AuthLabel('Alamat Email Terdaftar'),
                    TextFormField(
                      controller: _emailC,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      autocorrect: false,
                      enableSuggestions: false,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      style: authTeksInput,
                      validator: (v) =>
                          AuthService.validasiEmail(v) ?? _emailGalat,
                      onChanged: (_) {
                        if (_emailGalat != null) {
                          setState(() => _emailGalat = null);
                        }
                      },
                      onFieldSubmitted: (_) => _kirimOtp(),
                      decoration: authDeco(
                        hint: 'contoh: budi@gmail.com',
                        ikon: Icons.mail_outline_rounded,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const AuthInfoRow(
                      'Pastikan email aktif dan dapat menerima pesan masuk dari RYOKOU ID.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              AuthButton(label: 'Kirim Kode OTP', onPressed: _kirimOtp),
            ],
          ),
        ),
      ],
    );
  }

  Widget _langkah2() {
    final bisaKirimUlang = _sisaDetik == 0;
    final mm = (_sisaDetik ~/ 60).toString().padLeft(2, '0');
    final ss = (_sisaDetik % 60).toString().padLeft(2, '0');

    return AuthScaffold(
      key: const ValueKey('lupa-2'),
      title: 'Form Masuk',
      onBack: _kembali,
      langkah: 2,
      children: [
        const AuthHeader(
          leading: AuthLogoBox(ikon: Icons.mark_email_read_outlined),
          judul: 'Verifikasi Kode OTP',
          subjudul: 'Masukkan 6 digit kode keamanan yang telah dikirimkan ke alamat email tujuan:',
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(color: AppColors.shadow, blurRadius: 10, offset: Offset(0, 2)),
            ],
          ),
          child: Row(
            children: [
              const Icon(Icons.alternate_email_rounded, color: AppColors.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.profilText,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  _timer?.cancel();
                  setState(() => _langkah = 0);
                },
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: const Text('Ubah', style: TextStyle(fontWeight: FontWeight.w600)),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.profilSubtext,
                  backgroundColor: AppColors.cardSoft,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        OtpField(
          controller: _otpC,
          focusNode: _otpF,
          galat: _otpGalat != null,
          onChanged: (_) {
            if (_otpGalat != null) setState(() => _otpGalat = null);
          },
        ),
        if (_otpGalat != null) ...[
          const SizedBox(height: 10),
          Text(
            _otpGalat!,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12.5, color: AuthColors.error),
          ),
        ],
        const SizedBox(height: 14),
        Center(
          child: bisaKirimUlang
              ? TextButton(
                  onPressed: _kirimUlang,
                  child: const Text(
                    'Kirim ulang kode',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.schedule_rounded, size: 18, color: AppColors.profilSubtext),
                    const SizedBox(width: 6),
                    const Text(
                      'Kirim ulang kode dalam ',
                      style: TextStyle(fontSize: 14, color: AppColors.profilSubtext),
                    ),
                    Text(
                      '$mm:$ss',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
        ),
        const SizedBox(height: 18),
        AuthButton(label: 'Verifikasi & Lanjutkan', onPressed: _verifikasi),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AuthColors.infoBox,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline_rounded, color: AppColors.profilSubtext),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tidak menerima email?',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.profilText,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Pastikan mengecek folder Spam atau Promosi di kotak masuk email Anda.',
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.45,
                        color: AppColors.profilSubtext,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Kotak khusus uji coba (hapus saat OTP sudah dikirim lewat server).
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF7E0),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFF2DE9A)),
          ),
          child: Row(
            children: [
              const Icon(Icons.science_outlined, size: 18, color: Color(0xFF8A6D00)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Mode uji coba: kode OTP kamu $_kodeOtp',
                  style: const TextStyle(fontSize: 13, color: Color(0xFF6B5400)),
                ),
              ),
              TextButton(
                onPressed: () {
                  _otpC.text = _kodeOtp;
                  setState(() => _otpGalat = null);
                },
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, 30),
                  foregroundColor: const Color(0xFF6B5400),
                ),
                child: const Text('Isi', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _langkah3() {
    return AuthScaffold(
      key: const ValueKey('lupa-3'),
      title: 'Form Masuk',
      onBack: _kembali,
      langkah: 3,
      children: [
        const AuthHeader(
          leading: AuthLogoBox(),
          eyebrow: 'TAHAP 3 • PEMULIHAN AKUN',
          judul: 'Buat Kata Sandi Baru',
          subjudul:
              'Kata sandi baru kamu harus berbeda dari kata sandi yang pernah digunakan sebelumnya.',
        ),
        const SizedBox(height: 28),
        AuthCard(
          child: Form(
            key: _form3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AuthLabel('Kata Sandi Baru'),
              AuthPasswordField(
                controller: _sandiC,
                hint: 'Minimal 8 karakter',
                textInputAction: TextInputAction.next,
                validator: AuthService.validasiSandi,
                onChanged: (_) {
                  if (_ulangC.text.isNotEmpty) _form3.currentState?.validate();
                },
              ),
              const SizedBox(height: 20),
              const AuthLabel('Konfirmasi Kata Sandi'),
              AuthPasswordField(
                controller: _ulangC,
                hint: 'Ulangi kata sandi baru',
                ikon: Icons.lock_reset_rounded,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Ulangi kata sandi baru';
                  if (v != _sandiC.text) return 'Konfirmasi kata sandi tidak sama';
                  return null;
                },
                onFieldSubmitted: (_) => _simpanSandi(),
              ),
              if (_galatSimpan != null) ...[
                const SizedBox(height: 16),
                AuthGalat(_galatSimpan!),
              ],
              const SizedBox(height: 28),
              AuthButton(
                label: 'Simpan Sandi & Masuk',
                ikon: Icons.check_circle_outline_rounded,
                onPressed: _simpanSandi,
                loading: _loading,
              ),
            ],
          ),
          ),
        ),
      ],
    );
  }
}