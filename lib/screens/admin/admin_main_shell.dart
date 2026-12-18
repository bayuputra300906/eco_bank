import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'dashboard_admin_screen.dart';
import 'manajemen_warga_screen.dart';
import 'pembayaran_admin_screen.dart';
import 'profil_admin_screen.dart';
import 'setoran_admin_screen.dart';
import 'widgets/admin_bottom_nav.dart';

/// Shell navigasi utama Admin dengan 5 tab Bottom Navigation
/// (Dashboard, Setoran, Pembayaran, Warga, Profil).
class AdminMainShell extends StatefulWidget {
  const AdminMainShell({
    super.key,
    this.initialTab = AdminNavTab.dashboard,
  });

  final AdminNavTab initialTab;

  @override
  State<AdminMainShell> createState() => _AdminMainShellState();
}

class _AdminMainShellState extends State<AdminMainShell> {
  late AdminNavTab _currentTab;

  @override
  void initState() {
    super.initState();
    _currentTab = widget.initialTab;
  }

  void _selectTab(AdminNavTab tab) {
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
          DashboardAdminScreen(
            showBottomNav: false,
            onSelectTab: _selectTab,
          ),
          SetoranAdminScreen(
            showBottomNav: false,
            onSelectTab: _selectTab,
          ),
          PembayaranAdminScreen(
            showBottomNav: false,
            onSelectTab: _selectTab,
          ),
          ManajemenWargaScreen(
            showBottomNav: false,
            onSelectTab: _selectTab,
          ),
          ProfilAdminScreen(
            showBottomNav: false,
            onSelectTab: _selectTab,
          ),
        ],
      ),
      bottomNavigationBar: AdminBottomNav(
        activeTab: _currentTab,
        onTabSelected: _selectTab,
      ),
    );
  }
}
