import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../testing.dart';
import 'notifikasi.dart';
import 'status_pengguna.dart';

/// Nama route halaman autentikasi.
class AuthRoutes {
  static const daftar = '/daftar';
  static const masuk = '/masuk';
  static const lupaSandi = '/lupa-sandi';
}

/// Nama route halaman PEGAWAI. Semua route berawalan [beranda] ("/pegawai")
/// hanya bisa dibuka oleh akun berperan [Peran.pegawai]; penjagaannya ada di
/// main.dart (class RoleGuard).
class PegawaiRoutes {
  static const beranda = '/pegawai';
  static const riwayat = '/pegawai/riwayat';
  static const denda = '/pegawai/denda';
}

/// Peran (role) akun. Akun hasil pendaftaran selalu [user];
/// akun [pegawai] hanya dibuat dari data internal (lihat akun demo di bawah).
enum Peran {
  user('Pengguna'),
  pegawai('Pegawai');

  final String label;
  const Peran(this.label);

  static Peran dariNama(String? nama) =>
      Peran.values.firstWhere((p) => p.name == nama, orElse: () => Peran.user);
}

/// Satu akun pengguna.
class Akun {
  String nama;
  String email;
  String telp; // format "+62812-3456-7890"
  String sandi;
  String status; // kategori penyewa: Turis / Wisatawan, dll.
  Peran peran; // user (default) atau pegawai

  Akun({
    required this.nama,
    required this.email,
    required this.telp,
    required this.sandi,
    required this.status,
    this.peran = Peran.user,
  });

  Map<String, dynamic> toJson() => {
    'nama': nama,
    'email': email,
    'telp': telp,
    'sandi': sandi,
    'status': status,
    'peran': peran.name,
  };

  factory Akun.fromJson(Map<String, dynamic> j) => Akun(
    nama: j['nama'] as String? ?? '',
    email: j['email'] as String? ?? '',
    telp: j['telp'] as String? ?? '',
    sandi: j['sandi'] as String? ?? '',
    status: j['status'] as String? ?? '',
    peran: Peran.dariNama(j['peran'] as String?),
  );
}

/// Pengelola status login + daftar akun di perangkat (SharedPreferences).
///
/// Data akun yang sedang login disalin ke variabel global di
/// data/status_pengguna.dart (namaPengguna, emailPengguna, noHpPengguna,
/// kataSandiPengguna) supaya halaman Profil & Ubah Data Diri yang sudah ada
/// tetap bekerja tanpa diubah banyak.
class AuthService {
  AuthService._();

  // ---- Akun dummy untuk testing login ----
  // Akun USER (penyewa)
  static const emailDemo = 'sigma@email.com';
  static const sandiDemo = 'sigma123456';
  // Akun PEGAWAI (bisa membuka halaman /pegawai)
  static const emailPegawaiDemo = 'pegawai@ryokou.com';
  static const sandiPegawaiDemo = 'pegawai123';

  static const _kEmailAktif = 'ryokou_email_aktif';
  static const _kDaftarAkun = 'ryokou_daftar_akun';

  static const minSandi = 8;

  static SharedPreferences? _prefs;
  static bool _siap = false;
  static final List<Akun> _akun = [];
  static String? _emailAktif;

  static bool get sudahLogin => _emailAktif != null;

  static Akun? get akunAktif => sudahLogin ? _cari(_emailAktif!) : null;

  /// Peran akun yang sedang login (null = belum login / tamu).
  static Peran? get peranAktif => akunAktif?.peran;

  static bool get adalahPegawai => peranAktif == Peran.pegawai;

  // ---------- Validasi (dipakai semua form) ----------

  static String? validasiNama(String? v) {
    final s = v?.trim() ?? '';
    if (s.isEmpty) return 'Nama lengkap wajib diisi';
    if (s.length < 3) return 'Nama terlalu pendek';
    return null;
  }

  static String? validasiEmail(String? v) {
    final s = v?.trim() ?? '';
    if (s.isEmpty) return 'Email wajib diisi';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s)) {
      return 'Format email tidak valid (contoh: budi@gmail.com)';
    }
    return null;
  }

  /// Kata sandi minimal 8 karakter.
  static String? validasiSandi(String? v) {
    final s = v ?? '';
    if (s.isEmpty) return 'Kata sandi wajib diisi';
    if (s.length < minSandi) {
      return 'Kata sandi minimal $minSandi karakter (baru ${s.length})';
    }
    return null;
  }

  // ---------- Inisialisasi ----------

  /// Dipanggil sekali dari Splash: baca akun & status login dari perangkat.
  static Future<void> init() async {
    if (_siap) return;
    _prefs = await SharedPreferences.getInstance();

    _akun.clear();
    final raw = _prefs!.getString(_kDaftarAkun);
    if (raw != null) {
      try {
        final list = jsonDecode(raw) as List<dynamic>;
        _akun.addAll(
          list.map((e) => Akun.fromJson(e as Map<String, dynamic>)),
        );
      } catch (_) {
        _akun.clear();
      }
    }

    // Sediakan akun dummy (user + pegawai) kalau belum ada di perangkat.
    await _pastikanAkunDemo();

    final aktif = _prefs!.getString(_kEmailAktif);
    final akun = aktif == null ? null : _cari(aktif);
    if (akun != null) {
      _emailAktif = akun.email;
      _terapkan(akun);
    } else {
      _emailAktif = null;
      await _prefs!.remove(_kEmailAktif);
    }
    _siap = true;
    RyokouStateController.instance.sinkronkanStatusLogin(
      sudahLogin: sudahLogin,
      email: akunAktif?.email,
    );
    perbaruiBelumDibaca();
  }

  // ---------- Aksi ----------

  static bool emailTerdaftar(String email) => _cari(email) != null;

  /// Daftar akun baru lalu langsung login. Mengembalikan pesan error / null.
  static Future<String?> daftar({
    required String nama,
    required String status,
    required String sandi,
    required String telp, // tanpa +62, mis. "812-3456-7890"
    required String email,
  }) async {
    if (emailTerdaftar(email)) {
      return 'Email sudah terdaftar. Silakan masuk.';
    }
    final akun = Akun(
      nama: nama.trim(),
      email: email.trim(),
      telp: '+62${telp.trim()}',
      sandi: sandi,
      status: status,
    );
    _akun.add(akun);
    await _simpanDaftar();
    await _login(akun);
    return null;
  }

  /// Masuk dengan email + sandi. Mengembalikan pesan error / null.
  static Future<String?> masuk(String email, String sandi) async {
    final akun = _cari(email);
    if (akun == null) return 'Email belum terdaftar. Daftar dulu, ya.';
    if (akun.sandi != sandi) return 'Kata sandi salah. Coba lagi.';
    await _login(akun);
    return null;
  }

  /// Atur ulang sandi (lupa password) lalu langsung login.
  static Future<String?> aturUlangSandi(String email, String sandiBaru) async {
    final akun = _cari(email);
    if (akun == null) return 'Email belum terdaftar.';
    if (akun.sandi == sandiBaru) {
      return 'Kata sandi baru harus berbeda dari kata sandi sebelumnya.';
    }
    akun.sandi = sandiBaru;
    await _simpanDaftar();
    await _login(akun);
    return null;
  }

  /// Keluar akun: hapus status login di perangkat.
  static Future<void> keluar() async {
    _emailAktif = null;
    await _prefs?.remove(_kEmailAktif);
    RyokouStateController.instance.sinkronkanStatusLogin(sudahLogin: false);
    perbaruiBelumDibaca();
  }

  /// True kalau [email] sudah dipakai akun LAIN (bukan [emailSendiri]).
  static bool emailDipakaiAkunLain(String email, String emailSendiri) {
    final a = _cari(email);
    return a != null && a.email.toLowerCase() != emailSendiri.toLowerCase();
  }

  /// Simpan perubahan dari form Ubah Data Diri (nilai baru sudah ada di
  /// variabel global status_pengguna.dart).
  static Future<void> perbaruiProfil(String emailLama) async {
    final akun = _cari(emailLama);
    if (akun == null) return;
    akun.nama = namaPengguna;
    akun.email = emailPengguna;
    akun.telp = noHpPengguna;
    akun.sandi = kataSandiPengguna;
    _emailAktif = akun.email;
    await _simpanDaftar();
    await _prefs?.setString(_kEmailAktif, akun.email);
  }

  // ---------- Internal ----------

  static Future<void> _pastikanAkunDemo() async {
    final demo = <Akun>[
      Akun(
        nama: 'Sigma',
        email: emailDemo,
        telp: '+62812-3456-7890',
        sandi: sandiDemo,
        status: 'Turis / Wisatawan',
        peran: Peran.user,
      ),
      Akun(
        nama: 'Budi Pegawai',
        email: emailPegawaiDemo,
        telp: '+62813-1111-2222',
        sandi: sandiPegawaiDemo,
        status: 'Pegawai',
        peran: Peran.pegawai,
      ),
    ];
    var berubah = false;
    for (final d in demo) {
      final ada = _cari(d.email);
      if (ada == null) {
        _akun.add(d);
        berubah = true;
      } else if (ada.peran != d.peran) {
        ada.peran = d.peran; // jaga peran akun demo tetap benar
        berubah = true;
      }
    }
    if (berubah) await _simpanDaftar();
  }

  static Akun? _cari(String email) {
    final e = email.trim().toLowerCase();
    for (final a in _akun) {
      if (a.email.toLowerCase() == e) return a;
    }
    return null;
  }

  static Future<void> _login(Akun akun) async {
    _emailAktif = akun.email;
    _terapkan(akun);
    await _prefs?.setString(_kEmailAktif, akun.email);
    RyokouStateController.instance.sinkronkanStatusLogin(
      sudahLogin: true,
      email: akun.email,
    );
    perbaruiBelumDibaca();
  }

  static void _terapkan(Akun a) {
    namaPengguna = a.nama;
    emailPengguna = a.email;
    noHpPengguna = a.telp;
    kataSandiPengguna = a.sandi;
  }

  static Future<void> _simpanDaftar() async {
    await _prefs?.setString(
      _kDaftarAkun,
      jsonEncode(_akun.map((a) => a.toJson()).toList()),
    );
  }
}