import 'auth_service.dart';

// Contoh Akun
String namaPengguna = 'Sigma';
String noHpPengguna = '+62812-3456-7890';
String emailPengguna = "sigma@email.com";
String kataSandiPengguna = "sigma123456";


// true  -> kotak hijau "Sedang Menyewa <motor>" + tombol "Lihat Detail Penyewaan"
// false -> kotak abu-abu "Belum Menyewa Motor" + tombol "Sewa Sekarang!"
bool sewaMotor = false;
String motorYangDisewa = 'Vario 125'; // dipakai kalau sewaMotor = true

// Kalau ada yang true: tombol jadi merah "Anda Memiliki Denda",
// tanda seru muncul di bagian Denda, dan jumlahnya ikut bertambah.
bool dendaKeterlambatan = true;
bool dendaKerusakan = true;
bool dendaKeluarWilayah = true;

// ---- Dihitung otomatis dari variabel di atas (jangan diubah) ----
/// True hanya jika sedang login sebagai akun debug (sigma@email.com).
/// Guest (belum login) dan akun baru yang baru daftar bernilai false.
bool get adalahAkunDebugSigma =>
    AuthService.sudahLogin &&
    (AuthService.akunAktif?.email.trim().toLowerCase() ==
        AuthService.emailDemo.toLowerCase());

List<String> get daftarDenda {
  if (!adalahAkunDebugSigma) return const [];
  return [
    if (dendaKeterlambatan) 'Denda Keterlambatan',
    if (dendaKerusakan) 'Denda Kerusakan',
    if (dendaKeluarWilayah) 'Denda Keluar Wilayah',
  ];
}

int get jumlahDenda => daftarDenda.length;

bool get punyaDenda => jumlahDenda > 0;