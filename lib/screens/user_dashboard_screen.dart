import 'package:flutter/material.dart';
import '../widgets/custom_app_bar.dart';

class UserDashboardScreen extends StatefulWidget {
  const UserDashboardScreen({super.key});

  @override
  State<UserDashboardScreen> createState() => _UserDashboardScreenState();
}

class _UserDashboardScreenState extends State<UserDashboardScreen> {
  String selectedMenu = 'Dashboard';
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final primaryColor = Color(0xff2ca58d);

    return Scaffold(
      key: _scaffoldKey,
      appBar: CustomAppBar(
        showAuthActions: false,
        onMenuPressed: () {
          _scaffoldKey.currentState?.openDrawer();
        },
        onUserPressed: () {
          // Handle user profile tap if needed
          showDialog(
              context: context,
              builder: (_) => AlertDialog(
                title: Text('User Profile'),
                content: Text('User profile details here.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('Close'))
                ],
              ));
        },
      ),
      drawer: Drawer(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with Jal Rakshak and close button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.water_drop_outlined, color: primaryColor, size: 28),
                        SizedBox(width: 8),
                        Text(
                          'Jal Rakshak',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: Icon(Icons.close),
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                    )
                  ],
                ),
                SizedBox(height: 16),
                Expanded(
                  child: ListView(
                    children: [
                      _buildMenuItem(
                        icon: Icons.home_outlined,
                        title: 'Dashboard',
                        selected: selectedMenu == 'Dashboard',
                        onTap: () {
                          _onMenuSelected('Dashboard');
                        },
                      ),
                      _buildSectionTitle('Report'),
                      _buildMenuItem(
                        icon: Icons.favorite_border,
                        title: 'Symptoms',
                        selected: selectedMenu == 'Symptoms',
                        indent: 16,
                        onTap: () {
                          _onMenuSelected('Symptoms');
                        },
                      ),
                      _buildMenuItem(
                        icon: Icons.water_damage_outlined,
                        title: 'Water Source',
                        selected: selectedMenu == 'Water Source',
                        indent: 16,
                        onTap: () {
                          _onMenuSelected('Water Source');
                        },
                      ),
                      _buildMenuItem(
                        icon: Icons.notifications_none,
                        title: 'Advisories',
                        selected: selectedMenu == 'Advisories',
                        onTap: () {
                          _onMenuSelected('Advisories');
                        },
                      ),
                      _buildMenuItem(
                        icon: Icons.shield_outlined,
                        title: 'Admin',
                        selected: selectedMenu == 'Admin',
                        onTap: () {
                          _onMenuSelected('Admin');
                        },
                      ),
                      _buildMenuItem(
                        icon: Icons.menu_book_outlined,
                        title: 'Education',
                        selected: selectedMenu == 'Education',
                        onTap: () {
                          _onMenuSelected('Education');
                        },
                      ),
                      _buildMenuItem(
                        icon: Icons.settings_outlined,
                        title: 'Settings',
                        selected: selectedMenu == 'Settings',
                        onTap: () {
                          _onMenuSelected('Settings');
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Center(
        child: Text(
          'Welcome to $selectedMenu',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  void _onMenuSelected(String menu) {
    setState(() {
      selectedMenu = menu;
    });
    Navigator.of(context).pop(); // Close drawer
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    bool selected = false,
    double indent = 0,
    VoidCallback? onTap,
  }) {
    final primaryColor = Color(0xff2ca58d);

    return Padding(
      padding: EdgeInsets.only(left: indent),
      child: ListTile(
        dense: true,
        leading: Icon(icon, color: selected ? Colors.white70 : Colors.grey.shade600, size: 20),
        title: Text(
          title,
          style: TextStyle(
            color: selected ? Colors.white : Colors.grey.shade600,
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        tileColor: selected ? primaryColor.withOpacity(0.7) : null,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        onTap: onTap,
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4, left: 12),
      child: Text(
        title,
        style: TextStyle(
          color: Colors.grey.shade600,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }
}