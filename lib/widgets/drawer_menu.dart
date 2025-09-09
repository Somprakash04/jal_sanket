import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';
import '../providers/language_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/drawer_menu.dart';

class DrawerMenu extends StatelessWidget {
  const DrawerMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = const Color(0xff2ca58d);
    final Color onPrimaryColor = Colors.white;

    // Current route detect
    final String? currentRoute = ModalRoute.of(context)?.settings.name;

    Widget buildMenuItem({
      required String title,
      required IconData icon,
      required String routeName,
      bool isSubItem = false,
    }) {
      final bool isSelected = currentRoute == routeName;

      return Container(
        margin: EdgeInsets.only(left: isSubItem ? 16.0 : 0.0),
        decoration: BoxDecoration(
          color: isSelected ? primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(8.0),
        ),
        child: ListTile(
          leading: Icon(
            icon,
            color: isSelected ? onPrimaryColor : Colors.black87,
          ),
          title: Text(
            title,
            style: TextStyle(
              color: isSelected ? onPrimaryColor : Colors.black87,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          onTap: () {
            Navigator.pop(context); // Close drawer
            if (!isSelected) {
              Navigator.pushReplacementNamed(context, routeName);
            }
          },
        ),
      );
    }

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: <Widget>[
          DrawerHeader(
            decoration: BoxDecoration(color: primaryColor),
            child: Stack(
              children: [
                const Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(Icons.water_drop_outlined, color: Colors.white, size: 40),
                    SizedBox(width: 12),
                    Text(
                      'Jal Rakshak',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                      ),
                    ),
                  ],
                ),
                Positioned(
                  right: 0,
                  top: 0,
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ],
            ),
          ),

          // Dashboard
          buildMenuItem(
            title: 'Dashboard',
            icon: Icons.dashboard,
            routeName: '/dashboard',
          ),
          const SizedBox(height: 8),

          // Report section
          ExpansionTile(
            initiallyExpanded:
            currentRoute == '/symptoms' || currentRoute == '/water_source',
            leading: Icon(
              Icons.favorite_outline,
              color: (currentRoute == '/symptoms' ||
                  currentRoute == '/water_source')
                  ? onPrimaryColor
                  : Colors.black87,
            ),
            title: Text(
              'Report',
              style: TextStyle(
                color: (currentRoute == '/symptoms' ||
                    currentRoute == '/water_source')
                    ? onPrimaryColor
                    : Colors.black87,
                fontWeight: (currentRoute == '/symptoms' ||
                    currentRoute == '/water_source')
                    ? FontWeight.bold
                    : FontWeight.normal,
              ),
            ),
            children: [
              buildMenuItem(
                title: 'Symptoms',
                icon: Icons.medical_services_outlined,
                routeName: '/symptoms',
                isSubItem: true,
              ),
              buildMenuItem(
                title: 'Water Source',
                icon: Icons.water_drop_outlined,
                routeName: '/water_source',
                isSubItem: true,
              ),
            ],
          ),
          const SizedBox(height: 8),

          buildMenuItem(
            title: 'Advisories',
            icon: Icons.notifications_active_outlined,
            routeName: '/advisories',
          ),
          const SizedBox(height: 8),

          buildMenuItem(
            title: 'Admin',
            icon: Icons.admin_panel_settings_outlined,
            routeName: '/admin',
          ),
          const SizedBox(height: 8),

          buildMenuItem(
            title: 'Education',
            icon: Icons.menu_book_outlined,
            routeName: '/education',
          ),
          const SizedBox(height: 8),

          buildMenuItem(
            title: 'Settings',
            icon: Icons.settings_outlined,
            routeName: '/settings',
          ),
        ],
      ),
    );
  }
}
