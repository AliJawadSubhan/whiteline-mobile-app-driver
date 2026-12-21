import 'package:customerapp/core/providers/dashboard_provider.dart';
import 'package:customerapp/screens/help_support_screen.dart';
import 'package:customerapp/screens/home/widgets/logout_confirmation_bottomsheet.dart';
import 'package:customerapp/screens/profile/profile_screen.dart';
import 'package:customerapp/screens/ride_history/ride_history_screen.dart';
import 'package:customerapp/screens/settings_screen.dart';
import 'package:customerapp/screens/verified_chauffeur_screens/earnings_screen.dart';
import 'package:customerapp/screens/view_all_rides/view_all_rides_screen.dart';
import 'package:customerapp/utils/app_theme.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AppDrawer extends StatelessWidget {
  final String userName;
  final String? userAvatar;

  const AppDrawer({super.key, required this.userName, this.userAvatar});

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardProvider>(
      builder: (context, dashboardProvider, child) {
        final isOnline = dashboardProvider.isOnline;
        final isMarketplace = dashboardProvider.isMarketplaceDriver;

        return Drawer(
          width: MediaQuery.of(context).size.width * 0.75,
          backgroundColor: Colors.white,
          child: SafeArea(
            child: Column(
              children: [
                _buildHeader(context),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildUserProfile(context, isOnline),
                        const SizedBox(height: 8),

                        _buildNavItem(
                          icon: "assets/icons/home.png",
                          label: 'home'.tr(),
                          isActive: true,
                          onTap: () => Navigator.pop(context),
                        ),
                        _buildNavItem(
                          icon: "assets/icons/history.png",
                          label: 'ride_history'.tr(),
                          isActive: false,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (builder) => const RideHistoryScreen(),
                              ),
                            );
                          },
                        ),
                        _buildNavItem(
                          icon: "assets/icons/briefcase_2.png",
                          label: 'view_all_rides'.tr(),
                          isActive: false,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (builder) => ViewAllRidesScreen(),
                              ),
                            );
                          },
                        ),
                        if (isMarketplace)
                          _buildNavItem(
                            icon: "assets/icons/cash.png",
                            label: 'earnings'.tr(),
                            isActive: false,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (builder) => const EarningsScreen(),
                                ),
                              );
                            },
                          ),
                        _buildNavItem(
                          icon: "assets/icons/profile.png",
                          label: 'profile'.tr(),
                          isActive: false,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (builder) => const ProfileScreen(),
                              ),
                            );
                          },
                        ),
                        _buildNavItem(
                          icon: "assets/icons/support.png",
                          label: 'support'.tr(),
                          isActive: false,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const HelpSupportScreen(),
                              ),
                            );
                          },
                        ),
                        _buildNavItem(
                          icon: "assets/icons/settings.png",
                          label: 'settings'.tr(),
                          isActive: false,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (builder) => const SettingsScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Image.asset('assets/images/logo_horizontal_driver.png', height: 26),
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const Icon(Icons.close, color: Color(0xFF5E5E5E), size: 24),
          ),
        ],
      ),
    );
  }

  Widget _buildUserProfile(BuildContext context, bool isOnline) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (builder) => const ProfileScreen()),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Stack(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppTheme.fillColor,
                    shape: BoxShape.circle,
                    image: DecorationImage(
                      image: userAvatar != null
                          ? NetworkImage(userAvatar!) as ImageProvider
                          : const AssetImage("assets/images/driver_img.png"),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                PositionedDirectional(
                  bottom: 2,
                  end: 2,
                  child: Container(
                    width: 15,
                    height: 15,
                    decoration: BoxDecoration(
                      color: isOnline ? AppTheme.greenAccent : AppTheme.red,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    userName,
                    style: const TextStyle(
                      color: Color(0xFF20272A),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Container(
                    width: 70,
                    height: 24,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(100),
                      color: isOnline
                          ? AppTheme.primary.withOpacity(0.5)
                          : AppTheme.red.withOpacity(0.25),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: isOnline
                                ? AppTheme.greenAccent
                                : AppTheme.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          isOnline ? 'online'.tr() : 'offline'.tr(),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required String icon,
    required String label,
    required bool isActive,
    required GestureTapCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: isActive ? AppTheme.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: Image.asset(
          icon,
          color: isActive ? AppTheme.black : const Color(0xff4F4F4F),
          width: 19,
        ),
        title: Text(
          label,
          style: TextStyle(
            color: isActive ? AppTheme.black : const Color(0xff4F4F4F),
            fontSize: 15,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
        onTap: onTap,
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      ),
    );
  }
}
