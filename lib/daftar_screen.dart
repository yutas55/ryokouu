import 'package:flutter/material.dart' hide Text;
import 'package:ryokou/bahasa.dart';

import 'data/auth_service.dart';
import 'theme/app_colors.dart';
import 'utils/telepon.dart';
import 'widgets/auth_widgets.dart';
import 'widgets/navbar.dart';

class _OpsiStatus {
  final String label;
  final IconData ikon;
  const _OpsiStatus(this.label, this.ikon);
}

const _opsiStatus = <_OpsiStatus>[
  _OpsiStatus('Turis / Wisatawan', Icons.explore_outlined),
  _OpsiStatus('Mahasiswa / Pelajar', Icons.school_outlined),
  _OpsiStatus('Pekerja / Karyawan', Icons.work_outline_rounded),
  _OpsiStatus('Warga Lokal', Icons.home_outlined),
];

IconData _ikonStatus(String? label) => _opsiStatus
    .firstWhere(
      (o) => o.label == label,
      orElse: () => _opsiStatus.first,
    )
    .ikon;

/// Form Pendaftaran 3 langkah sesuai desain terbaru.
class DaftarScreen extends StatefulWidget {
  const DaftarScreen({super.key});

  @override
  State<DaftarScreen> createState() => _DaftarScreenState();
}

class _DaftarScreenState extends State<DaftarScreen> {
  final _form1 = GlobalKey<FormState>();
  final _form2 = GlobalKey<FormState>();
  final _form3 = GlobalKey<FormState>();

  final _namaC = TextEditingController();
  final _sandiC = TextEditingController();
  final _telpC = TextEditingController();
  final _emailC = TextEditingController();

  int _langkah = 0; // 0..2
  String? _status;
  bool _setuju = false;
  bool _setujuGalat = false;
  String? _emailGalat;
  bool _loading = false;

  @override
  void dispose() {
    _namaC.dispose();
    _sandiC.dispose();
    _telpC.dispose();
    _emailC.dispose();
    super.dispose();
  }

  // ---------- Navigasi ----------

  void _kembali() {
    FocusScope.of(context).unfocus();
    if (_langkah > 0) {
      setState(() => _langkah--);
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _keMasuk() =>
      Navigator.of(context).pushReplacementNamed(AuthRoutes.masuk);

  void _keBerandaTamu() => Navigator.of(
    context,
  ).pushNamedAndRemoveUntil(NavTab.beranda.route, (_) => false);

  void _lanjut1() {
    if (_form1.currentState!.validate()) {
      FocusScope.of(context).unfocus();
      setState(() => _langkah = 1);
    }
  }

  void _lanjut2() {
    if (_form2.currentState!.validate()) {
      FocusScope.of(context).unfocus();
      setState(() => _langkah = 2);
    }
  }

  // ---------- Selesai: popup konfirmasi -> daftar -> Beranda ----------

  Future<void> _selesai() async {
    final formOk = _form3.currentState!.validate();
    if (!_setuju) setState(() => _setujuGalat = true);
    if (!formOk || !_setuju) return;

    if (AuthService.emailTerdaftar(_emailC.text)) {
      setState(() => _emailGalat = 'Email sudah terdaftar. Silakan masuk.');
      _form3.currentState!.validate();
      return;
    }

    FocusScope.of(context).unfocus();
    final lanjut = await showDialog<bool>(
      context: context,
      builder: (_) => _DialogRingkasan(
        nama: _namaC.text.trim(),
        status: _status ?? _opsiStatus.first.label,
        telp: _telpC.text.trim(),
        email: _emailC.text.trim(),
      ),
    );
    if (lanjut != true || !mounted) return;

    setState(() => _loading = true);
    final galat = await AuthService.daftar(
      nama: _namaC.text,
      status: _status ?? _opsiStatus.first.label,
      sandi: _sandiC.text,
      telp: _telpC.text,
      email: _emailC.text,
    );
    if (!mounted) return;
    setState(() => _loading = false);

    final messenger = ScaffoldMessenger.of(context);
    if (galat != null) {
      setState(() => _emailGalat = galat);
      _form3.currentState?.validate();
      messenger.showSnackBar(SnackBar(content: Text(galat)));
      return;
    }

    messenger.showSnackBar(
      const SnackBar(content: Text('Pendaftaran berhasil. Selamat datang!')),
    );
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(NavTab.beranda.route, (_) => false);
  }

  void _bukaSyarat() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (_) => const Padding(
        padding: EdgeInsets.fromLTRB(24, 4, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Syarat & Ketentuan',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 12),
            Text(
              '1. Penyewa wajib memakai data diri yang benar dan sesuai KTP.\n'
              '2. Motor hanya boleh dipakai di wilayah operasional Kota Malang '
              'dan Kota Batu.\n'
              '3. Keterlambatan, kerusakan, dan keluar wilayah dapat dikenakan '
              'denda sesuai ketentuan RYOKOU.\n'
              '4. Data pribadi hanya dipakai untuk keperluan penyewaan dan '
              'tidak dibagikan ke pihak ketiga.',
              style: TextStyle(fontSize: 13.5, height: 1.5),
            ),
          ],
        ),
      ),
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

  // ----- Langkah 1 -----

  Widget _langkah1() {
    return AuthScaffold(
      key: const ValueKey('daftar-1'),
      title: 'Form Pendaftaran',
      progressWidget: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Langkah 1 dari 3',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              Text(
                'Data Diri',
                style: TextStyle(
                  fontSize: 11.5,
                  color: AppColors.profilSubtext,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const AuthStepBar(total: 3, aktif: 1),
        ],
      ),
      bawah: Column(
        children: [
          AuthLinkRow(
            awalan: 'Sudah punya akun?',
            tautan: 'Masuk',
            onTap: _keMasuk,
          ),
          AuthLinkRow(
            awalan: 'Skip dulu deh loginnya',
            tautan: 'Beranda',
            onTap: _keBerandaTamu,
          ),
        ],
      ),
      children: [
        // Banner Selamat Datang Teal Gelap
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0E4752), Color(0xFF06323B)],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1F06323B),
                blurRadius: 14,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: const Row(
            children: [
              AuthLogoBox(),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Selamat Datang di\nRYOKOU!',
                      style: TextStyle(
                        fontSize: 18,
                        height: 1.2,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Mari buat akun perjalananmu menjelajahi sejuknya Malang & Batu.',
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.35,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Kartu Putih Form Langkah 1
        AuthCard(
          child: Form(
            key: _form1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AuthLabel('Nama Lengkap', catatan: '(Sesuai KTP)'),
                TextFormField(
                  controller: _namaC,
                  textCapitalization: TextCapitalization.words,
                  keyboardType: TextInputType.name,
                  textInputAction: TextInputAction.next,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  style: authTeksInput,
                  validator: AuthService.validasiNama,
                  decoration: authDeco(
                    hint: 'Contoh: Budi Pratama Nugraha',
                    ikon: Icons.person_outline_rounded,
                  ),
                ),
                const SizedBox(height: 18),
                const AuthLabel('Kamu sebagai apa di Malang/Batu'),
                DropdownButtonFormField<String>(
                  value: _status,
                  isExpanded: true,
                  borderRadius: BorderRadius.circular(16),
                  icon: const Icon(Icons.keyboard_arrow_down_rounded),
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  style: authTeksInput,
                  hint: const Text(
                    'Pilih status kamu',
                    style: TextStyle(fontSize: 14.5, color: AppColors.hint),
                  ),
                  decoration: authDeco(hint: '', ikon: Icons.badge_outlined),
                  validator: (v) =>
                      v == null ? 'Pilih status kamu terlebih dahulu' : null,
                  onChanged: (v) => setState(() => _status = v),
                  items: [
                    for (final o in _opsiStatus)
                      DropdownMenuItem(
                        value: o.label,
                        child: Row(
                          children: [
                            Icon(o.ikon, size: 20, color: AppColors.primary),
                            const SizedBox(width: 10),
                            Text(o.label),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                const AuthInfoRow(
                  'Mohon isi sesuai status kamu untuk memudahkan proses pendataan di Ryokou',
                ),
                const SizedBox(height: 18),
                const AuthLabel('Kata Sandi'),
                AuthPasswordField(
                  controller: _sandiC,
                  hint: 'Minimal 8 karakter',
                  validator: AuthService.validasiSandi,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _lanjut1(),
                ),
                const SizedBox(height: 22),
                AuthButton(
                  label: 'Lanjut ke Halaman Berikutnya',
                  onPressed: _lanjut1,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ----- Langkah 2 -----

  Widget _langkah2() {
    return AuthScaffold(
      key: const ValueKey('daftar-2'),
      title: 'Form Pendaftaran',
      rightBadge: '2/3',
      onBack: _kembali,
      progressWidget: Column(
        children: [
          const AuthStepBar(total: 3, aktif: 2),
          const SizedBox(height: 6),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '1. Data Diri',
                style: TextStyle(fontSize: 11, color: AppColors.primary),
              ),
              Text(
                '2. No. Telepon',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              Text(
                '3. Verifikasi',
                style: TextStyle(fontSize: 11, color: AppColors.profilSubtext),
              ),
            ],
          ),
        ],
      ),
      children: [
        const AuthLogoBox(),
        const SizedBox(height: 14),
        const Text(
          'Yuk kita lanjut !',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppColors.profilText,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Masukkan nomor telepon kamu yang aktif agar pihak Ryokou bisa menghubungi anda jika ada sesuatu',
          style: TextStyle(
            fontSize: 13.5,
            height: 1.45,
            color: AppColors.profilSubtext,
          ),
        ),
        const SizedBox(height: 18),
        Form(
          key: _form2,
          child: AuthCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Nomor Telepon Terdaftar',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.profilText,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AuthColors.infoBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check_circle_outline_rounded,
                            size: 13,
                            color: AppColors.primary,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'WhatsApp Aktif',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 52,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF6F8F9),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AuthColors.fieldBorder),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.smartphone_rounded,
                            size: 18,
                            color: AppColors.profilText,
                          ),
                          SizedBox(width: 6),
                          Text(
                            '+62',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.profilText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _telpC,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.done,
                        inputFormatters: [FormatTelepon()],
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        style: authTeksInput.copyWith(fontSize: 16),
                        validator: validasiTelepon,
                        onChanged: (_) => setState(() {}),
                        onFieldSubmitted: (_) => _lanjut2(),
                        decoration: authDeco(
                          hint: '812-3456-7890',
                          suffix: _telpC.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(
                                    Icons.cancel_outlined,
                                    size: 18,
                                    color: AppColors.hint,
                                  ),
                                  onPressed: () =>
                                      setState(() => _telpC.clear()),
                                )
                              : null,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 15,
                      color: AppColors.profilSubtext,
                    ),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Pastikan nomor terhubung dengan WhatsApp untuk menerima kode OTP.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.profilSubtext,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        AuthCard(
          padding: const EdgeInsets.all(16),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.primary,
                child: Icon(
                  Icons.verified_user_outlined,
                  size: 18,
                  color: Colors.white,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Jaminan Keamanan Data',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Nomor WhatsApp Anda hanya digunakan untuk konfirmasi penyewaan resmi RYOKOU, pengantaran unit, dan bantuan darurat 24 jam selama di Malang Raya. Bebas spam promosi.',
                      style: TextStyle(
                        fontSize: 13,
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
        const SizedBox(height: 24),
        AuthButton(label: 'Lanjut ke Halaman Berikutnya', onPressed: _lanjut2),
        const SizedBox(height: 10),
        _tombolUbahData(),
      ],
    );
  }

  // ----- Langkah 3 -----

  Widget _langkah3() {
    final emailValid =
        AuthService.validasiEmail(_emailC.text) == null && _emailGalat == null;

    return AuthScaffold(
      key: const ValueKey('daftar-3'),
      title: 'Form Pendaftaran',
      rightBadge: 'Langkah 3/3',
      onBack: _kembali,
      progressWidget: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A000000),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: const Row(
          children: [
            _LangkahChip(selesai: true, nomor: '1', label: 'Data Diri'),
            Expanded(child: Divider(color: AppColors.primary, thickness: 1.5)),
            _LangkahChip(selesai: true, nomor: '2', label: 'Verifikasi'),
            Expanded(child: Divider(color: AppColors.primary, thickness: 1.5)),
            _LangkahChip(selesai: false, nomor: '3', label: 'Email'),
          ],
        ),
      ),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AuthColors.infoBg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.mail_outline_rounded, size: 13, color: AppColors.primary),
                SizedBox(width: 5),
                Text(
                  'Langkah Terakhir',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Masukkan Alamat Email\nAnda',
          style: TextStyle(
            fontSize: 22,
            height: 1.2,
            fontWeight: FontWeight.w800,
            color: AppColors.profilText,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'E-tiket booking rental, invoice resmi, dan kartu member RYOKOU akan dikirimkan ke email ini.',
          style: TextStyle(
            fontSize: 13.5,
            height: 1.45,
            color: AppColors.profilSubtext,
          ),
        ),
        const SizedBox(height: 18),
        Form(
          key: _form3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Alamat Email Utama',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.profilText,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFDECEC),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Wajib diisi',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AuthColors.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _emailC,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      autocorrect: false,
                      enableSuggestions: false,
                      autofillHints: const [AutofillHints.email],
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      style: authTeksInput.copyWith(fontSize: 15.5),
                      validator: (v) =>
                          AuthService.validasiEmail(v) ?? _emailGalat,
                      onChanged: (_) => setState(() => _emailGalat = null),
                      onFieldSubmitted: (_) => _selesai(),
                      decoration: authDeco(
                        hint: 'budi.pratama@gmail.com',
                        ikon: Icons.mail_outline_rounded,
                        suffix: emailValid
                            ? const Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.primary,
                              )
                            : null,
                      ),
                    ),
                    if (emailValid) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: AuthColors.infoBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.verified_rounded,
                              size: 18,
                              color: AppColors.primary,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Format email valid & siap menerima tiket',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _kartuSetuju(),
              const SizedBox(height: 20),
              AuthButton(
                label: 'Selesaikan Pendaftaran & Mulai Sewa Motor',
                onPressed: _setuju ? _selesai : null,
                loading: _loading,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _tombolUbahData(),
      ],
    );
  }

  Widget _kartuSetuju() {
    return AuthCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => setState(() {
                  _setuju = !_setuju;
                  _setujuGalat = false;
                }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 26,
                  height: 26,
                  margin: const EdgeInsets.only(top: 2, right: 12),
                  decoration: BoxDecoration(
                    color: _setuju ? AppColors.primary : Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: _setujuGalat
                          ? AuthColors.error
                          : AppColors.primary,
                      width: 2,
                    ),
                  ),
                  child: _setuju
                      ? const Icon(
                          Icons.check_rounded,
                          size: 18,
                          color: Colors.white,
                        )
                      : null,
                ),
              ),
              Expanded(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text('Saya menyetujui ', style: _gayaSetuju),
                    GestureDetector(
                      onTap: _bukaSyarat,
                      child: const Text(
                        'Syarat & Ketentuan',
                        style: TextStyle(
                          fontSize: 13.5,
                          height: 1.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                    const Text(
                      ' serta kebijakan privasi sewa motor RYOKOU untuk wilayah operasional Kota Malang dan Kota Batu.',
                      style: _gayaSetuju,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_setujuGalat) ...[
            const SizedBox(height: 8),
            const Text(
              'Centang persetujuan ini untuk melanjutkan',
              style: TextStyle(fontSize: 12, color: AuthColors.error),
            ),
          ],
        ],
      ),
    );
  }

  static const _gayaSetuju = TextStyle(
    fontSize: 13.5,
    height: 1.5,
    color: AppColors.profilSubtext,
  );

  Widget _tombolUbahData() {
    return Center(
      child: TextButton.icon(
        onPressed: _kembali,
        icon: const Icon(Icons.edit_outlined, size: 17),
        label: const Text(
          'Ubah Data Diri Sebelumnya',
          style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
        ),
        style: TextButton.styleFrom(foregroundColor: AppColors.profilSubtext),
      ),
    );
  }
}

class _LangkahChip extends StatelessWidget {
  final bool selesai;
  final String nomor;
  final String label;
  const _LangkahChip({
    required this.selesai,
    required this.nomor,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 11,
          backgroundColor: AppColors.primary,
          child: selesai
              ? const Icon(Icons.check_rounded, size: 13, color: Colors.white)
              : Text(
                  nomor,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: selesai ? FontWeight.w600 : FontWeight.w800,
            color: AppColors.profilText,
          ),
        ),
      ],
    );
  }
}

// =====================================================================
//  Popup konfirmasi (Ringkasan Data Pendaftar)
// =====================================================================

class _DialogRingkasan extends StatelessWidget {
  final String nama;
  final String status;
  final String telp;
  final String email;

  const _DialogRingkasan({
    required this.nama,
    required this.status,
    required this.telp,
    required this.email,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(
              child: CircleAvatar(
                radius: 28,
                backgroundColor: AuthColors.infoBg,
                child: Icon(
                  Icons.how_to_reg_rounded,
                  size: 30,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Satu Langkah Lagi!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.profilText,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Pastikan data kamu sudah benar sebelum menyelesaikan pendaftaran.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.4,
                color: AppColors.profilSubtext,
              ),
            ),
            const SizedBox(height: 18),
            _ringkasan(),
            const SizedBox(height: 20),
            AuthButton(
              label: 'Selesaikan Pendaftaran',
              ikon: Icons.check_circle_outline_rounded,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text(
                'Periksa Lagi',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.profilSubtext,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _ringkasan() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFECEEEF),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.badge_outlined, color: AppColors.primary, size: 26),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Ringkasan Data Pendaftar',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.profilText,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFDDE0E1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Tervalidasi',
                  style: TextStyle(fontSize: 11.5, color: AppColors.profilSubtext),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                _baris('Nama Lengkap', Text(nama, textAlign: TextAlign.right, style: _nilai)),
                const Divider(height: 1, color: AppColors.divider),
                _baris(
                  'Kategori Penyewa',
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AuthColors.infoBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(_ikonStatus(status), size: 16, color: AppColors.primary),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            status,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Divider(height: 1, color: AppColors.divider),
                _baris(
                  'Nomor WhatsApp',
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.chat_outlined, size: 16, color: AppColors.profilSubtext),
                      const SizedBox(width: 6),
                      Flexible(child: Text('+62 $telp', style: _nilai)),
                    ],
                  ),
                ),
                const Divider(height: 1, color: AppColors.divider),
                _baris('Alamat Email', Text(email, textAlign: TextAlign.right, style: _nilai)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static const _nilai = TextStyle(
    fontSize: 13.5,
    fontWeight: FontWeight.w700,
    color: AppColors.profilText,
  );

  Widget _baris(String label, Widget nilai) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: AppColors.profilSubtext),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Align(alignment: Alignment.centerRight, child: nilai),
          ),
        ],
      ),
    );
  }
}