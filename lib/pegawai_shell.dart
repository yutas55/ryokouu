import 'package:flutter/material.dart';
import 'theme/pegawai_colors.dart';
import 'pegawai_beranda_screen.dart';
import 'pegawai_info_penyewaan_screen.dart';
import 'pegawai_pembayaran_screen.dart';
import 'pegawai_pengembalian_screen.dart';

/// Kerangka utama dengan bottom navigation: Beranda, Sewa, Bayar, Kembali
class PegawaiShell extends StatefulWidget {
  const PegawaiShell({super.key});
  @override
  State<PegawaiShell> createState() => _PegawaiShellState();
}

class _PegawaiShellState extends State<PegawaiShell> {
  int _index = 0;

  static const _pages = <Widget>[
    PegawaiBerandaScreen(),
    PegawaiInfoPenyewaanScreen(),
    PegawaiPembayaranScreen(),
    PegawaiPengembalianScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: PegawaiColors.primary,
        unselectedItemColor: PegawaiColors.textMuted,
        selectedFontSize: 10,
        unselectedFontSize: 10,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Beranda'),
          BottomNavigationBarItem(icon: Icon(Icons.two_wheeler), label: 'Sewa'),
          BottomNavigationBarItem(icon: Icon(Icons.payments_outlined), activeIcon: Icon(Icons.payments), label: 'Bayar'),
          BottomNavigationBarItem(icon: Icon(Icons.assignment_return_outlined), activeIcon: Icon(Icons.assignment_return), label: 'Kembali'),
        ],
      ),
    );
  }
}