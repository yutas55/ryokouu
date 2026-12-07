import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:ryokou/bahasa.dart';

import '../theme/app_assets.dart';
import '../theme/app_colors.dart';
import 'common_widgets.dart';

/// Warna tambahan khusus halaman autentikasi.
class AuthColors {
  static const stepOff = Color(0xFFD9E6EA);
  static const fieldBorder = Color(0xFFE6EBED);
  static const error = Color(0xFFD32F2F);
  static const infoBg = Color(0xFFE3F3F8);
  static const infoBox = Color(0xFFECEEEF);
  static const ok = Color(0xFF1B7F4B);
  static const gradTop = Color(0xFFCFE8EC);
  static const gradMid = Color(0xFFEAF5F7);
  static const gradBottom = Color(0xFFC7E3E8);
  static const loginGradTop = Color(0xFF7CB2BC);
  static const loginGradMid = Color(0xFFA7CFD7);
  static const loginGradBottom = Color(0xFF5D99A4);
}

// ---------------------------------------------------------------------
//  Kerangka halaman: gradasi lembut + app bar + progress + isi
// ---------------------------------------------------------------------

class AuthScaffold extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;

  /// Jumlah segmen progress yang terisi (1..[totalLangkah]). Null = tanpa progress.
  final int? langkah;
  final int totalLangkah;

  /// Widget custom di bawah app bar (menggantikan bar progress default jika diisi).
  final Widget? progressWidget;

  /// Pill kecil di kanan app bar (mis. "2/3" atau "Langkah 3/3").
  final String? rightBadge;

  /// true untuk gradasi teal lebih pekat seperti pada halaman Form Masuk.
  final bool modeLoginGelap;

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
    this.progressWidget,
    this.rightBadge,
    this.modeLoginGelap = false,
    this.bawah,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: modeLoginGelap
                ? const [
                    AuthColors.loginGradTop,
                    AuthColors.loginGradMid,
                    AuthColors.loginGradBottom,
                  ]
                : const [
                    AuthColors.gradTop,
                    AuthColors.gradMid,
                    AuthColors.gradBottom,
                  ],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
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
                        child: Padding(
                          padding: const EdgeInsets.only(left: 12),
                          child: Material(
                            color: Colors.white.withAlpha(200),
                            shape: const CircleBorder(),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: onBack,
                              child: const Padding(
                                padding: EdgeInsets.all(8),
                                child: Icon(
                                  Icons.arrow_back_rounded,
                                  size: 22,
                                  color: AppColors.profilText,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: modeLoginGelap
                            ? Colors.white
                            : AppColors.profilText,
                      ),
                    ),
                    if (rightBadge != null)
                      Align(
                        alignment: Alignment.centerRight,
                        child: Container(
                          margin: const EdgeInsets.only(right: 16),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AuthColors.infoBg,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.primary.withAlpha(45),
                            ),
                          ),
                          child: Text(
                            rightBadge!,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (progressWidget != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: progressWidget!,
                )
              else if (langkah != null)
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
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                      sliver: SliverFillRemaining(
                        hasScrollBody: false,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ...children,
                            if (bawah != null) ...[
                              const Spacer(),
                              const SizedBox(height: 22),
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
      ),
    );
  }
}

class AuthCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const AuthCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F06414B),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: child,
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
      width: 58,
      height: 58,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: ikon == null ? Colors.white : AuthColors.infoBg,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: ikon == null
          ? const AssetImg(
              AppAssets.logo,
              width: 42,
              height: 42,
              fallbackIcon: Icons.two_wheeler,
            )
          : Icon(ikon, size: 28, color: AppColors.primary),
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
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AuthColors.infoBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    eyebrow!,
                    style: const TextStyle(
                      fontSize: 10.5,
                      letterSpacing: 0.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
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
                  fontSize: 13.5,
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
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            color: AppColors.profilText,
          ),
          children: [
            if (catatan != null)
              TextSpan(
                text: '  $catatan',
                style: const TextStyle(
                  fontSize: 12.5,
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
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: warna, width: lebar),
    );

/// Dekorasi field lembut di dalam kartu putih.
InputDecoration authDeco({
  required String hint,
  IconData? ikon,
  Widget? suffix,
  Color fill = const Color(0xFFF6F8F9),
}) {
  return InputDecoration(
    hintText: hint.isEmpty ? null : tr(hint),
    hintStyle: const TextStyle(fontSize: 14.5, color: AppColors.hint),
    filled: true,
    fillColor: fill,
    contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
    prefixIcon: ikon == null ? null : Icon(ikon, size: 20),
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
  fontSize: 14.5,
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
      height: 52,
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
          elevation: aktif && !loading ? 4 : 0,
          shadowColor: AppColors.primary.withAlpha(80),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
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
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(ikon, size: 20),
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
          style: const TextStyle(fontSize: 14, color: AppColors.profilText),
        ),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(6),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
            child: Text(
              tautan,
              style: const TextStyle(
                fontSize: 14,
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AuthColors.infoBg.withAlpha(170),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(
              Icons.info_outline_rounded,
              size: 16,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              teks,
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.4,
                color: AppColors.profilSubtext,
              ),
            ),
          ),
        ],
      ),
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
                      padding: EdgeInsets.only(left: i == 0 ? 0 : 8),
                      child: _kotak(
                        isi: i < kode.length ? kode[i] : null,
                        aktif: focusNode.hasFocus && i == kode.length,
                      ),
                    ),
                  ),
              ],
            ),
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
        : AuthColors.fieldBorder;
    return AspectRatio(
      aspectRatio: 0.82,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFFF6F8F9),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: warnaBatas, width: 1.5),
        ),
        child: isi != null
            ? Text(
                isi,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.profilText,
                ),
              )
            : Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Color(0xFFA9B8C0),
                  shape: BoxShape.circle,
                ),
              ),
      ),
    );
  }
}