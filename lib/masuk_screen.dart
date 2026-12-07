import 'package:flutter/material.dart' hide Text;
import 'package:ryokou/bahasa.dart';

import 'data/auth_service.dart';
import 'theme/app_colors.dart';
import 'widgets/auth_widgets.dart';
import 'widgets/navbar.dart';

/// Halaman Masuk (login) sesuai desain terbaru.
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

  void _keDaftar() =>
      Navigator.of(context).pushReplacementNamed(AuthRoutes.daftar);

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

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Form Masuk',
      modeLoginGelap: true,
      onBack: _kembali,
      bawah: Column(
        children: [
          AuthLinkRow(
            awalan: 'Belum punya akun?',
            tautan: 'Daftar',
            onTap: _keDaftar,
          ),
          AuthLinkRow(
            awalan: 'Ntar ajadeh, mau liat unit nya dulu.',
            tautan: 'Beranda',
            onTap: _keBerandaTamu,
          ),
        ],
      ),
      children: [
        const SizedBox(height: 16),
        AuthCard(
          padding: const EdgeInsets.fromLTRB(20, 26, 20, 24),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(child: AuthLogoBox()),
                const SizedBox(height: 16),
                const Text(
                  'Selamat Datang Kembali!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.profilText,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Masuk ke akun RYOKOU untuk melanjutkan perjalanan seru di Malang & Batu.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.45,
                    color: AppColors.profilSubtext,
                  ),
                ),
                const SizedBox(height: 24),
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
                const SizedBox(height: 18),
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
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 8,
                      ),
                    ),
                    child: const Text(
                      'Lupa Password?',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                if (_galat != null) ...[
                  const SizedBox(height: 4),
                  AuthGalat(_galat!),
                ],
                const SizedBox(height: 12),
                AuthButton(
                  label: 'Masuk ke Akun',
                  onPressed: _masuk,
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