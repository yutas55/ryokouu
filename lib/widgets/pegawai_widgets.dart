import 'package:flutter/material.dart' hide Text;
import 'package:ryokou/bahasa.dart';
import '../data/auth_service.dart';
import '../theme/pegawai_colors.dart';
import 'common_widgets.dart';

/// Badge kecil "RYOKOU STAFF"
class PegawaiBadge extends StatelessWidget {
  const PegawaiBadge({super.key});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: PegawaiColors.primary,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Text('RYOKOU STAFF',
            style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w700)),
      );
}

/// Top bar: badge + judul + ikon riwayat, denda, profil
class PegawaiTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showBack;
  const PegawaiTopBar({super.key, required this.title, this.showBack = false});

  @override
  Size get preferredSize => const Size.fromHeight(56);

  /// Tap avatar -> info akun pegawai + tombol keluar.
  Future<void> _konfirmasiKeluar(BuildContext context) async {
    final akun = AuthService.akunAktif;
    final keluar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(akun?.nama ?? 'Pegawai'),
        content: Text('${akun?.email ?? ''}\nPeran: Pegawai\n\nKeluar dari akun ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar', style: TextStyle(color: PegawaiColors.dangerFg)),
          ),
        ],
      ),
    );
    if (keluar == true && context.mounted) {
      await AuthService.keluar();
      if (!context.mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(AuthRoutes.masuk, (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 56,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                if (showBack)
                  IconButton(
                    icon: const Icon(Icons.arrow_back, size: 20),
                    onPressed: () => Navigator.maybePop(context),
                  )
                else
                  const PegawaiBadge(),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(title,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w700, color: PegawaiColors.textDark)),
                ),
                IconButton(
                  icon: const Icon(Icons.history, size: 20),
                  onPressed: () => Navigator.pushNamed(context, PegawaiRoutes.riwayat),
                ),
                IconButton(
                  icon: const Icon(Icons.gavel, size: 20),
                  onPressed: () => Navigator.pushNamed(context, PegawaiRoutes.denda),
                ),
                GestureDetector(
                  onTap: () => _konfirmasiKeluar(context),
                  child: const CircleAvatar(
                    radius: 14,
                    backgroundColor: PegawaiColors.primary,
                    child: Icon(Icons.person, size: 16, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PegawaiCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final EdgeInsets margin;
  const PegawaiCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.margin = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) => Container(
        margin: margin,
        padding: padding,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2)),
          ],
        ),
        child: child,
      );
}

/// Label status kecil (Tersedia, Disewa, Lunas, dll)
class StatusPill extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;
  const StatusPill({super.key, required this.label, required this.bg, required this.fg});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
        child: Text(label, style: TextStyle(color: fg, fontSize: 10, fontWeight: FontWeight.w600)),
      );
}

class SegmentItem {
  final String label;
  final IconData? icon;
  final int? badge;
  const SegmentItem(this.label, {this.icon, this.badge});
}

/// Tab bergaya segmented (Input Tunai | Riwayat Bayar, dst)
class SegmentTabs extends StatelessWidget {
  final List<SegmentItem> items;
  final int index;
  final ValueChanged<int> onChanged;
  const SegmentTabs({super.key, required this.items, required this.index, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: PegawaiColors.border),
      ),
      child: Row(
        children: List.generate(items.length, (i) {
          final it = items[i];
          final sel = i == index;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(i),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: sel ? PegawaiColors.field : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: sel ? PegawaiColors.border : Colors.transparent),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (it.icon != null) ...[
                      Icon(it.icon, size: 14, color: sel ? PegawaiColors.textDark : PegawaiColors.textMuted),
                      const SizedBox(width: 5),
                    ],
                    Text(it.label,
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
                            color: sel ? PegawaiColors.textDark : PegawaiColors.textMuted)),
                    if (it.badge != null) ...[
                      const SizedBox(width: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(
                            color: PegawaiColors.infoBg, borderRadius: BorderRadius.circular(10)),
                        child: Text('${it.badge}',
                            style: const TextStyle(fontSize: 9, color: PegawaiColors.infoFg)),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final double height;
  const PrimaryButton({super.key, required this.label, this.icon, this.onPressed, this.height = 44});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        height: height,
        child: ElevatedButton(
          onPressed: onPressed ?? () {},
          style: ElevatedButton.styleFrom(
            backgroundColor: PegawaiColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[Icon(icon, size: 16), const SizedBox(width: 8)],
              Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      );
}

class FieldLabel extends StatelessWidget {
  final String text;
  const FieldLabel(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6, top: 12),
        child: Text(text,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: PegawaiColors.textDark)),
      );
}

class PegawaiField extends StatelessWidget {
  final String? hint;
  final String? initialValue;
  final IconData? icon;
  final String? prefixText;
  final bool readOnly;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final int maxLines;
  const PegawaiField({
    super.key,
    this.hint,
    this.initialValue,
    this.icon,
    this.prefixText,
    this.readOnly = false,
    this.keyboardType,
    this.onChanged,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) => TextFormField(
        initialValue: initialValue,
        readOnly: readOnly,
        keyboardType: keyboardType,
        onChanged: onChanged,
        maxLines: maxLines,
        style: const TextStyle(fontSize: 13, color: PegawaiColors.textDark),
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: PegawaiColors.field,
          hintText: hint,
          hintStyle: const TextStyle(fontSize: 12, color: PegawaiColors.textMuted),
          prefixIcon: icon != null ? Icon(icon, size: 16, color: PegawaiColors.textMuted) : null,
          prefixText: prefixText,
          prefixStyle: const TextStyle(fontSize: 12, color: PegawaiColors.textMuted),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
        ),
      );
}

/// Toggle 2-3 opsi (Sama/Berbeda, Baik/Rusak, Tidak Perlu/Belum/Sudah)
class ToggleGroup extends StatelessWidget {
  final List<String> options;
  final List<IconData>? icons;
  final int selected;
  final ValueChanged<int> onChanged;
  final Color selectedColor;
  final Color selectedTextColor;
  const ToggleGroup({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.icons,
    this.selectedColor = PegawaiColors.primary,
    this.selectedTextColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) => Row(
        children: List.generate(options.length, (i) {
          final sel = i == selected;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(i),
              child: Container(
                margin: EdgeInsets.only(right: i == options.length - 1 ? 0 : 8),
                padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(
                  color: sel ? selectedColor : PegawaiColors.field,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icons != null) ...[
                      Icon(icons![i], size: 14, color: sel ? selectedTextColor : PegawaiColors.textMuted),
                      const SizedBox(width: 6),
                    ],
                    Text(options[i],
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: sel ? selectedTextColor : PegawaiColors.textMuted)),
                  ],
                ),
              ),
            ),
          );
        }),
      );
}

/// Chip pilihan (filter Semua/Tersedia, jenis denda, checklist fisik)
class ChoicePill extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback? onTap;
  final bool darkWhenSelected;
  const ChoicePill({
    super.key,
    required this.label,
    this.icon,
    this.selected = false,
    this.onTap,
    this.darkWhenSelected = true,
  });

  @override
  Widget build(BuildContext context) {
    final bg = selected
        ? (darkWhenSelected ? PegawaiColors.primary : PegawaiColors.infoBg)
        : PegawaiColors.field;
    final fg = selected
        ? (darkWhenSelected ? Colors.white : PegawaiColors.infoFg)
        : PegawaiColors.textDark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[Icon(icon, size: 13, color: fg), const SizedBox(width: 5)],
            Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: fg)),
          ],
        ),
      ),
    );
  }
}

class KeyValueRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  const KeyValueRow(this.label, this.value, {super.key, this.bold = false});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 11, color: PegawaiColors.textMuted)),
            Text(value,
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                    color: PegawaiColors.textDark)),
          ],
        ),
      );
}

class MotorThumb extends StatelessWidget {
  final double size;
  final String? image; // path asset (AppAssets.*), kosong = ikon motor
  const MotorThumb({super.key, this.size = 56, this.image});
  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        padding: image == null ? EdgeInsets.zero : const EdgeInsets.all(4),
        decoration: BoxDecoration(
            color: PegawaiColors.field, borderRadius: BorderRadius.circular(10)),
        child: image == null
            ? Icon(Icons.two_wheeler, color: PegawaiColors.textMuted, size: size * 0.5)
            : AssetImg(image!, width: size, height: size),
      );
}