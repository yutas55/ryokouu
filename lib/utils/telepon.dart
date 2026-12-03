import 'dart:math' as math;

import 'package:flutter/services.dart';

/// "8123456789" -> "812-3456-789" (pola 3-4-sisanya)
String formatTelp(String digit) {
  final b = StringBuffer();
  for (var i = 0; i < digit.length; i++) {
    if (i == 3 || i == 7) b.write('-');
    b.write(digit[i]);
  }
  return b.toString();
}

/// Ambil bagian nomor setelah +62 / 62 / 0 dari data akun, lalu format.
/// "+62812-3456-7890" -> "812-3456-7890"
String telpDariAkun(String nomor) {
  var d = nomor.replaceAll(RegExp(r'\D'), '');
  if (d.startsWith('62')) {
    d = d.substring(2);
  } else if (d.startsWith('0')) {
    d = d.substring(1);
  }
  if (d.length > 12) d = d.substring(0, 12);
  return formatTelp(d);
}

/// Validasi nomor telepon (tanpa +62). Mengembalikan pesan error / null.
String? validasiTelepon(String? v) {
  final telp = (v ?? '').replaceAll(RegExp(r'\D'), '');
  if (telp.isEmpty) return 'Nomor telepon wajib diisi';
  if (telp.startsWith('0')) return 'Tulis tanpa angka 0 di depan';
  if (telp.length < 8) return 'Nomor telepon minimal 8 digit';
  return null;
}

/// Otomatis menambah tanda "-" saat mengetik nomor telepon.
class FormatTelepon extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue lama,
    TextEditingValue baru,
  ) {
    var d = baru.text.replaceAll(RegExp(r'\D'), '');
    if (d.length > 12) d = d.substring(0, 12);
    final teks = formatTelp(d);

    // Jaga posisi kursor: hitung jumlah digit sebelum kursor.
    final akhir = baru.selection.end < 0
        ? baru.text.length
        : math.min(baru.selection.end, baru.text.length);
    final digitSebelumKursor = math.min(
      baru.text.substring(0, akhir).replaceAll(RegExp(r'\D'), '').length,
      d.length,
    );

    var pos = 0;
    var hitung = 0;
    while (pos < teks.length && hitung < digitSebelumKursor) {
      if (teks[pos] != '-') hitung++;
      pos++;
    }

    return TextEditingValue(
      text: teks,
      selection: TextSelection.collapsed(offset: pos),
    );
  }
}