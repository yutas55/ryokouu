import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:ryokou/bahasa.dart';

import 'models/motor.dart';
import 'theme/app_colors.dart';
import 'widgets/motor_cards.dart';
import 'widgets/navbar.dart';
import 'widgets/status_filter_chip.dart';
import 'widgets/topbar.dart';

class ProdukScreen extends StatefulWidget {
  const ProdukScreen({super.key});

  @override
  State<ProdukScreen> createState() => _ProdukScreenState();
}

class _ProdukScreenState extends State<ProdukScreen> {
  static const _opsiMerek = ['Vario', 'Beat', 'Scoopy', 'CRF'];

  final _cariC = TextEditingController();

  // null = tampilkan semua motor
  StatusMotor? _filter;
  String _query = '';
  String? _merekTerpilih; // 'Vario', 'Beat', 'Scoopy', 'CRF', atau null

  @override
  void dispose() {
    _cariC.dispose();
    super.dispose();
  }

  int _hitung(StatusMotor status) =>
      _cocokPencarian(dataMotor).where((m) => m.status == status).length;

  Iterable<Motor> _cocokPencarian(Iterable<Motor> sumber) {
    final q = _query.trim().toLowerCase();
    final merek = _merekTerpilih?.toLowerCase();

    return sumber.where((m) {
      final namaLengkap = '${m.merek} ${m.model} ${m.platNo}'.toLowerCase();
      final cocokQuery = q.isEmpty || namaLengkap.contains(q);
      final cocokMerek = merek == null || namaLengkap.contains(merek);
      return cocokQuery && cocokMerek;
    });
  }

  // Klik chip = tampilkan motor dengan status itu saja.
  // Klik chip yang sama lagi = kembali menampilkan semua.
  void _pilih(StatusMotor status) {
    HapticFeedback.selectionClick();
    setState(() => _filter = _filter == status ? null : status);
  }

  void _resetPencarian() {
    HapticFeedback.selectionClick();
    _cariC.clear();
    setState(() {
      _query = '';
      _merekTerpilih = null;
      _filter = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasilCari = _cocokPencarian(dataMotor);
    final daftar = (_filter == null
            ? hasilCari
            : hasilCari.where((m) => m.status == _filter))
        .toList();

    return Scaffold(
      backgroundColor: AppColors.bg(context),
      appBar: const RyokouTopBar(title: 'KATALOG PRODUK'),
      bottomNavigationBar: const RyokouNavBar(current: NavTab.produk),
      body: Column(
        children: [
          // Search Bar + Dropdown Merek (paling atas di bawah TopBar)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
            child: _searchBar(),
          ),

          // Chip filter (bisa digeser ke samping kalau layarnya sempit)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
            child: Row(
              children: [
                for (final status in StatusMotor.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 2),
                    child: StatusFilterChip(
                      status: status,
                      count: _hitung(status),
                      selected: _filter == status,
                      onTap: () => _pilih(status),
                    ),
                  ),
              ],
            ),
          ),

          // Daftar motor (berganti dengan efek fade saat filter / pencarian berubah)
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: daftar.isEmpty
                  ? _KosongState(
                      key: const ValueKey('kosong'),
                      adaFilter: _query.isNotEmpty ||
                          _merekTerpilih != null ||
                          _filter != null,
                      onReset: _resetPencarian,
                    )
                  : GridView.builder(
                      key: ValueKey('$_filter|$_query|$_merekTerpilih'),
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                      itemCount: daftar.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            mainAxisExtent: 314, // tinggi tiap kartu
                          ),
                      itemBuilder: (_, i) => MotorGridCard(motor: daftar[i]),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _searchBar() {
    return Container(
      height: 54,
      padding: const EdgeInsets.only(left: 16, right: 8),
      decoration: BoxDecoration(
        color: AppColors.surface(context),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.line(context)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            Icons.search_rounded,
            size: 22,
            color: AppColors.sub(context),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _cariC,
              textInputAction: TextInputAction.search,
              onChanged: (v) => setState(() => _query = v),
              style: TextStyle(
                fontSize: 14,
                color: AppColors.title(context),
              ),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: tr('Cari merek, nama motor, dsb'),
                hintStyle: TextStyle(
                  fontSize: 14,
                  color: AppColors.sub(context),
                ),
              ),
            ),
          ),
          if (_query.isNotEmpty)
            IconButton(
              tooltip: tr('Hapus pencarian'),
              onPressed: () {
                _cariC.clear();
                setState(() => _query = '');
              },
              icon: Icon(
                Icons.close_rounded,
                size: 18,
                color: AppColors.sub(context),
              ),
            ),
          Container(
            width: 1,
            height: 22,
            margin: const EdgeInsets.symmetric(horizontal: 6),
            color: const Color(0xFFE5E9EC),
          ),
          PopupMenuButton<String>(
            tooltip: tr('Pilih seri motor'),
            color: AppColors.surface(context),
            elevation: 6,
            offset: const Offset(0, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: const BorderSide(color: Color(0xFFE5E9EC)),
            ),
            onSelected: (val) {
              HapticFeedback.selectionClick();
              setState(() {
                _merekTerpilih = val == 'SEMUA' ? null : val;
              });
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                value: 'SEMUA',
                child: Row(
                  children: [
                    Icon(
                      _merekTerpilih == null
                          ? Icons.check_circle_rounded
                          : Icons.apps_rounded,
                      size: 18,
                      color: _merekTerpilih == null
                          ? AppColors.primary
                          : const Color(0xFF94A3B8),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'Semua Unit',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              const PopupMenuDivider(height: 1),
              for (final m in _opsiMerek)
                PopupMenuItem<String>(
                  value: m,
                  child: Row(
                    children: [
                      Icon(
                        _merekTerpilih == m
                            ? Icons.check_circle_rounded
                            : Icons.two_wheeler_rounded,
                        size: 18,
                        color: _merekTerpilih == m
                            ? AppColors.primary
                            : const Color(0xFF94A3B8),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        m,
                        style: TextStyle(
                          fontWeight: _merekTerpilih == m
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: _merekTerpilih == m
                              ? AppColors.primary
                              : AppColors.textTitle,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
            child: Container(
              height: 38,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: _merekTerpilih != null
                    ? AppColors.primary.withAlpha(20)
                    : AppColors.surfaceSoft(context),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_merekTerpilih != null) ...[
                    Text(
                      _merekTerpilih!,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 22,
                    color: AppColors.accent(context),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KosongState extends StatelessWidget {
  final bool adaFilter;
  final VoidCallback onReset;

  const _KosongState({
    super.key,
    required this.adaFilter,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.two_wheeler, size: 48, color: AppColors.border),
          const SizedBox(height: 8),
          const Text(
            'Motor tidak ditemukan',
            style: TextStyle(fontSize: 13.5, color: AppColors.textMuted),
          ),
          if (adaFilter) ...[
            const SizedBox(height: 10),
            TextButton(
              onPressed: onReset,
              child: const Text(
                'Reset Pencarian',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}