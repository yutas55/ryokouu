import 'package:flutter/material.dart' hide Text;
import 'package:ryokou/bahasa.dart';

import 'data/auth_service.dart';
import 'theme/app_colors.dart';
import 'widgets/auth_widgets.dart';
import 'widgets/navbar.dart';

/// Halaman Masuk (login).
/// [kembaliKe]: route tujuan setelah berhasil masuk (default: Beranda).
class MasukScreen extends StatefulWidget {
  final String? kembaliKe;
  const MasukScreen({super.key, this.kembaliKe});

  @override
  State<MasukScreen> createState() => _MasukScreenState();
}

class _MasukScreenState extends State<MasukScreen> {
  final _form = GlobalKey<FormState>();
  final _emailC = TextEditingController();
  final _sandiC = TextEditingController();
  final _sandiF = FocusNode();

  bool _loading = false;
  String? _galat;

  @override
  void dispose() {
    _emailC.dispose();
    _sandiC.dispose();
    _sandiF.dispose();
    super.dispose();
  }

  /// Pegawai selalu masuk ke halaman pegawai; user ke tujuan semula / Beranda.
  String get _tujuan => AuthService.adalahPegawai
      ? PegawaiRoutes.beranda
      : (widget.kembaliKe ?? NavTab.beranda.route);

  void _kembali() {
    final nav = Navigator.of(context);
    if (nav.canPop()) {
      nav.pop();
    } else {
      nav.pushReplacementNamed(AuthRoutes.daftar);
    }
  }

  void _keDaftar() => Navigator.of(
    context,
  ).pushReplacementNamed(AuthRoutes.daftar);

  void _keBerandaTamu() => Navigator.of(
    context,
  ).pushNamedAndRemoveUntil(NavTab.beranda.route, (_) => false);

  void _keLupaSandi() => Navigator.of(context).pushNamed(
    AuthRoutes.lupaSandi,
    arguments: widget.kembaliKe,
  );

  Future<void> _masuk() async {
    setState(() => _galat = null);
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    setState(() => _loading = true);
    final galat = await AuthService.masuk(_emailC.text, _sandiC.text);
    if (!mounted) return;
    setState(() => _loading = false);

    if (galat != null) {
      setState(() => _galat = galat);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Selamat datang kembali, $namaSapaan!')),
    );
    Navigator.of(context).pushNamedAndRemoveUntil(_tujuan, (_) => false);
  }

  String get namaSapaan => (AuthService.akunAktif?.nama ?? '').split(' ').first;

  void _isiDemo(String email, String sandi) {
    setState(() {
      _emailC.text = email;
      _sandiC.text = sandi;
      _galat = null;
    });
    _form.currentState?.validate();
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Form Masuk',
      onBack: _kembali,
      bawah: Column(
        children: [
          AuthLinkRow(awalan: 'Belum punya akun?', tautan: 'Daftar', onTap: _keDaftar),
          AuthLinkRow(
            awalan: 'Ntar ajadeh, mau liat unit nya dulu.',
            tautan: 'Beranda',
            onTap: _keBerandaTamu,
          ),
        ],
      ),
      children: [
        const AuthHeader(
          leading: AuthLogoBox(),
          judul: 'Selamat Datang Kembali!',
          subjudul: 'Masuk ke akun RYOKOU untuk melanjutkan perjalanan seru di Malang & Batu.',
        ),
        const SizedBox(height: 28),
        Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AuthLabel('Alamat Email'),
              TextFormField(
                controller: _emailC,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autocorrect: false,
                enableSuggestions: false,
                autofillHints: const [AutofillHints.email],
                autovalidateMode: AutovalidateMode.onUserInteraction,
                style: authTeksInput,
                validator: AuthService.validasiEmail,
                onChanged: (_) {
                  if (_galat != null) setState(() => _galat = null);
                },
                onFieldSubmitted: (_) => _sandiF.requestFocus(),
                decoration: authDeco(
                  hint: 'contoh@email.com',
                  ikon: Icons.mail_outline_rounded,
                ),
              ),
              const SizedBox(height: 20),
              const AuthLabel('Kata Sandi'),
              AuthPasswordField(
                controller: _sandiC,
                focusNode: _sandiF,
                hint: 'Masukkan kata sandi',
                validator: AuthService.validasiSandi,
                onChanged: (_) {
                  if (_galat != null) setState(() => _galat = null);
                },
                onFieldSubmitted: (_) => _masuk(),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _keLupaSandi,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                  ),
                  child: const Text(
                    'Lupa Password?',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              if (_galat != null) ...[
                const SizedBox(height: 4),
                AuthGalat(_galat!),
              ],
              const SizedBox(height: 18),
              AuthButton(
                label: 'Masuk ke Akun',
                onPressed: _masuk,
                loading: _loading,
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        _kartuDemo(),
      ],
    );
  }

  /// Kredensial dummy untuk testing.
  Widget _kartuDemo() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AuthColors.infoBox,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.science_outlined, size: 18, color: AppColors.primary),
              SizedBox(width: 8),
              Text(
                'Akun demo untuk testing',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _barisDemo(
            judul: 'User (penyewa)',
            email: AuthService.emailDemo,
            sandi: AuthService.sandiDemo,
          ),
          const SizedBox(height: 10),
          _barisDemo(
            judul: 'Pegawai',
            email: AuthService.emailPegawaiDemo,
            sandi: AuthService.sandiPegawaiDemo,
          ),
        ],
      ),
    );
  }

  Widget _barisDemo({
    required String judul,
    required String email,
    required String sandi,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          judul,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
        Text(
          'Email: $email\nSandi: $sandi',
          style: const TextStyle(
            fontSize: 13,
            height: 1.6,
            color: AppColors.profilSubtext,
          ),
        ),
        TextButton.icon(
          onPressed: () => _isiDemo(email, sandi),
          icon: const Icon(Icons.bolt_rounded, size: 18),
          label: const Text(
            'Isi otomatis',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primary,
            padding: EdgeInsets.zero,
            minimumSize: const Size(0, 32),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
      ],
    );
  }
}