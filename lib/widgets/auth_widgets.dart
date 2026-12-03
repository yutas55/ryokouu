import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:ryokou/bahasa.dart';

import '../theme/app_assets.dart';
import '../theme/app_colors.dart';
import 'common_widgets.dart';

/// Warna tambahan khusus halaman autentikasi.
class AuthColors {
  static const stepOff = Color(0xFFE1E7EC);
  static const fieldBorder = Color(0xFFE6EBED);
  static const error = Color(0xFFD32F2F);
  static const infoBg = Color(0xFFE3F3F8);
  static const infoBox = Color(0xFFECEEEF);
  static const ok = Color(0xFF1B7F4B);
}

// ---------------------------------------------------------------------
//  Kerangka halaman: tombol kembali + judul + progress + isi
// ---------------------------------------------------------------------

class AuthScaffold extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;

  /// Jumlah segmen progress yang terisi (1..[totalLangkah]). Null = tanpa progress.
  final int? langkah;
  final int totalLangkah;
  final List<Widget> children;

  /// Widget yang menempel di bagian bawah halaman (mis. tautan Masuk/Beranda).
  final Widget? bawah;

  const AuthScaffold({
    super.key,
    required this.title,
    this.onBack,
    required this.children,
    this.langkah,
    this.totalLangkah = 3,
    this.bawah,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBg,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 56,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (onBack != null)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        tooltip: tr('Kembali'),
                        onPressed: onBack,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          color: AppColors.profilText,
                        ),
                      ),
                    ),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.profilText,
                    ),
                  ),
                ],
              ),
            ),
            if (langkah != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: AuthStepBar(total: totalLangkah, aktif: langkah!),
              ),
            Expanded(
              child: CustomScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                    sliver: SliverFillRemaining(
                      hasScrollBody: false,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ...children,
                          if (bawah != null) ...[
                            const Spacer(),
                            const SizedBox(height: 24),
                            bawah!,
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AuthStepBar extends StatelessWidget {
  final int total;
  final int aktif;
  const AuthStepBar({super.key, required this.total, required this.aktif});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < total; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              height: 4,
              decoration: BoxDecoration(
                color: i < aktif ? AppColors.primary : AuthColors.stepOff,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------
//  Header (logo + judul + subjudul)
// ---------------------------------------------------------------------

class AuthLogoBox extends StatelessWidget {
  final IconData? ikon;
  const AuthLogoBox({super.key, this.ikon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: ikon == null ? const Color(0xFFE9F1F3) : AuthColors.infoBg,
        borderRadius: BorderRadius.circular(18),
      ),
      child: ikon == null
          ? const AssetImg(
              AppAssets.logo,
              width: 48,
              height: 48,
              fallbackIcon: Icons.two_wheeler,
            )
          : Icon(ikon, size: 30, color: AppColors.primary),
    );
  }
}

class AuthHeader extends StatelessWidget {
  final String? eyebrow;
  final String judul;
  final String subjudul;

  /// null = tanpa kotak di kiri.
  final Widget? leading;

  const AuthHeader({
    super.key,
    required this.judul,
    required this.subjudul,
    this.eyebrow,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (leading != null) ...[leading!, const SizedBox(width: 14)],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (eyebrow != null) ...[
                Text(
                  eyebrow!,
                  style: const TextStyle(
                    fontSize: 11,
                    letterSpacing: 0.6,
                    fontWeight: FontWeight.w600,
                    color: AppColors.profilSubtext,
                  ),
                ),
                const SizedBox(height: 4),
              ],
              Text(
                judul,
                style: const TextStyle(
                  fontSize: 22,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                  color: AppColors.profilText,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subjudul,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.45,
                  color: AppColors.profilSubtext,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------
//  Field
// ---------------------------------------------------------------------

class AuthLabel extends StatelessWidget {
  final String teks;
  final String? catatan;
  const AuthLabel(this.teks, {super.key, this.catatan});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text.rich(
        TextSpan(
          text: teks,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.profilText,
          ),
          children: [
            if (catatan != null)
              TextSpan(
                text: '  $catatan',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: AppColors.hint,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

OutlineInputBorder _batas(Color warna, [double lebar = 1]) =>
    OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide(color: warna, width: lebar),
    );

/// Dekorasi field putih membulat seperti di desain.
InputDecoration authDeco({
  required String hint,
  IconData? ikon,
  Widget? suffix,
  Color fill = Colors.white,
}) {
  return InputDecoration(
    hintText: hint.isEmpty ? null : tr(hint),
    hintStyle: const TextStyle(fontSize: 15, color: AppColors.hint),
    filled: true,
    fillColor: fill,
    contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
    prefixIcon: ikon == null ? null : Icon(ikon, size: 22),
    prefixIconColor: AppColors.hint,
    suffixIcon: suffix,
    errorMaxLines: 2,
    errorStyle: const TextStyle(fontSize: 12, height: 1.3),
    border: _batas(AuthColors.fieldBorder),
    enabledBorder: _batas(AuthColors.fieldBorder),
    focusedBorder: _batas(AppColors.primary, 1.4),
    errorBorder: _batas(AuthColors.error),
    focusedErrorBorder: _batas(AuthColors.error, 1.4),
  );
}

const TextStyle authTeksInput = TextStyle(
  fontSize: 15,
  color: AppColors.profilText,
);

/// Field kata sandi dengan ikon mata (tampil/sembunyi).
class AuthPasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final IconData ikon;
  final String? Function(String?)? validator;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final ValueChanged<String>? onChanged;
  final FocusNode? focusNode;

  const AuthPasswordField({
    super.key,
    required this.controller,
    required this.hint,
    this.ikon = Icons.lock_outline_rounded,
    this.validator,
    this.textInputAction = TextInputAction.done,
    this.onFieldSubmitted,
    this.onChanged,
    this.focusNode,
  });

  @override
  State<AuthPasswordField> createState() => _AuthPasswordFieldState();
}

class _AuthPasswordFieldState extends State<AuthPasswordField> {
  bool _lihat = false;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      obscureText: !_lihat,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: widget.textInputAction,
      autocorrect: false,
      enableSuggestions: false,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      style: authTeksInput,
      onFieldSubmitted: widget.onFieldSubmitted,
      onChanged: widget.onChanged,
      validator: widget.validator,
      decoration: authDeco(
        hint: widget.hint,
        ikon: widget.ikon,
        suffix: IconButton(
          tooltip: tr(_lihat ? 'Sembunyikan kata sandi' : 'Tampilkan kata sandi'),
          onPressed: () => setState(() => _lihat = !_lihat),
          icon: Icon(
            _lihat ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            color: AppColors.profilSubtext,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------
//  Tombol, tautan, kotak info
// ---------------------------------------------------------------------

class AuthButton extends StatelessWidget {
  final String label;
  final IconData ikon;
  final VoidCallback? onPressed;
  final bool loading;

  const AuthButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.ikon = Icons.arrow_forward_rounded,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final aktif = onPressed != null;
    return SizedBox(
      height: 56,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: loading
              ? AppColors.primary.withAlpha(150)
              : AppColors.tombolNonaktif,
          disabledForegroundColor: loading
              ? Colors.white
              : AppColors.tombolNonaktifText,
          elevation: aktif && !loading ? 6 : 0,
          shadowColor: AppColors.primary.withAlpha(90),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shape: const StadiumBorder(),
        ),
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: Colors.white,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        maxLines: 1,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Icon(ikon, size: 22),
                ],
              ),
      ),
    );
  }
}

/// "Sudah punya akun? **Masuk**"
class AuthLinkRow extends StatelessWidget {
  final String awalan;
  final String tautan;
  final VoidCallback onTap;

  const AuthLinkRow({
    super.key,
    required this.awalan,
    required this.tautan,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          '$awalan ',
          style: const TextStyle(fontSize: 15, color: AppColors.profilText),
        ),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(6),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
            child: Text(
              tautan,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Baris kecil: ikon info + teks.
class AuthInfoRow extends StatelessWidget {
  final String teks;
  const AuthInfoRow(this.teks, {super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 1),
          child: Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: AppColors.profilSubtext,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            teks,
            style: const TextStyle(
              fontSize: 13,
              height: 1.4,
              color: AppColors.profilSubtext,
            ),
          ),
        ),
      ],
    );
  }
}

/// Banner pesan galat (merah) di atas tombol.
class AuthGalat extends StatelessWidget {
  final String pesan;
  const AuthGalat(this.pesan, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFDECEC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF5C2C2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 18,
            color: AuthColors.error,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              pesan,
              style: const TextStyle(
                fontSize: 13,
                height: 1.4,
                color: AuthColors.error,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------
//  Input OTP 6 digit
// ---------------------------------------------------------------------

class OtpField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool galat;
  final ValueChanged<String>? onChanged;
  final int panjang;

  const OtpField({
    super.key,
    required this.controller,
    required this.focusNode,
    this.galat = false,
    this.onChanged,
    this.panjang = 6,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([controller, focusNode]),
      builder: (context, _) {
        final kode = controller.text;
        return Stack(
          children: [
            Row(
              children: [
                for (var i = 0; i < panjang; i++)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(left: i == 0 ? 0 : 10),
                      child: _kotak(
                        isi: i < kode.length ? kode[i] : null,
                        aktif: focusNode.hasFocus && i == kode.length,
                      ),
                    ),
                  ),
              ],
            ),
            // TextField transparan di atas kotak: menangkap ketikan & tap.
            Positioned.fill(
              child: Opacity(
                opacity: 0,
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  keyboardType: TextInputType.number,
                  maxLength: panjang,
                  showCursor: false,
                  enableInteractiveSelection: false,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: onChanged,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    counterText: '',
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _kotak({String? isi, required bool aktif}) {
    final warnaBatas = galat
        ? AuthColors.error
        : aktif
        ? AppColors.primary
        : Colors.transparent;
    return AspectRatio(
      aspectRatio: 0.78,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: warnaBatas, width: 1.6),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: isi != null
            ? Text(
                isi,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.profilText,
                ),
              )
            : Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: Color(0xFFA9B8C0),
                  shape: BoxShape.circle,
                ),
              ),
      ),
    );
  }
}