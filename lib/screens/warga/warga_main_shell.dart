import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'dashboard_warga_screen.dart';
import 'dompet_digital_screen.dart';
import 'kategori_sampah_screen.dart';
import 'profil_warga_screen.dart';
import 'riwayat_warga_screen.dart';
import 'widgets/warga_bottom_nav.dart';

/// Shell navigasi utama Warga dengan 5 tab Bottom Navigation
/// (Beranda, Setor, Dompet, Riwayat, Profil).
class WargaMainShell extends StatefulWidget {
  const WargaMainShell({
    super.key,
    this.initialTab = WargaNavTab.beranda,
  });

  final WargaNavTab initialTab;

  @override
  State<WargaMainShell> createState() => _WargaMainShellState();
}

class _WargaMainShellState extends State<WargaMainShell> {
  late WargaNavTab _currentTab;

  @override
  void initState() {
    super.initState();
    _currentTab = widget.initialTab;
  }

  void _selectTab(WargaNavTab tab) {
    if (_currentTab == tab) return;
    setState(() {
      _currentTab = tab;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightSurface,
      body: IndexedStack(
        index: _currentTab.index,
        children: <Widget>[
          DashboardWargaScreen(
            showBottomNav: false,
            onSelectTab: _selectTab,
          ),
          KategoriSampahScreen(
            showBottomNav: false,
            onSelectTab: _selectTab,
          ),
          DompetDigitalScreen(
            showBottomNav: false,
            onSelectTab: _selectTab,
          ),
          RiwayatWargaScreen(
            showBottomNav: false,
            onSelectTab: _selectTab,
          ),
          ProfilWargaScreen(
            showBottomNav: false,
            onSelectTab: _selectTab,
          ),
        ],
      ),
      bottomNavigationBar: WargaBottomNav(
        activeTab: _currentTab,
        onTabSelected: _selectTab,
      ),
    );
  }
}
