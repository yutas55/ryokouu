import 'package:flutter/material.dart';


/// Status tema gelap global (dipantau oleh MaterialApp di main.dart).
final ValueNotifier<bool> modeGelap = ValueNotifier<bool>(false);

class AppColors {
  static const primary = Color(0xFF104652);
  static const badgeBg = Color(0xFFC8F7DC); // badge "Tersedia"
  static const badgeText = Color(0xFF1B7F4B);
  static const border = Color(0xFFD9D9D9);
  static const grey = Color(0xFF8C8C8C);

  // ---- Warna status motor (Katalog Produk) ----
  static const statusTersedia = Color(0xFF019D70); // badge & tombol Tersedia
  static const statusDisewa = Color(0xFFBC1A1D); // badge & tombol Disewa
  static const statusPerbaikan = Color(0xFFF59E0B); // badge & chip Perbaikan
  static const statusPerbaikanTombol = Color(0xFFC48417); // tombol Perbaikan
  static const chipTersedia = Color(0xFF00684A); // latar chip Tersedia
  static const chipDisewa = Color(0xFF780406); // latar chip Disewa

  // ---- Warna teks & garis kartu motor ----
  static const textTitle = Color(0xFF111827);
  static const textMuted = Color(0xFF6B7280);
  static const textFaint = Color(0xFF9CA3AF);
  static const cardBorder = Color(0xFFE5E7EB);

  // Warna halaman Setting
  static const background = Color(0xFFF2F5F4);
  static const avatarBg = Color(0xFFDCEEEA);
  static const textPrimary = Color(0xFF1B1F1E);
  static const textSecondary = Color(0xFF6B7573);
  static const hint = Color(0xFF9AA3A1);
  static const divider = Color(0xFFEEF1F0);
  static const shadow = Color(0x0A000000); // bayangan kartu (hitam 4%)

  // ---- Halaman Profil ----
  static const pageBg = Color(0xFFF9F9FA); // latar halaman
  static const cardSoft = Color(0xFFF3F4F4); // latar kartu
  static const tileGrey = Color(
    0xFFE7E8E9,
  ); // kotak "Status Sewa" (belum menyewa)
  static const tuneBg = Color(0xFFEDEEEF); // tombol ubah profil
  static const profilText = Color(0xFF1A1C1D);
  static const profilSubtext = Color(0xFF40484B);
  static const iconOnPrimary = Color(0xFFC2E9F4); // icon di bulatan hijau tua
  static const chevron = Color(0xFF002F38);
  static const csIcon = Color(0xFF34D399); // icon Customer Service
  static const logout = Color(0xFFBA1A1A); // teks "Keluar Akun"
  static const avatarGrey = Color(0xFFA5A5A5);
  static const tombolNonaktif = Color(0xFFE2E8F0); // tombol "Sedang Diperbaiki"
  static const tombolNonaktifText = Color(0xFF64748B);

  // ---- Dark Mode Palette (selaras dengan tema teal RYOKOU) ----
  static const darkPageBg = Color(0xFF0B1416);
  static const darkSurface = Color(0xFF132226);
  static const darkSurfaceSoft = Color(0xFF192D32);
  static const darkBorder = Color(0xFF233B42);
  static const darkPrimary = Color(0xFF2DD4BF);
  static const darkPrimaryBtn = Color(0xFF0F766E);
  static const darkText = Color(0xFFF1F5F9);
  static const darkSubtext = Color(0xFF94A3B8);

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color bg(BuildContext context) =>
      isDark(context) ? darkPageBg : pageBg;

  static Color surface(BuildContext context) =>
      isDark(context) ? darkSurface : Colors.white;

  static Color surfaceSoft(BuildContext context) =>
      isDark(context) ? darkSurfaceSoft : cardSoft;

  static Color line(BuildContext context) =>
      isDark(context) ? darkBorder : cardBorder;

  static Color title(BuildContext context) =>
      isDark(context) ? darkText : textTitle;

  static Color sub(BuildContext context) =>
      isDark(context) ? darkSubtext : profilSubtext;

  static Color accent(BuildContext context) =>
      isDark(context) ? darkPrimary : primary;

  static Color accentBtn(BuildContext context) =>
      isDark(context) ? darkPrimaryBtn : primary;
}