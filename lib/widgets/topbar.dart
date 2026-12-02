import 'package:flutter/material.dart' hide Text;
import 'package:ryokou/bahasa.dart';

import '../data/notifikasi.dart';
import '../notifikasi_screen.dart';
import '../theme/app_assets.dart';
import '../theme/app_colors.dart';
import 'common_widgets.dart';
import 'navbar.dart';

class RyokouTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  const RyokouTopBar({super.key, required this.title});

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final sedangDiSetting =
        ModalRoute.of(context)?.settings.name == NavTab.profil.route;

    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      toolbarHeight: 64,
      titleSpacing: 16,
      shape: const Border(
        bottom: BorderSide(color: AppColors.border, width: 0.5),
      ),
      title: Row(
        children: [
          const AssetImg(
            AppAssets.logo,
            width: 34,
            height: 34,
            fallbackIcon: Icons.circle,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
      actions: [
        // Lonceng notifikasi -> halaman Notifikasi
        const _TombolNotifikasi(),
        Padding(
          padding: const EdgeInsets.only(left: 4, right: 16),
          child: GestureDetector(
            // Tap avatar -> buka halaman Setting (kalau belum di sana)
            onTap: sedangDiSetting
                ? null
                : () =>
                      Navigator.of(context)
                          .pushReplacementNamed(NavTab.profil.route),
            child: Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person_outline_rounded,
                size: 20,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Ikon lonceng + titik merah kalau masih ada notifikasi belum dibaca.
class _TombolNotifikasi extends StatelessWidget {
  const _TombolNotifikasi();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: belumDibaca,
      builder: (context, jumlah, _) {
        return IconButton(
          tooltip: tr('Notifikasi'),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const NotifikasiScreen()),
          ),
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(
                Icons.notifications_none_rounded,
                size: 26,
                color: AppColors.profilText,
              ),
              if (jumlah > 0)
                Positioned(
                  right: 1,
                  top: 1,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE11D48),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}