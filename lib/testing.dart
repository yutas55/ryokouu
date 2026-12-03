import 'package:flutter/material.dart';

// =====================================================================
//  1. KONFIGURASI DEBUG TERPUSAT (UBAH NILAI BOOLEAN DI SINI SAJA)
// =====================================================================

class DebugRyokou {
  DebugRyokou._();

  // ---- Simulasi Status Login & Akun User ----
  /// Ubah ke `true` untuk simulasi Guest Mode (belum login).
  /// Jika `true`, Riwayat, Denda, dan Notifikasi otomatis kosong.
  static bool debugBelumLogin = false;

  /// Helper kebalikan dari [debugBelumLogin] agar mudah dibaca.
  static bool get isLoggedIn => !debugBelumLogin;

  /// Email user yang sedang diuji (untuk sinkronisasi data per akun).
  static String debugEmailUserAktif = 'sigma@email.com';

  // ---- Kontrol 4 Jenis Notifikasi (Boolean + Kode Debug Unik) ----

  /// [DBG-NTF-01] Notifikasi 1: Pengingat Sisa Waktu Sewa.
  /// - Jika [debugSisaJamSewa] <= 1 -> muncul notif "Masa Sewa Tinggal 1 Jam Lagi!"
  /// - Jika [debugSisaJamSewa] == 4 -> muncul notif "Pengingat Pengembalian Hari Ini" (1x saja)
  static bool debugNotifSisa1Jam = true;
  static int debugSisaJamSewa = 1; // ubah ke 4 untuk tes notif pengingat 4 jam
  static bool debugNotifSisa4JamSudahMuncul = false;

  /// [DBG-NTF-02] Notifikasi 2: Penunggu Unit & Masa Sewa Selesai.
  /// Aktif saat user menandai "beri notifikasi" pada motor yang sedang disewa,
  /// lalu masa sewa unit tersebut selesai.
  static bool debugNotifUnitTersedia = true;
  static bool debugUnitSelesaiSewa = true;
  static String debugNamaMotorTunggu = 'Honda Beat Street';
  static String debugPlatMotorTunggu = 'N 4821 EC';

  /// [DBG-NTF-03] Notifikasi 3: Denda Pegawai <-> User.
  /// Sinkron dengan 3 jenis denda: keterlambatan, kerusakan, keluarWilayah.
  static bool debugNotifDenda = true;
  static JenisDenda debugJenisDendaAktif = JenisDenda.keterlambatan;

  /// [DBG-NTF-04] Notifikasi 4: Status Pemesanan / Pembayaran.
  static bool debugNotifTransaksi = true;

  /// Tampilkan badge kode debug kecil di kartu notifikasi saat testing.
  static bool tampilkanKodeDebug = true;
}

// =====================================================================
//  2. MODEL DATA & KODE UNIK NOTIFIKASI / DENDA / RIWAYAT
// =====================================================================

enum JenisNotifikasiRyokou {
  sisaWaktuSewa, // Kode: DBG-NTF-01
  unitTersedia, // Kode: DBG-NTF-02
  denda, // Kode: DBG-NTF-03
  statusTransaksi, // Kode: DBG-NTF-04
}

enum JenisDenda { keterlambatan, kerusakan, keluarWilayah }

extension JenisDendaInfo on JenisDenda {
  String get label => switch (this) {
    JenisDenda.keterlambatan => 'Denda Keterlambatan',
    JenisDenda.kerusakan => 'Denda Kerusakan',
    JenisDenda.keluarWilayah => 'Denda Keluar Wilayah',
  };

  String get tagKartu => switch (this) {
    JenisDenda.keterlambatan => 'DENDA\nTERLAMBAT',
    JenisDenda.kerusakan => 'DENDA\nKERUSAKAN',
    JenisDenda.keluarWilayah => 'DENDA\nWILAYAH',
  };
}

class ItemNotifikasiRyokou {
  final String kodeDebug;
  final JenisNotifikasiRyokou jenis;
  final String tag;
  final String judul;
  final String isi;
  final String waktuLabel;
  final bool dibaca;
  final String? idReferensi; // mis. idDenda atau plat motor

  const ItemNotifikasiRyokou({
    required this.kodeDebug,
    required this.jenis,
    required this.tag,
    required this.judul,
    required this.isi,
    required this.waktuLabel,
    this.dibaca = false,
    this.idReferensi,
  });
}

class DataDenda {
  final String idDenda; // ID unik yang sama di sisi Pegawai & User
  final String emailUser;
  final String namaMotor;
  final JenisDenda jenis;
  final int nominal;
  final String keterangan;
  final DateTime tanggal;
  bool lunas;
  String? metodeBayar;

  DataDenda({
    required this.idDenda,
    required this.emailUser,
    required this.namaMotor,
    required this.jenis,
    required this.nominal,
    required this.keterangan,
    required this.tanggal,
    this.lunas = false,
    this.metodeBayar,
  });
}

class DataRiwayatPemesanan {
  final String idPemesanan;
  final String emailUser;
  final String namaMotor;
  final String platNomor;
  final int durasiHari;
  final int totalHarga;
  final String status; // mis. 'Sewa Selesai', 'Sedang Berjalan'
  final DateTime tanggal;

  const DataRiwayatPemesanan({
    required this.idPemesanan,
    required this.emailUser,
    required this.namaMotor,
    required this.platNomor,
    required this.durasiHari,
    required this.totalHarga,
    required this.status,
    required this.tanggal,
  });
}

class DataRiwayatPembayaran {
  final String idPembayaran;
  final String emailUser;
  final bool adalahDenda;
  final JenisDenda? jenisDenda;
  final String? idDenda; // terhubung dengan DataDenda.idDenda
  final String judul;
  final String subjudul;
  final String namaUnit;
  final String metode;
  final int nominal;
  final DateTime tanggal;

  const DataRiwayatPembayaran({
    required this.idPembayaran,
    required this.emailUser,
    required this.adalahDenda,
    required this.judul,
    required this.subjudul,
    required this.namaUnit,
    required this.metode,
    required this.nominal,
    required this.tanggal,
    this.jenisDenda,
    this.idDenda,
  });
}

// =====================================================================
//  3. CONTROLLER TERPUSAT (SINKRONISASI PEGAWAI <-> USER & GUEST MODE)
// =====================================================================

class RyokouStateController extends ChangeNotifier {
  RyokouStateController._();
  static final RyokouStateController instance = RyokouStateController._();

  /// Daftar plat motor yang ditunggu user (fitur "Beri Notifikasi jika tersedia").
  final Map<String, String> _unitDitunggu = {
    DebugRyokou.debugPlatMotorTunggu: DebugRyokou.debugNamaMotorTunggu,
  };

  /// Data denda tersinkronisasi antara Pegawai dan User lewat [idDenda].
  final List<DataDenda> _daftarDenda = [
    DataDenda(
      idDenda: 'DND-20241015-001',
      emailUser: 'sigma@email.com',
      namaMotor: 'Honda Beat Street',
      jenis: JenisDenda.kerusakan,
      nominal: 150000,
      keterangan: 'Klaim: spion kanan retak & baret pada body',
      tanggal: DateTime(2024, 10, 15),
      lunas: true,
      metodeBayar: 'TRANSFER',
    ),
    DataDenda(
      idDenda: 'DND-20241014-002',
      emailUser: 'sigma@email.com',
      namaMotor: 'Honda Beat Street',
      jenis: JenisDenda.keterlambatan,
      nominal: 40000,
      keterangan: 'Melewati batas waktu sewa selama 1 jam',
      tanggal: DateTime(2024, 10, 14),
      lunas: false,
    ),
  ];

  final List<DataRiwayatPemesanan> _riwayatPemesanan = [
    DataRiwayatPemesanan(
      idPemesanan: 'ORD-20241012-001',
      emailUser: 'sigma@email.com',
      namaMotor: 'Honda Beat Street',
      platNomor: 'N 4821 EC',
      durasiHari: 1,
      totalHarga: 90000,
      status: 'Sewa Selesai',
      tanggal: DateTime(2024, 10, 12),
    ),
  ];

  final List<DataRiwayatPembayaran> _riwayatPembayaran = [
    DataRiwayatPembayaran(
      idPembayaran: 'PAY-20241015-001',
      emailUser: 'sigma@email.com',
      adalahDenda: true,
      jenisDenda: JenisDenda.kerusakan,
      idDenda: 'DND-20241015-001',
      judul: 'Kerusakan Spare Part',
      subjudul: 'Klaim: spion kanan retak & baret pada body',
      namaUnit: 'Honda Beat Street',
      metode: 'TRANSFER',
      nominal: 150000,
      tanggal: DateTime(2024, 10, 15),
    ),
    DataRiwayatPembayaran(
      idPembayaran: 'PAY-20241012-001',
      emailUser: 'sigma@email.com',
      adalahDenda: false,
      judul: 'Pembayaran Sewa Motor',
      subjudul: 'Honda Beat Street • 1 Hari',
      namaUnit: 'Honda Beat Street',
      metode: 'QRIS',
      nominal: 90000,
      tanggal: DateTime(2024, 10, 12),
    ),
  ];

  // ---------- Pengingat Unit Tunggu ----------

  bool sedangMenungguUnit(String plat) =>
      DebugRyokou.isLoggedIn && _unitDitunggu.containsKey(plat);

  void toggleTungguUnit(String plat, String namaMotor) {
    if (!DebugRyokou.isLoggedIn) return;
    if (_unitDitunggu.containsKey(plat)) {
      _unitDitunggu.remove(plat);
    } else {
      _unitDitunggu[plat] = namaMotor;
    }
    notifyListeners();
  }

  // ---------- Sinkronisasi Denda Pegawai <-> User ----------

  /// Dipanggil dari sisi Pegawai saat mencatat denda baru untuk user tertentu.
  /// Otomatis masuk ke daftar denda user dan memicu Notifikasi 3.
  void pegawaiCatatDenda({
    required String idDenda,
    required String emailUser,
    required String namaMotor,
    required JenisDenda jenis,
    required int nominal,
    required String keterangan,
  }) {
    _daftarDenda.removeWhere((d) => d.idDenda == idDenda);
    _daftarDenda.insert(
      0,
      DataDenda(
        idDenda: idDenda,
        emailUser: emailUser.trim().toLowerCase(),
        namaMotor: namaMotor,
        jenis: jenis,
        nominal: nominal,
        keterangan: keterangan,
        tanggal: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  /// Dipanggil saat user membayar denda; status lunas & Riwayat Pembayaran
  /// otomatis tersinkronisasi lewat [idDenda].
  void userBayarDenda(String idDenda, String metode) {
    if (!DebugRyokou.isLoggedIn) return;
    final idx = _daftarDenda.indexWhere((d) => d.idDenda == idDenda);
    if (idx == -1) return;
    final d = _daftarDenda[idx];
    d.lunas = true;
    d.metodeBayar = metode;

    _riwayatPembayaran.insert(
      0,
      DataRiwayatPembayaran(
        idPembayaran: 'PAY-${DateTime.now().millisecondsSinceEpoch}',
        emailUser: d.emailUser,
        adalahDenda: true,
        jenisDenda: d.jenis,
        idDenda: d.idDenda,
        judul: d.jenis.label,
        subjudul: d.keterangan,
        namaUnit: d.namaMotor,
        metode: metode,
        nominal: d.nominal,
        tanggal: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  // ---------- Getter Terfilter Akun & Guest Mode ----------

  String get _emailAktif => DebugRyokou.debugEmailUserAktif.trim().toLowerCase();

  List<DataDenda> ambilDendaUser() {
    if (!DebugRyokou.isLoggedIn) return const [];
    return _daftarDenda
        .where((d) => d.emailUser.toLowerCase() == _emailAktif)
        .toList();
  }

  /// Bagian Riwayat 1: Riwayat Pemesanan (kosong saat belum login).
  List<DataRiwayatPemesanan> ambilRiwayatPemesanan() {
    if (!DebugRyokou.isLoggedIn) return const [];
    return _riwayatPemesanan
        .where((r) => r.emailUser.toLowerCase() == _emailAktif)
        .toList();
  }

  /// Bagian Riwayat 2: Riwayat Pembayaran termasuk denda (kosong saat belum login).
  List<DataRiwayatPembayaran> ambilRiwayatPembayaran() {
    if (!DebugRyokou.isLoggedIn) return const [];
    return _riwayatPembayaran
        .where((r) => r.emailUser.toLowerCase() == _emailAktif)
        .toList();
  }

  /// Menghasilkan daftar notifikasi sesuai 4 flag boolean di [DebugRyokou].
  /// Mengembalikan list kosong jika belum login (Guest Mode).
  List<ItemNotifikasiRyokou> ambilNotifikasiUser() {
    if (!DebugRyokou.isLoggedIn) return const [];

    final hasil = <ItemNotifikasiRyokou>[];

    // 1. Notifikasi 1: Pengingat Sisa Waktu Sewa (1 jam vs 4 jam sekali muncul)
    if (DebugRyokou.debugNotifSisa1Jam) {
      if (DebugRyokou.debugSisaJamSewa <= 1) {
        hasil.add(
          const ItemNotifikasiRyokou(
            kodeDebug: 'DBG-NTF-01',
            jenis: JenisNotifikasiRyokou.sisaWaktuSewa,
            tag: 'Segera Berakhir',
            judul: 'Masa Sewa Tinggal 1 Jam Lagi!',
            isi:
                'Penyewaan motor Honda Beat Street akan berakhir pada pukul '
                '14:00 WIB. Harap segera kembalikan ke Lokasi yang sudah dijanjikan.',
            waktuLabel: '15 menit yang lalu',
          ),
        );
      } else if (DebugRyokou.debugSisaJamSewa == 4 &&
          !DebugRyokou.debugNotifSisa4JamSudahMuncul) {
        hasil.add(
          const ItemNotifikasiRyokou(
            kodeDebug: 'DBG-NTF-01B',
            jenis: JenisNotifikasiRyokou.sisaWaktuSewa,
            tag: 'Info Waktu Sewa',
            judul: 'Pengingat Pengembalian Hari Ini',
            isi:
                'Waktu sewa motor Honda Vario 160 tersisa 4 jam lagi. Pastikan '
                'bahan bakar saat pengembalian berada pada Bar 3 (Penuh) sesuai '
                'dengan catatan serah terima awal.',
            waktuLabel: '09:00 WIB',
            dibaca: true,
          ),
        );
      }
    }

    // 2. Notifikasi 2: Penunggu Unit & Masa Sewa Selesai
    if (DebugRyokou.debugNotifUnitTersedia &&
        DebugRyokou.debugUnitSelesaiSewa &&
        _unitDitunggu.isNotEmpty) {
      for (final entry in _unitDitunggu.entries) {
        hasil.add(
          ItemNotifikasiRyokou(
            kodeDebug: 'DBG-NTF-02',
            jenis: JenisNotifikasiRyokou.unitTersedia,
            tag: 'Unit Siap',
            judul: 'Motor ${entry.value} Siap Digunakan!',
            isi: 'Unit yang anda beri notifikasi pengingat sudah bisa disewa!',
            waktuLabel: '2 jam yang lalu',
            idReferensi: entry.key,
          ),
        );
      }
    }

    // 3. Notifikasi 3: Denda Pegawai <-> User (sinkron berdasarkan ID Denda)
    if (DebugRyokou.debugNotifDenda) {
      final dendaAktif = ambilDendaUser().where((d) => !d.lunas).toList();
      if (dendaAktif.isNotEmpty) {
        for (final d in dendaAktif) {
          hasil.add(
            ItemNotifikasiRyokou(
              kodeDebug: 'DBG-NTF-03',
              jenis: JenisNotifikasiRyokou.denda,
              tag: 'Tagihan Denda',
              judul: 'Pemberitahuan ${d.jenis.label}',
              isi:
                  'Pengembalian unit motor ${d.namaMotor} (${d.idDenda}): '
                  '${d.keterangan}. Denda terhitung sebesar ${_rupiah(d.nominal)} '
                  'sesuai dengan ketentuan operasional RYOKOU.',
              waktuLabel: 'Kemarin, 16:30 WIB',
              idReferensi: d.idDenda,
            ),
          );
        }
      } else {
        // Fallback simulasi 3 jenis denda dari flag debugJenisDendaAktif
        final jenis = DebugRyokou.debugJenisDendaAktif;
        final nominalSim = switch (jenis) {
          JenisDenda.keterlambatan => 40000,
          JenisDenda.kerusakan => 150000,
          JenisDenda.keluarWilayah => 300000,
        };
        hasil.add(
          ItemNotifikasiRyokou(
            kodeDebug: 'DBG-NTF-03',
            jenis: JenisNotifikasiRyokou.denda,
            tag: 'Tagihan Denda',
            judul: 'Pemberitahuan ${jenis.label}',
            isi:
                'Unit motor Honda Beat Street tercatat terkena ${jenis.label.toLowerCase()}. '
                'Denda terhitung sebesar ${_rupiah(nominalSim)} sesuai ketentuan operasional RYOKOU.',
            waktuLabel: 'Kemarin, 16:30 WIB',
          ),
        );
      }
    }

    // 4. Notifikasi 4: Status Pemesanan / Pembayaran
    if (DebugRyokou.debugNotifTransaksi) {
      hasil.add(
        const ItemNotifikasiRyokou(
          kodeDebug: 'DBG-NTF-04',
          jenis: JenisNotifikasiRyokou.statusTransaksi,
          tag: 'Status Pemesanan',
          judul: 'Pembayaran Sewa Berhasil Dikonfirmasi',
          isi:
              'Pemesanan Honda Beat Street (1 Hari) telah lunas. Unit siap '
              'diambil sesuai jadwal pertemuan.',
          waktuLabel: 'Hari ini, 10:15 WIB',
          dibaca: true,
        ),
      );
    }

    return hasil;
  }

  /// Panggil untuk menandai notif 4 jam sudah muncul agar hanya tampil 1x.
  void tandaiNotif4JamSudahMuncul() {
    DebugRyokou.debugNotifSisa4JamSudahMuncul = true;
    notifyListeners();
  }
}

// =====================================================================
//  4. KOMPONEN UI (GUEST MODE, NOTIFIKASI, RIWAYAT 2 BAGIAN, DENDA)
// =====================================================================

class _WarnaRyokou {
  static const primary = Color(0xFF06414B);
  static const teksUtama = Color(0xFF1A1C1D);
  static const teksAbu = Color(0xFF40484B);
  static const merah = Color(0xFFBA1A1A);
  static const garis = Color(0xFFE5E7EB);
}

String _rupiah(int nominal) {
  final s = nominal.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return 'Rp $buf';
}

/// Empty state rapi saat user belum login (Guest Mode).
class GuestEmptyState extends StatelessWidget {
  final IconData ikon;
  final String judul;
  final String pesan;
  final VoidCallback? onMasuk;

  const GuestEmptyState({
    super.key,
    required this.ikon,
    required this.judul,
    required this.pesan,
    this.onMasuk,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 34,
              backgroundColor: const Color(0xFFE3F3F8),
              child: Icon(ikon, size: 32, color: _WarnaRyokou.primary),
            ),
            const SizedBox(height: 16),
            Text(
              judul,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: _WarnaRyokou.teksUtama,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              pesan,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13.5,
                height: 1.5,
                color: _WarnaRyokou.teksAbu,
              ),
            ),
            if (onMasuk != null) ...[
              const SizedBox(height: 18),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: _WarnaRyokou.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: onMasuk,
                child: const Text('Masuk ke Akun'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Bagian Daftar Notifikasi (kosong jika belum login).
class NotifikasiListSection extends StatelessWidget {
  final VoidCallback? onMasuk;
  const NotifikasiListSection({super.key, this.onMasuk});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: RyokouStateController.instance,
      builder: (context, _) {
        if (!DebugRyokou.isLoggedIn) {
          return GuestEmptyState(
            ikon: Icons.notifications_off_outlined,
            judul: 'Belum Ada Notifikasi',
            pesan: 'Masuk terlebih dahulu untuk melihat notifikasi penyewaan, unit siap, dan denda.',
            onMasuk: onMasuk,
          );
        }

        final items = RyokouStateController.instance.ambilNotifikasiUser();
        if (items.isEmpty) {
          return const GuestEmptyState(
            ikon: Icons.notifications_none_rounded,
            judul: 'Tidak Ada Notifikasi',
            pesan: 'Semua notifikasi terbaru akan tampil di sini.',
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, i) => _KartuNotifikasi(item: items[i]),
        );
      },
    );
  }
}

class _KartuNotifikasi extends StatelessWidget {
  final ItemNotifikasiRyokou item;
  const _KartuNotifikasi({required this.item});

  @override
  Widget build(BuildContext context) {
    final (ikon, bgIkon, warnaIkon, bgTag, warnaTag) = switch (item.jenis) {
      JenisNotifikasiRyokou.sisaWaktuSewa => (
        Icons.hourglass_bottom_rounded,
        const Color(0xFFFFE0CC),
        const Color(0xFF5B2E0A),
        const Color(0xFFFFD9B8),
        const Color(0xFF8A4B14),
      ),
      JenisNotifikasiRyokou.unitTersedia => (
        Icons.two_wheeler_rounded,
        const Color(0xFFC2E9F4),
        _WarnaRyokou.primary,
        const Color(0xFFC2E9F4),
        _WarnaRyokou.primary,
      ),
      JenisNotifikasiRyokou.denda => (
        Icons.warning_amber_rounded,
        const Color(0xFFFFDAD6),
        _WarnaRyokou.merah,
        const Color(0xFFFFD9D6),
        const Color(0xFF8E1114),
      ),
      JenisNotifikasiRyokou.statusTransaksi => (
        Icons.receipt_long_rounded,
        const Color(0xFFE3F8EF),
        const Color(0xFF0F766E),
        const Color(0xFFE3F8EF),
        const Color(0xFF0F766E),
      ),
    };

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _WarnaRyokou.garis),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: bgIkon,
            child: Icon(ikon, color: warnaIkon, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: bgTag,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        item.tag,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: warnaTag,
                        ),
                      ),
                    ),
                    if (DebugRyokou.tampilkanKodeDebug) ...[
                      const SizedBox(width: 6),
                      Text(
                        '[${item.kodeDebug}]',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                    const Spacer(),
                    Text(
                      item.waktuLabel,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  item.judul,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: item.jenis == JenisNotifikasiRyokou.denda
                        ? _WarnaRyokou.merah
                        : _WarnaRyokou.teksUtama,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.isi,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.45,
                    color: _WarnaRyokou.teksAbu,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Bagian Riwayat yang dibatasi hanya 2 bagian:
/// 1) Riwayat Pemesanan  2) Riwayat Pembayaran (termasuk denda).
class RiwayatDuaBagianSection extends StatefulWidget {
  final VoidCallback? onMasuk;
  const RiwayatDuaBagianSection({super.key, this.onMasuk});

  @override
  State<RiwayatDuaBagianSection> createState() => _RiwayatDuaBagianSectionState();
}

class _RiwayatDuaBagianSectionState extends State<RiwayatDuaBagianSection> {
  int _bagian = 0; // 0 = Riwayat Pemesanan, 1 = Riwayat Pembayaran

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: RyokouStateController.instance,
      builder: (context, _) {
        if (!DebugRyokou.isLoggedIn) {
          return GuestEmptyState(
            ikon: Icons.history_toggle_off_rounded,
            judul: 'Riwayat Kosong',
            pesan: 'Masuk ke akun terlebih dahulu untuk melihat Riwayat Pemesanan dan Riwayat Pembayaran.',
            onMasuk: widget.onMasuk,
          );
        }

        final pemesanan = RyokouStateController.instance.ambilRiwayatPemesanan();
        final pembayaran = RyokouStateController.instance.ambilRiwayatPembayaran();

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: _TombolBagian(
                      label: 'Riwayat Pemesanan',
                      aktif: _bagian == 0,
                      onTap: () => setState(() => _bagian = 0),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _TombolBagian(
                      label: 'Riwayat Pembayaran',
                      aktif: _bagian == 1,
                      onTap: () => setState(() => _bagian = 1),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _bagian == 0
                  ? _listPemesanan(pemesanan)
                  : _listPembayaran(pembayaran),
            ),
          ],
        );
      },
    );
  }

  Widget _listPemesanan(List<DataRiwayatPemesanan> data) {
    if (data.isEmpty) {
      return const GuestEmptyState(
        ikon: Icons.two_wheeler_outlined,
        judul: 'Belum Ada Riwayat Pemesanan',
        pesan: 'Riwayat penyewaan motor kamu akan tampil di sini.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: data.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) {
        final r = data[i];
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _WarnaRyokou.garis),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Penyewaan - ${r.namaMotor}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: _WarnaRyokou.teksUtama,
                    ),
                  ),
                  Text(
                    _rupiah(r.totalHarga),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: _WarnaRyokou.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Plat ${r.platNomor} • Durasi: ${r.durasiHari} Hari • ${r.status}',
                style: const TextStyle(fontSize: 13, color: _WarnaRyokou.teksAbu),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _listPembayaran(List<DataRiwayatPembayaran> data) {
    if (data.isEmpty) {
      return const GuestEmptyState(
        ikon: Icons.receipt_long_outlined,
        judul: 'Belum Ada Riwayat Pembayaran',
        pesan: 'Semua pembayaran sewa dan denda akan tampil di sini.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: data.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, i) {
        final p = data[i];
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: p.adalahDenda ? const Color(0xFFFFD9D6) : _WarnaRyokou.garis,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      p.adalahDenda ? 'Pembayaran - Denda' : p.judul,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: _WarnaRyokou.teksUtama,
                      ),
                    ),
                  ),
                  Text(
                    _rupiah(p.nominal),
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: p.adalahDenda
                          ? _WarnaRyokou.merah
                          : _WarnaRyokou.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${p.subjudul}\nLunas (${p.metode}) • Unit: ${p.namaUnit}',
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  color: _WarnaRyokou.teksAbu,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TombolBagian extends StatelessWidget {
  final String label;
  final bool aktif;
  final VoidCallback onTap;

  const _TombolBagian({
    required this.label,
    required this.aktif,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: aktif ? _WarnaRyokou.primary : const Color(0xFFF3F4F6),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: aktif ? Colors.white : _WarnaRyokou.teksAbu,
            ),
          ),
        ),
      ),
    );
  }
}