import 'package:flutter/foundation.dart';

import '../models/motor.dart';
import '../testing.dart';
import 'status_pengguna.dart';

// =====================================================================
//  DATA TESTING NOTIFIKASI
//
//  Tambah / ubah notifikasi di daftar `daftarNotifikasi` di bawah.
//  Urutan tampil di halaman = urutan di daftar ini.
// =====================================================================

/// Waktu "sekarang" untuk testing (dipakai untuk "15 menit yang lalu").
/// Kalau datanya sudah asli, ganti menjadi: DateTime.now()
DateTime waktuSekarangNotifikasi = DateTime(2024, 10, 14, 12, 0);

/// Jenis notifikasi (menentukan ikon, warna, dan label kecilnya).
enum JenisNotifikasi { segeraBerakhir, unitSiap, tagihanDenda, infoWaktuSewa }

/// Apa yang terjadi saat notifikasi ditekan.
enum AksiNotifikasi { tidakAda, detailMotor, detailDenda }

/// Potongan teks isi notifikasi: biasa, tebal, atau tebal merah.
class SegmenTeks {
  final String teks;
  final bool tebal;
  final bool merah;
  const SegmenTeks(this.teks, {this.tebal = false, this.merah = false});
}

class Notifikasi {
  final JenisNotifikasi jenis;
  final DateTime waktu;
  final String judul;
  final List<SegmenTeks> isi;

  /// false = belum dibaca (ada titik di pojok kanan atas kartu).
  bool dibaca;

  final AksiNotifikasi aksi;

  /// Untuk aksi detailMotor: plat nomor motor yang dibuka.
  final String? platMotor;

  /// Untuk aksi detailMotor: paksa tampilan status (tersedia / disewa).
  final StatusMotor? statusTampil;

  Notifikasi({
    required this.jenis,
    required this.waktu,
    required this.judul,
    required this.isi,
    this.dibaca = false,
    this.aksi = AksiNotifikasi.tidakAda,
    this.platMotor,
    this.statusTampil,
  });
}

final List<Notifikasi> daftarNotifikasi = [
  Notifikasi(
    jenis: JenisNotifikasi.segeraBerakhir,
    waktu: DateTime(2024, 10, 14, 11, 45),
    judul: 'Masa Sewa Tinggal 2 Jam Lagi!',
    isi: const [
      SegmenTeks('Penyewaan motor '),
      SegmenTeks('Honda Beat Street (#RYK-9021)', tebal: true),
      SegmenTeks(' akan berakhir pada pukul '),
      SegmenTeks('14:00 WIB', tebal: true),
      SegmenTeks(
        '. Harap segera kembalikan unit ke Garasi Ryokou Suhat, Malang atau '
        'lakukan perpanjangan sebelum batas waktu habis. Pastikan indikator '
        'BBM pada posisi sesuai serah terima.',
      ),
    ],
    aksi: AksiNotifikasi.detailMotor,
    platMotor: 'N 4567 DE',
    statusTampil: StatusMotor.disewa,
  ),
  Notifikasi(
    jenis: JenisNotifikasi.unitSiap,
    waktu: DateTime(2024, 10, 14, 10, 0),
    judul: 'Motor Honda Beat Street Siap Digunakan!',
    isi: const [
      SegmenTeks(
        'Unit yang anda beri notifikasi pengingat sudah bisa disewa!',
      ),
    ],
    aksi: AksiNotifikasi.detailMotor,
    platMotor: 'N 4567 DE',
    statusTampil: StatusMotor.tersedia,
  ),
  Notifikasi(
    jenis: JenisNotifikasi.tagihanDenda,
    waktu: DateTime(2024, 10, 13, 16, 30),
    judul: 'Pemberitahuan Denda Keterlambatan',
    isi: const [
      SegmenTeks('Pengembalian unit motor '),
      SegmenTeks('Honda Beat Street', tebal: true),
      SegmenTeks(
        ' tercatat melewati batas waktu sewa selama 1 jam. Denda terhitung '
        'sebesar ',
      ),
      SegmenTeks('Rp 40.000', tebal: true, merah: true),
      SegmenTeks(' sesuai dengan ketentuan operasional RYOKOU.'),
    ],
    aksi: AksiNotifikasi.detailDenda,
  ),
  Notifikasi(
    jenis: JenisNotifikasi.infoWaktuSewa,
    waktu: DateTime(2024, 10, 14, 9, 0),
    judul: 'Pengingat Pengembalian Hari Ini',
    isi: const [
      SegmenTeks('Waktu sewa motor '),
      SegmenTeks('Honda Vario 160', tebal: true),
      SegmenTeks(
        ' tersisa 4 jam lagi. Pastikan bahan bakar saat pengembalian berada '
        'pada Bar 3 (Penuh) sesuai dengan catatan serah terima awal.',
      ),
    ],
    dibaca: true,
  ),
];

/// Daftar notifikasi aktif:
/// - Guest (belum login) atau akun baru: selalu kosong [].
/// - Akun debug (sigma@email.com): mengikuti flag boolean di DebugRyokou.
List<Notifikasi> get daftarNotifikasiAktif {
  if (!adalahAkunDebugSigma || DebugRyokou.debugPaksaGuest) return const [];
  return daftarNotifikasi.where((n) {
    return switch (n.jenis) {
      JenisNotifikasi.segeraBerakhir ||
      JenisNotifikasi.infoWaktuSewa => DebugRyokou.debugNotifSisa1Jam,
      JenisNotifikasi.unitSiap =>
        DebugRyokou.debugNotifUnitTersedia && DebugRyokou.debugUnitSelesaiSewa,
      JenisNotifikasi.tagihanDenda => DebugRyokou.debugNotifDenda,
    };
  }).toList();
}

int hitungBelumDibaca() =>
    daftarNotifikasiAktif.where((n) => !n.dibaca).length;

/// Jumlah notifikasi belum dibaca (dipantau titik merah di lonceng topbar).
final ValueNotifier<int> belumDibaca = ValueNotifier<int>(hitungBelumDibaca());

/// Panggil setiap kali status dibaca berubah supaya titik di topbar ikut.
void perbaruiBelumDibaca() => belumDibaca.value = hitungBelumDibaca();