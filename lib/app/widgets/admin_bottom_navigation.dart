import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../routes/app_pages.dart';

class AdminBottomNavigation
    extends StatelessWidget {
  const AdminBottomNavigation({
    required this.selectedIndex,
    super.key,
  });

  final int selectedIndex;

  static const Color primary =
      Color(0xFF9678A8);

  static const Color lightPink =
      Color(0xFFFFE2E2);

  static const Color darkText =
      Color(0xFF554652);

  void _navigate(
    int index,
  ) {
    if (index == selectedIndex) {
      return;
    }

    switch (index) {
      case 0:
        Get.offAllNamed(
          Routes.ADMIN_DASHBOARD,
        );
        break;

      case 1:
        Get.offAllNamed(
          Routes.ADMIN_PRODUCTS,
        );
        break;

      case 2:
        Get.offAllNamed(
          Routes.ADMIN_ORDERS,
        );
        break;

      case 3:
        Get.offAllNamed(
          Routes.ADMIN_PROFILE,
        );
        break;
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            const BorderRadius.vertical(
          top: Radius.circular(25),
        ),
        boxShadow: [
          BoxShadow(
            color: darkText.withValues(
              alpha: 0.08,
            ),
            blurRadius: 20,
            offset: const Offset(
              0,
              -6,
            ),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: NavigationBar(
          selectedIndex: selectedIndex,
          height: 68,
          backgroundColor:
              Colors.transparent,
          indicatorColor: lightPink,
          onDestinationSelected:
              _navigate,
          destinations: const [
            NavigationDestination(
              icon: Icon(
                Icons.dashboard_outlined,
              ),
              selectedIcon: Icon(
                Icons.dashboard_rounded,
                color: primary,
              ),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(
                Icons.inventory_2_outlined,
              ),
              selectedIcon: Icon(
                Icons.inventory_2_rounded,
                color: primary,
              ),
              label: 'Produk',
            ),
            NavigationDestination(
              icon: Icon(
                Icons.receipt_long_outlined,
              ),
              selectedIcon: Icon(
                Icons.receipt_long_rounded,
                color: primary,
              ),
              label: 'Pesanan',
            ),
            NavigationDestination(
              icon: Icon(
                Icons.admin_panel_settings_outlined,
              ),
              selectedIcon: Icon(
                Icons.admin_panel_settings_rounded,
                color: primary,
              ),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}